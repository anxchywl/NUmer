import asyncio
import logging
import re
import time
from collections.abc import Callable, Mapping
from typing import Protocol

import httpx
from cryptography.hazmat.primitives.asymmetric.rsa import RSAPublicKey
from cryptography.x509 import load_pem_x509_certificate

from numer_identity.errors import KeysUnavailable

GOOGLE_CERTS_URL = (
    "https://www.googleapis.com/robot/v1/metadata/x509/"
    "securetoken@system.gserviceaccount.com"
)

MIN_LIFETIME = 300.0
MAX_LIFETIME = 86400.0
DEFAULT_LIFETIME = 3600.0
STALE_GRACE = 86400.0
FORCED_REFRESH_INTERVAL = 60.0
FAILURE_BACKOFF = 30.0
COLD_FAILURE_BACKOFF = 5.0
# a 3 s connect leaves the retry real time, and the caller's wait stays under module client timeouts
REFRESH_TIMEOUT = 8.0
WAIT_TIMEOUT = REFRESH_TIMEOUT + 0.5
REQUEST_TIMEOUT = httpx.Timeout(REFRESH_TIMEOUT, connect=3.0)

_MAX_AGE = re.compile(r"(?:^|,)\s*max-age\s*=\s*(\d+)\s*(?:,|$)", re.IGNORECASE)

logger = logging.getLogger(__name__)


class KeySource(Protocol):
    async def get(self, kid: str) -> RSAPublicKey | None: ...


class StaticKeySource:
    def __init__(self, keys: Mapping[str, RSAPublicKey]) -> None:
        self._keys = dict(keys)

    async def get(self, kid: str) -> RSAPublicKey | None:
        return self._keys.get(kid)


def parse_max_age(cache_control: str | None) -> float:
    if cache_control is None:
        return DEFAULT_LIFETIME
    match = _MAX_AGE.search(cache_control)
    if match is None:
        return DEFAULT_LIFETIME
    return min(max(float(match.group(1)), MIN_LIFETIME), MAX_LIFETIME)


def _parse_certificates(data: object) -> dict[str, RSAPublicKey]:
    if not isinstance(data, dict):
        raise TypeError("key document is not an object")
    keys: dict[str, RSAPublicKey] = {}
    for kid, pem in data.items():
        if not isinstance(kid, str) or not isinstance(pem, str):
            raise TypeError("key document entry is not a string")
        public_key = load_pem_x509_certificate(pem.encode()).public_key()
        if not isinstance(public_key, RSAPublicKey):
            raise TypeError("key is not rsa")
        keys[kid] = public_key
    return keys


class GoogleX509KeySource:
    def __init__(
        self,
        client: httpx.AsyncClient | None = None,
        url: str = GOOGLE_CERTS_URL,
        clock: Callable[[], float] = time.time,
    ) -> None:
        self._owns_client = client is None
        self._client = client if client is not None else httpx.AsyncClient()
        self._url = url
        self._clock = clock
        self._keys: dict[str, RSAPublicKey] = {}
        self._expires_at = 0.0
        self._last_failure: float | None = None
        self._last_forced: float | None = None
        self._refresh_task: asyncio.Task[None] | None = None
        self._closed = False

    async def get(self, kid: str) -> RSAPublicKey | None:
        now = self._clock()
        key = self._keys.get(kid)
        if key is not None and now < self._expires_at:
            return key
        usable = self._has_usable_keys(now)
        force_refresh = usable and key is None
        task = self._refresh_task
        if task is None:
            if (
                force_refresh
                and self._last_forced is not None
                and now - self._last_forced < FORCED_REFRESH_INTERVAL
            ):
                return None
            task = self._start_refresh(now, usable, forced=force_refresh)
        if usable and key is not None:
            return key
        if task is not None:
            # request and refresh cancellation must stay independent
            await asyncio.wait({task}, timeout=WAIT_TIMEOUT)
        if self._has_usable_keys(self._clock()):
            return self._keys.get(kid)
        if not usable:
            raise KeysUnavailable("no usable firebase public keys")
        return None

    async def aclose(self) -> None:
        self._closed = True
        task = self._refresh_task
        if task is not None:
            task.cancel()
            await asyncio.gather(task, return_exceptions=True)
        if self._owns_client:
            await self._client.aclose()

    def _has_usable_keys(self, now: float) -> bool:
        return bool(self._keys) and now <= self._expires_at + STALE_GRACE

    def _start_refresh(
        self, now: float, usable: bool, *, forced: bool
    ) -> asyncio.Task[None] | None:
        if self._closed:
            return None
        backoff = FAILURE_BACKOFF if usable else COLD_FAILURE_BACKOFF
        if self._last_failure is not None and now - self._last_failure < backoff:
            return None
        if forced:
            self._last_forced = now
        task = asyncio.create_task(self._refresh(now))
        self._refresh_task = task
        task.add_done_callback(self._refresh_done)
        return task

    def _refresh_done(self, task: asyncio.Task[None]) -> None:
        self._refresh_task = None
        if not task.cancelled() and (error := task.exception()) is not None:
            logger.error(
                "unexpected firebase key refresh failure: %s", type(error).__name__
            )

    async def _refresh(self, now: float) -> None:
        try:
            async with asyncio.timeout(REFRESH_TIMEOUT):
                response = await self._fetch()
            response.raise_for_status()
            keys = _parse_certificates(response.json())
            if not keys:
                raise ValueError("key document is empty")
        except (httpx.HTTPError, TimeoutError, ValueError, TypeError) as error:
            self._last_failure = self._clock()
            logger.warning("firebase key refresh failed: %s", type(error).__name__)
            return
        self._keys = keys
        self._expires_at = now + parse_max_age(response.headers.get("cache-control"))
        self._last_failure = None

    async def _fetch(self) -> httpx.Response:
        try:
            response = await self._client.get(self._url, timeout=REQUEST_TIMEOUT)
        except httpx.TransportError:
            pass
        else:
            if not response.is_server_error:
                return response
        return await self._client.get(self._url, timeout=REQUEST_TIMEOUT)
