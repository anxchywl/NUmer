import * as functions from 'firebase-functions/v1';
import { MailLocale, MailSender } from '../mail/types';
import { sha256Hex } from './codes';

export interface Deps {
  mail: MailSender;
  now: () => number;
  // before the second try of a mail
  wait?: () => Promise<void>;
}

const locales: MailLocale[] = ['en', 'ru', 'kk'];

export function fail(
  code: functions.https.FunctionsErrorCode,
  reason: string,
  extra: Record<string, number> = {},
): functions.https.HttpsError {
  return new functions.https.HttpsError(code, 'The request could not be completed.', { reason, ...extra });
}

export function rateLimited(retryAfterSeconds: number): functions.https.HttpsError {
  return fail('resource-exhausted', 'rate-limited', { retryAfterSeconds });
}

export function tryAgain(): functions.https.HttpsError {
  return new functions.https.HttpsError('internal', 'Try again.');
}

export function callableOptions(secrets: string[]) {
  return { enforceAppCheck: process.env.AUTH_ENFORCE_APPCHECK !== 'off', secrets };
}

// enforceAppCheck lets a replayed token through and only flags it, so the handler refuses it
export function refuseReplayedAppCheck(context: functions.https.CallableContext) {
  if (context.app?.alreadyConsumed) {
    throw fail('failed-precondition', 'app-check');
  }
}

export function authSecret(): string {
  const secret = process.env.AUTH_CODE_SECRET;
  if (!secret) {
    throw new Error('AUTH_CODE_SECRET is required');
  }
  return secret;
}

export function normalizeLocale(value: unknown): MailLocale {
  return locales.find((locale) => locale === value) ?? 'en';
}

// ranges that are never the client: Google's front end on 1st-gen functions, private,
// link-local and loopback hops a proxy may append after it
const internalV4: [string, number][] = [
  ['35.191.0.0', 16],
  ['130.211.0.0', 22],
  ['10.0.0.0', 8],
  ['172.16.0.0', 12],
  ['192.168.0.0', 16],
  ['169.254.0.0', 16],
  ['127.0.0.0', 8],
];
const publicV4Exceptions = 2;

function ipv4Number(ip: string): number | undefined {
  const parts = ip.split('.');
  if (parts.length !== 4 || !parts.every((part) => /^\d{1,3}$/.test(part) && Number(part) <= 255)) {
    return undefined;
  }
  return parts.reduce((value, part) => value * 256 + Number(part), 0);
}

function inV4(value: number, ranges: [string, number][]): boolean {
  return ranges.some(([base, bits]) => {
    const size = 2 ** (32 - bits);
    return Math.floor(value / size) === Math.floor(ipv4Number(base)! / size);
  });
}

function isInternalV6(ip: string): boolean {
  const lower = ip.toLowerCase();
  if (lower === '::1') return true;
  const first = parseInt(lower.split(':')[0] || '0', 16);
  return (first & 0xfe00) === 0xfc00 || (first & 0xffc0) === 0xfe80;
}

function v4Of(ip: string): number | undefined {
  return ipv4Number(ip.toLowerCase().startsWith('::ffff:') ? ip.slice(7) : ip);
}

function isInternal(ip: string): boolean {
  const v4 = v4Of(ip);
  if (v4 !== undefined) return inV4(v4, internalV4);
  return ip.includes(':') && isInternalV6(ip);
}

function isPublic(ip: string): boolean {
  const v4 = v4Of(ip);
  if (v4 !== undefined) return !inV4(v4, internalV4.slice(publicV4Exceptions));
  return ip.includes(':') && !isInternalV6(ip);
}

let hopShapeLogged = false;

// once per instance and without addresses, so production logs show the header's shape
function logHopShape(hops: number, skippedTail: number, keyed: string) {
  if (hopShapeLogged) return;
  hopShapeLogged = true;
  functions.logger.info('forwarded_for_shape', { hops, skippedTail, keyedPublic: isPublic(keyed) });
}

// the caller can write the leftmost entries, only the one the front end appended is real
export function clientIp(context: functions.https.CallableContext): string {
  const header = context.rawRequest?.headers?.['x-forwarded-for'];
  const hops = (Array.isArray(header) ? header.join(',') : header ?? '')
    .split(',')
    .map((hop) => hop.trim())
    .filter((hop) => hop.length > 0);
  let last = hops.length - 1;
  while (last >= 0 && isInternal(hops[last])) last--;
  const ip = hops[last] || context.rawRequest?.ip || '';
  if (header !== undefined) logHopShape(hops.length, hops.length - 1 - last, ip);
  return ip;
}

export function ipHash(secret: string, ip: string): string {
  return sha256Hex(`${secret}:${ip}`).slice(0, 32);
}
