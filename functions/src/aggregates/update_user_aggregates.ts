import * as admin from 'firebase-admin';
import { Timestamp } from 'firebase-admin/firestore';
import { db } from '../shared/admin';
import {
  Contribution,
  splitPayload,
  derivePayload,
  localDays,
  timezoneOf,
  UserFields,
  userFieldsOf,
} from './derive';
import { CourseLabel, labelsOfCourses } from './labels';
import { contributionOf } from './ledger';
import { deletionMarkerRef } from '../shared/user_writes';

// bounds the reads of one event and the ledger size; the newest sessions are the ones kept
export const MAX_WINDOW_SESSIONS = 2000;
const DAY_MS = 24 * 3600 * 1000;

export interface LegacyInputs {
  userExists: boolean;
  user: UserFields;
  hiddenCourseIds: Set<string>;
  labels: Map<string, CourseLabel>;
  contributions: Contribution[];
  reads: number;
}

export async function loadLegacyInputs(userId: string, now: Date): Promise<LegacyInputs> {
  const userRef = db.collection('users').doc(userId);
  const profileSnap = await userRef.get();
  const user = userFieldsOf(profileSnap.data());
  const timezoneOffsetMinutes = timezoneOf(user);
  const days = localDays(timezoneOffsetMinutes, now);

  const coursesSnap = await userRef.collection('courses').get();
  const hiddenCourseIds = new Set<string>();
  coursesSnap.docs.forEach(doc => {
    if (doc.data().hiddenFromLeaderboard === true) {
      hiddenCourseIds.add(doc.id);
    }
  });
  const labels = labelsOfCourses(coursesSnap.docs);
  // the window ends with today, so sessions dated later cannot take the newest places
  const windowEnd = new Date(days.breakdownQueryStart.getTime() + 35 * DAY_MS);
  const sessionsSnap = await userRef
    .collection('sessions')
    .where('startUtc', '>=', Timestamp.fromDate(days.breakdownQueryStart))
    .where('startUtc', '<', Timestamp.fromDate(windowEnd))
    .orderBy('startUtc', 'desc')
    .limit(MAX_WINDOW_SESSIONS)
    .get();

  const contributions: Contribution[] = [];
  sessionsSnap.docs.forEach(sdoc => {
    const value = contributionOf(sdoc.data(), timezoneOffsetMinutes, days.windowStartDay);
    if (!value) return;
    contributions.push({ sessionId: sdoc.id, courseId: value.c, day: value.d, seconds: value.s });
  });

  return {
    userExists: profileSnap.exists,
    user,
    hiddenCourseIds,
    labels,
    contributions,
    reads: 1 + coursesSnap.size + sessionsSnap.size,
  };
}

export function aggregateRefs(userId: string, groupIds: string[]) {
  return [
    ...groupIds.map(groupId => db.collection('groups').doc(groupId).collection('aggregates').doc(userId)),
    db.collection('users').doc(userId).collection('aggregates').doc('statistics'),
  ];
}

export function breakdownRef(userId: string) {
  return db.collection('users').doc(userId).collection('aggregates').doc('courseBreakdown');
}

export function withUpdatedAt<T extends object>(data: T) {
  return { ...data, updatedAt: admin.firestore.FieldValue.serverTimestamp() };
}

// the heavy reads stay outside so sync bursts do not abort each other; memberships come from the
// transaction so a group just left is not written again
export async function updateUserAggregates(userId: string, now = new Date()) {
  const inputs = await loadLegacyInputs(userId, now);
  if (!inputs.userExists) return { payload: null, reads: inputs.reads };
  const payload = derivePayload({
    userId,
    user: inputs.user,
    hiddenCourseIds: inputs.hiddenCourseIds,
    labels: inputs.labels,
    contributions: inputs.contributions,
    now,
  });
  const userRef = db.collection('users').doc(userId);
  const { stats, breakdown } = splitPayload(payload);
  const data = withUpdatedAt(stats);
  return db.runTransaction(async (txn) => {
    const [user, marker] = await txn.getAll(userRef, deletionMarkerRef(userId));
    const memberships = await txn.get(userRef.collection('groupMemberships'));
    const reads = inputs.reads + 2 + memberships.size;
    if (!user.exists || marker.exists) return { payload: null, reads };
    const groupIds = memberships.docs.map(d => d.id);
    txn.update(userRef, { groupIds });
    for (const ref of aggregateRefs(userId, groupIds)) {
      txn.set(ref, data, { merge: true });
    }
    txn.set(breakdownRef(userId), withUpdatedAt(breakdown));
    return { payload, reads };
  });
}
