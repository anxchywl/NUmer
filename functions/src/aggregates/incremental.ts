import * as functions from 'firebase-functions/v1';
import { DocumentData, DocumentReference, Transaction } from 'firebase-admin/firestore';
import { db } from '../shared/admin';
import { AggregatePayload, derivePayload, localDays, splitPayload, timezoneOf, userFieldsOf } from './derive';
import {
  applyToLedger,
  capLedger,
  contributionOf,
  contributionsOf,
  Ledger,
  payloadHash,
  pruneLedger,
} from './ledger';
import {
  aggregateFieldsChanged,
  labelOf,
  labelsOfCourses,
  loadLabels,
  StoredLabels,
  storeLabels,
  withLabel,
} from './labels';
import { aggregateRefs, breakdownRef, loadLegacyInputs, MAX_WINDOW_SESSIONS, withUpdatedAt } from './update_user_aggregates';
import { deletionMarkerRef } from '../shared/user_writes';

// labels and breakdownHash are optional so a version 1 state from before them stays valid
const STATE_VERSION = 1;
const REBUILD_AFTER_MS = 7 * 24 * 3600 * 1000;

type DocumentChange = functions.Change<functions.firestore.DocumentSnapshot>;

export interface AggState {
  v: number;
  tz: number;
  hidden: string[];
  labels?: StoredLabels;
  ledger: Ledger;
  rebuiltAt: number;
  payloadHash: string;
  breakdownHash?: string;
}

type LabelledState = AggState & { labels: StoredLabels };

export interface EventReport {
  uid: string;
  sessionId?: string;
  courseId?: string;
  reads: number;
  wrote: boolean;
}

// clock and onEvent let tests pin the day and count reads without a log line per event
export interface EventOptions {
  publish: boolean;
  derive: typeof derivePayload;
  clock?: () => Date;
  onEvent?: (report: EventReport) => void;
}

const nowOf = (options: EventOptions) => (options.clock ? options.clock() : new Date());

export interface EventResult {
  payload: AggregatePayload | null;
  reads: number;
  wrote: boolean;
}

type Mutable = Pick<AggState, 'ledger' | 'hidden'> & { labels: StoredLabels };
type Mutation = (state: LabelledState, startDay: string, course: DocumentData | undefined) => Mutable & { changed: boolean };

interface EventContext {
  userId: string;
  options: EventOptions;
  requireState: boolean;
  courseRef: DocumentReference | null;
  prepared: AggState | null;
  mutate: Mutation;
}

function stateRef(userId: string) {
  return db.collection('users').doc(userId).collection('aggState').doc('v1');
}

function isValidState(state: DocumentData | undefined, tz: number, nowMs: number): state is AggState {
  return state !== undefined &&
    state.v === STATE_VERSION &&
    state.tz === tz &&
    typeof state.rebuiltAt === 'number' &&
    nowMs - state.rebuiltAt <= REBUILD_AFTER_MS;
}

async function prepareRebuild(userId: string, now: Date): Promise<{ state: AggState; reads: number }> {
  const rebuiltAt = now.getTime();
  const inputs = await loadLegacyInputs(userId, now);
  const ledger: Ledger = {};
  for (const c of inputs.contributions) {
    ledger[c.sessionId] = { c: c.courseId, d: c.day, s: c.seconds, t: rebuiltAt };
  }
  const state: AggState = {
    v: STATE_VERSION,
    tz: timezoneOf(inputs.user),
    hidden: [...inputs.hiddenCourseIds].sort(),
    labels: storeLabels(inputs.labels),
    ledger,
    rebuiltAt,
    payloadHash: '',
  };
  return { state, reads: inputs.reads };
}

// a state written before labels existed, or by an older instance, gains them from one read of the courses
async function labelledState(tx: Transaction, userId: string, base: AggState) {
  if (base.labels) return { state: base as LabelledState, reads: 0 };
  const courses = await tx.get(db.collection('users').doc(userId).collection('courses'));
  return { state: { ...base, labels: storeLabels(labelsOfCourses(courses.docs)) }, reads: courses.size };
}

function publish(tx: Transaction, ctx: EventContext, base: AggState, payload: AggregatePayload, groupIds: string[]) {
  const { stats, breakdown } = splitPayload(payload);
  const hash = payloadHash({ payload: stats, groupIds: [...groupIds].sort() });
  const breakdownHash = payloadHash(breakdown);
  const statsChanged = hash !== base.payloadHash;
  const breakdownChanged = breakdownHash !== base.breakdownHash;
  if (ctx.options.publish && statsChanged) {
    const data = withUpdatedAt(stats);
    for (const ref of aggregateRefs(ctx.userId, groupIds)) {
      tx.set(ref, data, { merge: true });
    }
  }
  if (ctx.options.publish && breakdownChanged) tx.set(breakdownRef(ctx.userId), withUpdatedAt(breakdown));
  return {
    hash,
    breakdownHash,
    changed: statsChanged || breakdownChanged,
    wrote: ctx.options.publish && (statsChanged || breakdownChanged),
  };
}

async function commitEvent(tx: Transaction, ctx: EventContext) {
  const { userId } = ctx;
  const userRef = db.collection('users').doc(userId);
  const [txState, txUser, marker, memberships, course] = await Promise.all([
    tx.get(stateRef(userId)),
    tx.get(userRef),
    tx.get(deletionMarkerRef(userId)),
    tx.get(userRef.collection('groupMemberships')),
    ctx.courseRef ? tx.get(ctx.courseRef) : Promise.resolve(null),
  ]);
  let reads = 3 + memberships.size + (course ? 1 : 0);
  const none = { payload: null, wrote: false, reads };
  if (!txUser.exists || marker.exists || (ctx.requireState && !txState.exists)) return none;

  const user = userFieldsOf(txUser.data());
  const tz = timezoneOf(user);
  const now = nowOf(ctx.options);
  const stored = txState.data();
  const valid = isValidState(stored, tz, now.getTime());
  const unlabelled = valid ? stored : ctx.prepared;
  if (!unlabelled || unlabelled.tz !== tz) {
    throw new Error('aggregate state became invalid during the event');
  }
  const labelled = await labelledState(tx, userId, unlabelled);
  reads += labelled.reads;
  const base = labelled.state;

  const { windowStartDay: startDay, todayKey } = localDays(tz, now);
  const next = ctx.mutate(base, startDay, course?.data());
  const ledger = capLedger(pruneLedger(next.ledger, startDay), MAX_WINDOW_SESSIONS, todayKey);
  const changed = next.changed || labelled.reads > 0 || Object.keys(ledger).length !== Object.keys(next.ledger).length;

  const groupIds = memberships.docs.map(d => d.id);
  const payload = ctx.options.derive({
    userId,
    user,
    hiddenCourseIds: new Set(next.hidden),
    labels: loadLabels(next.labels),
    contributions: contributionsOf(ledger),
    now,
  });
  const published = publish(tx, ctx, base, payload, groupIds);
  const savingState = changed || published.changed || !valid;
  if (savingState) {
    const state: AggState = {
      v: STATE_VERSION,
      tz,
      hidden: next.hidden,
      labels: next.labels,
      ledger,
      rebuiltAt: base.rebuiltAt,
      payloadHash: published.hash,
      breakdownHash: published.breakdownHash,
    };
    tx.set(stateRef(userId), state);
  }
  return { payload, wrote: published.wrote || savingState, reads };
}

async function runEvent(
  userId: string,
  logFields: Record<string, string>,
  options: EventOptions,
  courseRef: DocumentReference | null,
  mutate: Mutation,
): Promise<EventResult> {
  const requireState = courseRef !== null;
  const userRef = db.collection('users').doc(userId);
  const [stateSnap, userSnap] = await Promise.all([stateRef(userId).get(), userRef.get()]);
  let reads = 2;
  let prepared: AggState | null = null;
  const proceed = userSnap.exists && (stateSnap.exists || !requireState);
  const now = nowOf(options);
  if (proceed && !isValidState(stateSnap.data(), timezoneOf(userFieldsOf(userSnap.data())), now.getTime())) {
    const rebuild = await prepareRebuild(userId, now);
    prepared = rebuild.state;
    reads += rebuild.reads;
  }

  const outcome = !proceed
    ? { payload: null, wrote: false, reads: 0 }
    : await db.runTransaction(tx => commitEvent(tx, { userId, options, requireState, courseRef, prepared, mutate }));
  reads += outcome.reads;

  options.onEvent?.({ uid: userId, ...logFields, reads, wrote: outcome.wrote });
  return { payload: outcome.payload, wrote: outcome.wrote, reads };
}

export function applySessionEvent(
  userId: string,
  sessionId: string,
  change: DocumentChange,
  eventTimeMs: number,
  options: EventOptions,
): Promise<EventResult> {
  return runEvent(userId, { sessionId }, options, null, (state, startDay) => {
    // the rebuild read already saw every write older than itself, including deletes it holds no entry for
    if (eventTimeMs < state.rebuiltAt) return { ...state, changed: false };
    const contribution = contributionOf(change.after.data(), state.tz, startDay);
    const applied = applyToLedger(state.ledger, sessionId, contribution, eventTimeMs);
    return { ...state, ledger: applied.ledger, changed: applied.changed };
  });
}

// the course is read again in the transaction, so a late or repeated event applies the current document
export async function applyCourseEvent(
  userId: string,
  courseId: string,
  change: DocumentChange,
  options: EventOptions,
): Promise<EventResult> {
  if (!aggregateFieldsChanged(change.before.data(), change.after.data())) {
    options.onEvent?.({ uid: userId, courseId, reads: 0, wrote: false });
    return { payload: null, reads: 0, wrote: false };
  }
  const courseRef = db.collection('users').doc(userId).collection('courses').doc(courseId);
  return runEvent(userId, { courseId }, options, courseRef, (state, _startDay, course) => {
    const hidden = state.hidden.filter(id => id !== courseId);
    if (course?.hiddenFromLeaderboard === true) hidden.push(courseId);
    hidden.sort();
    const hiddenChanged = hidden.length !== state.hidden.length || hidden.some((id, i) => id !== state.hidden[i]);
    const labelled = withLabel(state.labels, courseId, labelOf(course));
    return { ledger: state.ledger, hidden, labels: labelled.labels, changed: hiddenChanged || labelled.changed };
  });
}
