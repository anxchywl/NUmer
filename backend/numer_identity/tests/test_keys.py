import asyncio
import json
import logging

import httpx
import pytest
from conftest import Clock, KeyEndpoint, certificate_pem, finish_refresh
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.hazmat.primitives.asymmetric.rsa import RSAPrivateKey, RSAPublicKey

from numer_identity import GoogleX509KeySource, KeysUnavailable, StaticKeySource, keys
from numer_identity.keys import parse_max_age

KeyPair = tuple[RSAPrivateKey, RSAPublicKey]


@pytest.mark.parametrize(
    ("header", "lifetime"),
    [
        (None, 3600.0),
        ("public", 3600.0),
        ("public, max-age=19800, must-revalidate", 19800.0),
        ("MAX-AGE=600", 600.0),
        ("max-age=10", 300.0),
        ("max-age=999999", 86400.0),
        ("max-age=abc", 3600.0),
        ("s-max-age=600", 3600.0),
    ],
)
def test_parse_max_age(header: str | None, lifetime: float) -> None:
    assert parse_max_age(header) == lifetime


async def test_lifetime_follows_max_age(clock: Clock, endpoint: KeyEndpoint) -> None:
    endpoint.cache_control = "max-age=600"
    source = GoogleX509KeySource(endpoint.client(), clock=clock)
    assert await source.get("test") is not None
    clock.now += 599
    await source.get("test")
    assert endpoint.requests == 1
    clock.now += 1
    await source.get("test")
    await finish_refresh(source)
    assert endpoint.requests == 2


async def test_missing_cache_control_uses_default(
    clock: Clock, endpoint: KeyEndpoint
) -> None:
    endpoint.cache_control = None
    source = GoogleX509KeySource(endpoint.client(), clock=clock)
    await source.get("test")
    clock.now += 3599
    await source.get("test")
    assert endpoint.requests == 1


async def test_stale_keys_served_then_refused(
    clock: Clock, endpoint: KeyEndpoint, caplog: pytest.LogCaptureFixture
) -> None:
    source = GoogleX509KeySource(endpoint.client(), clock=clock)
    await source.get("test")
    endpoint.status = 503
    clock.now += 3600
    with caplog.at_level(logging.WARNING, logger="numer_identity.keys"):
        assert await source.get("test") is not None
        await finish_refresh(source)
    assert "HTTPStatusError" in caplog.text
    clock.now += 86400
    assert await source.get("test") is not None
    await finish_refresh(source)
    clock.now += 1
    with pytest.raises(KeysUnavailable):
        await source.get("test")


async def test_stale_requests_share_a_slow_background_refresh(
    clock: Clock, endpoint: KeyEndpoint, other_keypair: KeyPair
) -> None:
    started = asyncio.Event()
    release = asyncio.Event()

    async def handle(request: httpx.Request) -> httpx.Response:
        if endpoint.requests:
            started.set()
            await release.wait()
        return await endpoint.handle(request)

    async with httpx.AsyncClient(transport=httpx.MockTransport(handle)) as client:
        source = GoogleX509KeySource(client, clock=clock)
        cached = await source.get("test")
        assert cached is not None
        clock.now += 3600
        endpoint.body["test"] = certificate_pem(other_keypair[0])
        try:
            async with asyncio.timeout(1):
                assert await source.get("test") is cached
                await started.wait()
                loaded = await asyncio.gather(*(source.get("test") for _ in range(10)))
                assert all(key is cached for key in loaded)
                abandoned = asyncio.create_task(source.get("missing"))
                missing = asyncio.create_task(source.get("missing"))
                await asyncio.sleep(0)
                assert not abandoned.done() and not missing.done()
                abandoned.cancel()
                with pytest.raises(asyncio.CancelledError):
                    await abandoned
                clock.now += keys.STALE_GRACE + 1
                waiter = asyncio.create_task(source.get("test"))
                await asyncio.sleep(0)
                assert not waiter.done()
                release.set()
                refreshed, absent = await asyncio.gather(waiter, missing)
            assert refreshed is not None
            assert refreshed.public_numbers() == other_keypair[1].public_numbers()
            assert absent is None
            assert endpoint.requests == 2
        finally:
            await source.aclose()


async def test_failed_refresh_backs_off(clock: Clock, endpoint: KeyEndpoint) -> None:
    source = GoogleX509KeySource(endpoint.client(), clock=clock)
    await source.get("test")
    endpoint.status = 500
    clock.now += 3600
    for _ in range(10):
        await source.get("test")
    await finish_refresh(source)
    assert endpoint.requests == 3
    clock.now += 29
    await source.get("test")
    assert endpoint.requests == 3
    clock.now += 1
    endpoint.status = 200
    await source.get("test")
    await finish_refresh(source)
    assert endpoint.requests == 4
    clock.now += 3599
    await source.get("test")
    assert endpoint.requests == 4


async def test_failed_refresh_suppresses_forced_refresh(
    clock: Clock, endpoint: KeyEndpoint
) -> None:
    source = GoogleX509KeySource(endpoint.client(), clock=clock)
    await source.get("test")
    endpoint.status = 500
    clock.now += 3600
    assert await source.get("test") is not None
    await finish_refresh(source)
    assert await source.get("other") is None
    assert endpoint.requests == 3


@pytest.mark.parametrize("failure", ["connect", "503"])
async def test_cold_cache_retries_once_for_concurrent_requests(
    failure: str, clock: Clock, endpoint: KeyEndpoint
) -> None:
    requests = 0

    async def handle(request: httpx.Request) -> httpx.Response:
        nonlocal requests
        requests += 1
        assert request.extensions["timeout"]["connect"] == 3.0
        if requests == 1:
            await asyncio.sleep(0)
            if failure == "connect":
                raise httpx.ConnectTimeout("slow connection", request=request)
            return httpx.Response(503)
        return await endpoint.handle(request)

    async with httpx.AsyncClient(transport=httpx.MockTransport(handle)) as client:
        source = GoogleX509KeySource(client, clock=clock)
        loaded = await asyncio.gather(*(source.get("test") for _ in range(5)))
    assert loaded[0] is not None
    assert all(key is loaded[0] for key in loaded)
    assert requests == 2


async def test_cold_cache_failure_backs_off(
    clock: Clock, endpoint: KeyEndpoint
) -> None:
    def advance_clock() -> None:
        clock.now += 4

    endpoint.status = 500
    endpoint.on_request = advance_clock
    source = GoogleX509KeySource(endpoint.client(), clock=clock)
    with pytest.raises(KeysUnavailable):
        await source.get("test")
    assert endpoint.requests == 2

    endpoint.status = 200
    clock.now += 4
    with pytest.raises(KeysUnavailable):
        await source.get("test")
    assert endpoint.requests == 2
    clock.now += 1
    assert await source.get("test") is not None
    assert endpoint.requests == 3


@pytest.mark.parametrize("grace_already_expired", [False, True])
async def test_expired_grace_uses_short_backoff(
    grace_already_expired: bool, clock: Clock, endpoint: KeyEndpoint
) -> None:
    async with endpoint.client() as client:
        source = GoogleX509KeySource(client, clock=clock)
        await source.get("test")
        clock.now += 3600 + keys.STALE_GRACE
        endpoint.status = 503
        if grace_already_expired:
            clock.now += 1
            with pytest.raises(KeysUnavailable):
                await source.get("test")
        else:
            assert await source.get("test") is not None
            await finish_refresh(source)
        assert endpoint.requests == 3

        endpoint.status = 200
        clock.now += 4
        with pytest.raises(KeysUnavailable):
            await source.get("test")
        assert endpoint.requests == 3
        clock.now += 1
        assert await source.get("test") is not None
        assert endpoint.requests == 4


async def test_cold_cache_deadline_covers_both_attempts(clock: Clock) -> None:
    requests = 0
    retry_cancelled = asyncio.Event()

    async def handle(request: httpx.Request) -> httpx.Response:
        nonlocal requests
        requests += 1
        if requests == 1:
            await asyncio.sleep(3)
            return httpx.Response(503)
        try:
            await asyncio.Future()
        finally:
            retry_cancelled.set()

    async with httpx.AsyncClient(transport=httpx.MockTransport(handle)) as client:
        source = GoogleX509KeySource(client, clock=clock)
        try:
            async with asyncio.timeout(11):
                with pytest.raises(KeysUnavailable):
                    await source.get("test")
                await retry_cancelled.wait()
        finally:
            await source.aclose()
    assert requests == 2


async def test_client_error_is_not_retried(clock: Clock, endpoint: KeyEndpoint) -> None:
    endpoint.status = 404
    source = GoogleX509KeySource(endpoint.client(), clock=clock)
    with pytest.raises(KeysUnavailable):
        await source.get("test")
    assert endpoint.requests == 1


@pytest.mark.parametrize(
    "raw",
    [
        b"not json",
        json.dumps(["a"]).encode(),
        json.dumps({}).encode(),
        json.dumps({"test": 1}).encode(),
        json.dumps({"test": "not a pem"}).encode(),
    ],
)
async def test_bad_key_document(
    raw: bytes, clock: Clock, endpoint: KeyEndpoint
) -> None:
    endpoint.raw = raw
    source = GoogleX509KeySource(endpoint.client(), clock=clock)
    with pytest.raises(KeysUnavailable):
        await source.get("test")


async def test_non_rsa_certificate(clock: Clock, endpoint: KeyEndpoint) -> None:
    endpoint.body = {"test": certificate_pem(ec.generate_private_key(ec.SECP256R1()))}
    source = GoogleX509KeySource(endpoint.client(), clock=clock)
    with pytest.raises(KeysUnavailable):
        await source.get("test")


async def test_owned_client_closed(clock: Clock) -> None:
    source = GoogleX509KeySource(clock=clock)
    await source.aclose()
    assert source._client.is_closed


async def test_background_refresh_logs_unexpected_failure(
    clock: Clock, endpoint: KeyEndpoint, caplog: pytest.LogCaptureFixture
) -> None:
    def fail() -> None:
        raise RuntimeError("unexpected transport failure")

    async with endpoint.client() as client:
        source = GoogleX509KeySource(client, clock=clock)
        await source.get("test")
        clock.now += 3600
        endpoint.on_request = fail

        assert await source.get("test") is not None
        task = source._refresh_task
        assert task is not None
        await asyncio.wait({task})
        assert "unexpected firebase key refresh failure: RuntimeError" in caplog.text


@pytest.mark.parametrize("warm", [False, True])
async def test_close_cancels_refresh_without_cancelling_waiter(
    warm: bool, clock: Clock, endpoint: KeyEndpoint
) -> None:
    started = asyncio.Event()
    cancelled = asyncio.Event()

    async def handle(request: httpx.Request) -> httpx.Response:
        if warm and not endpoint.requests:
            return await endpoint.handle(request)
        started.set()
        try:
            await asyncio.Future()
        finally:
            cancelled.set()

    async with httpx.AsyncClient(transport=httpx.MockTransport(handle)) as client:
        source = GoogleX509KeySource(client, clock=clock)
        async with asyncio.timeout(1):
            if warm:
                assert await source.get("test") is not None
            waiter = asyncio.create_task(source.get("missing"))
            await started.wait()
            await source.aclose()
            if warm:
                assert await waiter is None
            else:
                with pytest.raises(KeysUnavailable):
                    await waiter
        assert cancelled.is_set()
        assert not client.is_closed


async def test_borrowed_client_left_open(clock: Clock, endpoint: KeyEndpoint) -> None:
    client = endpoint.client()
    source = GoogleX509KeySource(client, clock=clock)
    await source.aclose()
    assert not client.is_closed
    await client.aclose()


async def test_static_key_source(keypair: KeyPair) -> None:
    source = StaticKeySource({"a": keypair[1]})
    assert await source.get("a") is keypair[1]
    assert await source.get("b") is None


@pytest.mark.parametrize("stale", [False, True])
async def test_rotated_key_waits_for_one_refresh(
    stale: bool, clock: Clock, endpoint: KeyEndpoint, other_keypair: KeyPair
) -> None:
    started = asyncio.Event()
    release = asyncio.Event()

    async def handle(request: httpx.Request) -> httpx.Response:
        if endpoint.requests:
            started.set()
            await release.wait()
        return await endpoint.handle(request)

    async with httpx.AsyncClient(transport=httpx.MockTransport(handle)) as client:
        source = GoogleX509KeySource(client, clock=clock)
        cached = await source.get("test")
        assert cached is not None
        if stale:
            clock.now += 3600
        endpoint.body = {"rotated": certificate_pem(other_keypair[0])}
        try:
            async with asyncio.timeout(1):
                waiter = asyncio.create_task(source.get("rotated"))
                await started.wait()
                assert not waiter.done()
                second = asyncio.create_task(source.get("rotated"))
                await asyncio.sleep(0)
                assert not second.done()
                assert await source.get("test") is cached
                release.set()
                rotated = await waiter
                assert rotated is not None
                assert rotated.public_numbers() == other_keypair[1].public_numbers()
                assert await second is rotated
        finally:
            await source.aclose()
    assert endpoint.requests == 2
