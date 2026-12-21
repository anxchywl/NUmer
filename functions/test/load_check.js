'use strict';

const { randomUUID } = require('node:crypto');
const { setTimeout: delay } = require('node:timers/promises');
const { createMockUserToken } = require('@firebase/util');

const groupSize = 30;
const tenMinutes = 600_000;

class EmulatorError extends Error {}

function emulator(env) {
  const project = env.GCLOUD_PROJECT;
  if (!/^demo-[a-z0-9-]+$/.test(project) ||
      (env.GOOGLE_CLOUD_PROJECT && env.GOOGLE_CLOUD_PROJECT !== project)) {
    throw new Error('Set GCLOUD_PROJECT to a demo- project and remove conflicting project IDs');
  }
  const host = env.FIRESTORE_EMULATOR_HOST;
  const port = /^(?:127\.0\.0\.1|localhost):(\d{1,5})$/.exec(host)?.[1];
  if (!port || Number(port) < 1 || Number(port) > 65535) {
    throw new Error('Set FIRESTORE_EMULATOR_HOST to 127.0.0.1:<port>');
  }
  const root = `projects/${project}/databases/(default)/documents`;
  const base = `http://127.0.0.1:${port}/v1/${root}`;
  async function request(path, token, method = 'GET', body) {
    const response = await fetch(base + path, {
      method, redirect: 'error', signal: AbortSignal.timeout(15000),
      headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    });
    if (!response.ok) {
      await response.body.cancel();
      throw new EmulatorError(`HTTP_${response.status}`);
    }
    return response.json();
  }
  return { project, root, request };
}

function session(uid, end) {
  const timestamp = (time) => ({ timestampValue: new Date(time).toISOString() });
  return {
    uid: { stringValue: uid }, courseId: { stringValue: 'study' },
    startUtc: timestamp(end - 1500000), endUtc: timestamp(end), seconds: { integerValue: '1500' },
    kind: { stringValue: 'manual' }, deleted: { booleanValue: false },
    createdAt: timestamp(end), updatedAt: timestamp(end),
  };
}

async function seed(db, count) {
  const id = randomUUID();
  const users = [];
  const now = Date.now();
  for (let offset = 0; offset < count; offset += groupSize) {
    const group = `groups/${id}-${offset}`;
    const writes = [];
    function put(path, fields) {
      writes.push({ update: { name: `${db.root}/${path}`, fields } });
    }
    put(group, { visibility: { stringValue: 'private' } });
    for (let i = offset; i < offset + groupSize; i++) {
      const uid = `${id}-${i}`;
      const token = createMockUserToken({ sub: uid, iat: Math.floor(now / 1000) }, db.project);
      users.push({ uid, group, token });
      put(`users/${uid}`, { profileName: { stringValue: 'Student' } });
      put(`users/${uid}/sessions/previous`, session(uid, now - 86400000));
      put(`${group}/members/${uid}`, { role: { stringValue: 'member' } });
      put(`${group}/aggregates/${uid}`, {
        totals: { mapValue: { fields: { last7Days: { integerValue: '1500' } } } },
      });
    }
    // only fixtures use the emulator's privileged identity
    await db.request(':commit', 'owner', 'POST', { writes });
  }
  return users;
}

function summary(samples) {
  const ok = samples.filter(Number.isFinite).sort((a, b) => a - b);
  const codes = {};
  for (const sample of samples) {
    if (typeof sample === 'string') codes[sample] = (codes[sample] ?? 0) + 1;
  }
  const percentile = (p) => ok.length ? Number(ok[Math.ceil(ok.length * p) - 1].toFixed(1)) : null;
  return { p50_ms: percentile(0.5), p95_ms: percentile(0.95), errors: samples.length - ok.length, codes };
}

async function measure(action) {
  const start = performance.now();
  try {
    await action();
    return performance.now() - start;
  } catch (error) {
    if (error instanceof EmulatorError) return error.message;
    if (error instanceof DOMException && error.name === 'TimeoutError') return 'TIMEOUT';
    if (error instanceof TypeError && error.cause) {
      const code = error.cause.code;
      return /^[A-Z_]+$/.test(code) ? code : 'TRANSPORT';
    }
    throw error;
  }
}

async function student(db, { uid, token, group }) {
  const sessions = `/users/${uid}/sessions`;
  async function read(path, expected) {
    const { documents } = await db.request(path, token);
    if (documents?.length !== expected) throw new EmulatorError('DOCUMENT_COUNT');
  }
  const open = await measure(() => read(`${sessions}?pageSize=200`, 1));
  const finish = await measure(() => db.request(`${sessions}/finished`, token, 'PATCH', {
    fields: session(uid, Date.now()),
  }));
  const aggregates = await measure(() =>
    read(`/${group}/aggregates?orderBy=totals.last7Days%20desc&pageSize=100`, groupSize));
  return { open, finish, aggregates };
}

async function run(db, users, windowMs) {
  const start = performance.now();
  const results = await Promise.all(users.map(async (user, index) => {
    if (windowMs) await delay(index * windowMs / users.length);
    return student(db, user);
  }));
  console.log(`${users.length} students, arrival window ${windowMs / 1000}s, elapsed ${((performance.now() - start) / 1000).toFixed(1)}s`);
  for (const step of ['open', 'finish', 'aggregates']) {
    const stats = summary(results.map((result) => result[step]));
    console.log(step, stats);
    if (stats.errors) process.exitCode = 1;
  }
}

async function main() {
  if (process.argv.length > 3 || (process.argv[2] && process.argv[2] !== '--realtime')) {
    throw new Error('Usage: node test/load_check.js [--realtime]');
  }
  const db = emulator(process.env);
  const users = await seed(db, 1200);
  await run(db, users.slice(0, 300), 0);
  const speed = process.argv[2] === '--realtime' ? 1 : 12;
  console.log(`900 arrivals over ten simulated minutes at ${speed}x speed`);
  await run(db, users.slice(300), tenMinutes / speed);
}

if (require.main === module) void main();

module.exports = { emulator, summary, student };
