'use strict';

const { test } = require('node:test');
const assert = require('node:assert/strict');
const { emulator, summary, student } = require('./load_check');

const env = { GCLOUD_PROJECT: 'demo-test', FIRESTORE_EMULATOR_HOST: '127.0.0.1:8080' };

test('requires an explicit demo project and a loopback emulator', () => {
  assert.equal(emulator(env).project, 'demo-test');
  for (const project of [undefined, 'live', 'demo', 'demo-test/../live', 'demo-test?']) {
    assert.throws(() => emulator({ ...env, GCLOUD_PROJECT: project }), /demo-/);
  }
  assert.throws(() => emulator({ ...env, GOOGLE_CLOUD_PROJECT: 'live' }), /demo-/);
  for (const host of [undefined, 'remote:8080', '127.0.0.1:0', 'localhost:65536', '127.0.0.1:80@remote']) {
    assert.throws(() => emulator({ ...env, FIRESTORE_EMULATOR_HOST: host }), /EMULATOR_HOST/);
  }
});

test('reports nearest ranks for successes and counts errors separately', () => {
  const times = Array.from({ length: 100 }, (_, i) => 100 - i);
  assert.deepEqual(summary(['TIMEOUT', ...times]), { p50_ms: 50, p95_ms: 95, errors: 1, codes: { TIMEOUT: 1 } });
  assert.deepEqual(summary(['HTTP_403', 'HTTP_403']), {
    p50_ms: null, p95_ms: null, errors: 2, codes: { HTTP_403: 2 },
  });
});

test('reports transport errors without their messages', async () => {
  const db = { request: async () => {
    throw new TypeError('fetch failed', { cause: { code: 'ECONNRESET', message: 'private' } });
  } };
  const result = await student(db, { uid: 'a', group: 'groups/g', token: 'mock' });
  assert.deepEqual(result, { open: 'ECONNRESET', finish: 'ECONNRESET', aggregates: 'ECONNRESET' });
});

test('an empty session read counts as an error without skipping the other steps', async () => {
  const calls = [];
  const db = { request: async (...args) => {
    calls.push(args);
    return { documents: calls.length === 3 ? Array(30).fill({}) : [] };
  } };
  const result = await student(db, { uid: 'a', group: 'groups/g', token: 'mock' });
  assert.equal(result.open, 'DOCUMENT_COUNT');
  assert.ok(Number.isFinite(result.finish) && Number.isFinite(result.aggregates));
  assert.ok(calls.every(([, token]) => token === 'mock'));
  assert.match(calls[0][0], /^\/users\/a\/sessions\?/);
  assert.equal(calls[1][0], '/users/a/sessions/finished');
  assert.equal(calls[1][2], 'PATCH');
  const { startUtc, endUtc, seconds } = calls[1][3].fields;
  assert.equal(Date.parse(endUtc.timestampValue) - Date.parse(startUtc.timestampValue), Number(seconds.integerValue) * 1000);
  assert.match(calls[2][0], /^\/groups\/g\/aggregates\?/);
});
