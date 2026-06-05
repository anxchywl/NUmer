import functionsTest from 'firebase-functions-test';
import * as functions from 'firebase-functions/v1';
import { DocumentData, Timestamp } from 'firebase-admin/firestore';
import { db } from '../../src/shared/admin';
import { createAggregateHandlers } from '../../src/aggregates/handlers';
import { onCourseWrite, onStudySessionWrite } from '../../src/aggregates/triggers';
import { onGroupMemberDelete } from '../../src/groups/triggers';
import { updateUserAggregates } from '../../src/aggregates/update_user_aggregates';

jest.mock('firebase-functions/v1', () => ({
  ...jest.requireActual('firebase-functions/v1'),
  logger: { info: jest.fn(), warn: jest.fn(), error: jest.fn() },
}));

const fft = functionsTest({ projectId: 'demo-numer' });
const DAY_MS = 24 * 3600 * 1000;
const HOUR_MS = 3600 * 1000;
// a fixed noon, so no test runs across a day boundary
const NOW = Date.UTC(2026, 9, 14, 12);
const TODAY = '2026-10-14';
const clock = () => new Date(NOW);

function sessionTrigger(mode: 'on' | 'off') {
  const { onSession } = createAggregateHandlers({ mode, shadowPercent: 0, clock });
  return fft.wrap(functions.firestore.document('users/{userId}/sessions/{sessionId}').onWrite(onSession));
}

const legacy = sessionTrigger('off');
const incremental = sessionTrigger('on');
const memberDelete = fft.wrap(onGroupMemberDelete);

let runId = 0;
async function seedUser(name: string, profile: DocumentData = {}, sessions: Record<string, DocumentData> = {}) {
  runId += 1;
  const uid = `${name}-${Date.now()}-${runId}`;
  const user = db.collection('users').doc(uid);
  await user.set({ profileName: 'Ann', timezoneOffsetMinutes: 0, ...profile });
  await user.collection('courses').doc('c1').set({ name: 'Math', colorValue: 1 });
  await user.collection('groupMemberships').doc(`${uid}-g`).set({ role: 'member' });
  const entries = Object.entries(sessions);
  for (let i = 0; i < entries.length; i += 400) {
    const batch = db.batch();
    for (const [id, data] of entries.slice(i, i + 400)) batch.set(user.collection('sessions').doc(id), data);
    await batch.commit();
  }
  return uid;
}

const session = (startMs: number, seconds: number) => ({ courseId: 'c1', seconds, startUtc: Timestamp.fromMillis(startMs) });

async function sessionEvent(trigger: typeof legacy, uid: string, sessionId: string, data: DocumentData, ageMs = 0) {
  const ref = db.doc(`users/${uid}/sessions/${sessionId}`);
  const before = await ref.get();
  await ref.set(data);
  const change = fft.makeChange(before, await ref.get());
  const timestamp = new Date(Date.now() - ageMs).toISOString();
  await trigger(change, { params: { userId: uid, sessionId }, timestamp });
}

const stats = async (uid: string) => (await db.doc(`users/${uid}/aggregates/statistics`).get()).data()!;
const exists = async (path: string) => (await db.doc(path).get()).exists;

afterEach(() => jest.restoreAllMocks());
afterAll(() => fft.cleanup());

describe.each([
  ['legacy', legacy, false],
  ['incremental', incremental, true],
])('aggregate integrity, %s path', (_name, trigger, keepsState) => {
  it('counts no session dated after today', async () => {
    const uid = await seedUser('future');
    await sessionEvent(trigger, uid, 'now', session(NOW - 60_000, 600));
    await sessionEvent(trigger, uid, 'later', session(NOW + 3 * DAY_MS, 3600));

    const { totals, lastStudyDate } = await stats(uid);
    expect(totals).toEqual({ today: 600, last7Days: 600, lastMonth: 600 });
    expect(lastStudyDate).toBe(TODAY);
  });

  it('holds no more than 86,400 s in one day', async () => {
    const uid = await seedUser('long-day');
    await sessionEvent(trigger, uid, 'a', session(NOW - 60_000, 60_000));
    await sessionEvent(trigger, uid, 'b', session(NOW - 120_000, 60_000));

    const data = await stats(uid);
    expect(data.totals.today).toBe(86_400);
    expect(data.dailyBreakdown[data.dailyBreakdown.length - 1]).toEqual({ date: TODAY, seconds: 86_400 });
    const breakdown = (await db.doc(`users/${uid}/aggregates/courseBreakdown`).get()).data()!;
    expect(breakdown.courseDaily).toEqual([{ date: TODAY, courseId: 'c1', seconds: 86_400 }]);
  });

  it('cuts the profile name and clamps the time zone offset', async () => {
    const uid = await seedUser('bounds', { profileName: 'n'.repeat(150), timezoneOffsetMinutes: 5000 });
    await sessionEvent(trigger, uid, 'a', session(NOW - 60_000, 60));

    const data = await stats(uid);
    expect(data.name).toBe('n'.repeat(100));
    expect(data.timezoneOffsetMinutes).toBe(840);
  });

  it('keeps the newest sessions of a window that holds more than 2,000', async () => {
    const sessions: Record<string, DocumentData> = {};
    for (let i = 0; i < 2010; i++) sessions[`s${String(i).padStart(4, '0')}`] = session(NOW - 60_000 - i * 1000, 10);
    const uid = await seedUser('many', {}, sessions);

    await sessionEvent(trigger, uid, 'extra', session(NOW - 1000, 10));

    expect((await stats(uid)).totals.today).toBe(20_000);
    const state = (await db.doc(`users/${uid}/aggState/v1`).get()).data();
    expect(state !== undefined).toBe(keepsState);
    expect(Object.keys(state?.ledger ?? {})).toHaveLength(keepsState ? 2000 : 0);
  }, 60000);

  it('logs nothing per event', async () => {
    const log = jest.spyOn(console, 'log').mockImplementation(() => undefined);
    const info = functions.logger.info as jest.Mock;
    info.mockClear();
    const uid = await seedUser('quiet');

    await sessionEvent(trigger, uid, 'a', session(NOW - 60_000, 60));

    expect(log).not.toHaveBeenCalled();
    expect(info).not.toHaveBeenCalled();
  });

  it('drops a retried event older than an hour', async () => {
    const uid = await seedUser('stale');

    await sessionEvent(trigger, uid, 'a', session(NOW - 60_000, 60), 2 * HOUR_MS);

    expect(await exists(`users/${uid}/aggregates/statistics`)).toBe(false);
  });
});

describe('legacy aggregates and memberships', () => {
  it('does not recreate the aggregate of a group the user just left', async () => {
    const uid = await seedUser('left');
    await db.doc(`users/${uid}/sessions/a`).set(session(NOW - 60_000, 60));
    const original = db.runTransaction.bind(db);
    jest.spyOn(db, 'runTransaction').mockImplementationOnce((async (update: never, options: never) => {
      await db.doc(`users/${uid}/groupMemberships/${uid}-g`).delete();
      return original(update, options);
    }) as never);

    await updateUserAggregates(uid, clock());

    expect(await exists(`groups/${uid}-g/aggregates/${uid}`)).toBe(false);
    expect((await db.doc(`users/${uid}`).get()).get('groupIds')).toEqual([]);
  });
});

describe('a member delete delivered late', () => {
  async function leftMember(name: string) {
    const uid = await seedUser(name);
    const groupId = `${uid}-g`;
    await db.doc(`groups/${groupId}/aggregates/${uid}`).set({ totals: {} });
    await db.doc(`users/${uid}`).update({ groupIds: [groupId] });
    const path = `groups/${groupId}/members/${uid}`;
    return { uid, groupId, snap: fft.firestore.makeDocumentSnapshot({ role: 'member' }, path) };
  }

  const membershipKept = async (uid: string, groupId: string) => [
    await exists(`users/${uid}/groupMemberships/${groupId}`),
    await exists(`groups/${groupId}/aggregates/${uid}`),
    (await db.doc(`users/${uid}`).get()).get('groupIds'),
  ];

  it('leaves a member who joined again alone', async () => {
    const { uid, groupId, snap } = await leftMember('rejoined');
    await db.doc(`groups/${groupId}/members/${uid}`).set({ role: 'member' });

    await memberDelete(snap, { params: { groupId, memberId: uid } });

    expect(await membershipKept(uid, groupId)).toEqual([true, true, [groupId]]);
  });

  it('cleans up after a member who is still gone', async () => {
    const { uid, groupId, snap } = await leftMember('gone');

    await memberDelete(snap, { params: { groupId, memberId: uid } });

    expect(await membershipKept(uid, groupId)).toEqual([false, false, []]);
  });

  it('drops a retry older than an hour', async () => {
    const { uid, groupId, snap } = await leftMember('stale-member');
    const timestamp = new Date(Date.now() - 2 * HOUR_MS).toISOString();

    await memberDelete(snap, { params: { groupId, memberId: uid }, timestamp });

    expect(await membershipKept(uid, groupId)).toEqual([true, true, [groupId]]);
  });
});

describe('trigger retries', () => {
  it.each([
    ['onStudySessionWrite', onStudySessionWrite],
    ['onCourseWrite', onCourseWrite],
    ['onGroupMemberDelete', onGroupMemberDelete],
  ])('retries %s after a failure', (_name, trigger) => {
    expect(trigger.__endpoint.eventTrigger?.retry).toBe(true);
  });
});
