import * as admin from 'firebase-admin';
import { db } from '../shared/admin';
import { sha256Hex } from './codes';

export interface LimitCheck {
  key: string;
  limit: number;
  windowSeconds: number;
  // a sharded check counts in `${key}:${shard}`, each shard holding `limit`
  shards?: number;
  firstShard?: number;
}

export interface LimitResult {
  allowed: boolean;
  retryAfterSeconds: number;
}

function windowBounds(windowSeconds: number, now: number) {
  const nowSeconds = Math.floor(now / 1000);
  const start = Math.floor(nowSeconds / windowSeconds) * windowSeconds;
  return { nowSeconds, start, end: start + windowSeconds };
}

// the window length is hashed too, so a day and a 15 minute window starting at midnight stay apart
export function windowRef(key: string, windowSeconds: number, now: number) {
  const { start } = windowBounds(windowSeconds, now);
  return db.collection('authRateLimits').doc(`${sha256Hex(`${key}:${windowSeconds}`)}_${start}`);
}

async function hitOne({ key, limit, windowSeconds }: LimitCheck, now: number): Promise<LimitResult> {
  const { nowSeconds, end } = windowBounds(windowSeconds, now);
  const ref = windowRef(key, windowSeconds, now);
  return db.runTransaction(async (txn) => {
    const count = (await txn.get(ref)).data()?.count ?? 0;
    if (count >= limit) {
      return { allowed: false, retryAfterSeconds: end - nowSeconds };
    }
    txn.set(ref, { count: count + 1, expiresAt: admin.firestore.Timestamp.fromMillis((end + 3600) * 1000) });
    return { allowed: true, retryAfterSeconds: 0 };
  });
}

// a full shard passes the send to the next one, so only a full set refuses
export async function hit(check: LimitCheck, now: number): Promise<LimitResult> {
  const shards = check.shards ?? 1;
  if (shards === 1) return hitOne(check, now);
  const first = check.firstShard ?? 0;
  let result: LimitResult = { allowed: false, retryAfterSeconds: 0 };
  for (let i = 0; i < shards; i++) {
    result = await hitOne({ ...check, key: `${check.key}:${(first + i) % shards}` }, now);
    if (result.allowed) return result;
  }
  return result;
}

export async function hitAll(checks: LimitCheck[], now: number): Promise<LimitResult> {
  for (const check of checks) {
    const result = await hit(check, now);
    if (!result.allowed) {
      return result;
    }
  }
  return { allowed: true, retryAfterSeconds: 0 };
}

// ipHash is left out when the caller has no ip, so such callers never share one bucket
interface Subjects {
  emailHash?: string;
  uid?: string;
  ipHash?: string;
}

function check(key: string | false, limit: number, windowSeconds: number): LimitCheck[] {
  return key ? [{ key, limit, windowSeconds }] : [];
}

export type SendFlow = 'verify' | 'reset';

export const globalSendShards = 10;
const globalSendsPerDay = 2000;

function randomShard() {
  return Math.floor(Math.random() * globalSendShards);
}

// each flow has its own global cap, so abuse of one cannot stop the other; the cap is split
// over shards because one document cannot take a burst of transactions, and a send starts at a
// random shard
export function sendLimits(
  flow: SendFlow,
  { emailHash, uid, ipHash }: Subjects,
  shard = randomShard(),
): LimitCheck[] {
  return [
    ...check(!!emailHash && `send:email:${emailHash}`, 3, 900),
    ...check(!!emailHash && `send:email:${emailHash}`, 10, 86400),
    ...check(!!uid && `send:uid:${uid}`, 5, 3600),
    // a campus shares a few addresses behind its NAT, so an hour fits a sign-up day; the day
    // cap keeps one address from using up the global one
    ...check(!!ipHash && `send:ip:${ipHash}`, 400, 3600),
    ...check(!!ipHash && `send:ip:${ipHash}`, 1000, 86400),
    {
      key: `send:global:${flow}`,
      limit: globalSendsPerDay / globalSendShards,
      windowSeconds: 86400,
      shards: globalSendShards,
      firstShard: shard,
    },
  ];
}

export function verifyLimits({ emailHash, uid, ipHash }: Subjects): LimitCheck[] {
  return [
    ...check(!!uid && `verify:uid:${uid}`, 20, 900),
    ...check(!!emailHash && `verify:email:${emailHash}`, 20, 900),
    ...check(!!ipHash && `verify:ip:${ipHash}`, 600, 3600),
  ];
}
