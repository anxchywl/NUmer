import * as admin from 'firebase-admin';
import { randomInt } from 'crypto';
import { db } from '../shared/admin';
import { clock } from '../shared/clock';

// without characters that are easy to mix up when read aloud
const alphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';
const tokenLength = 8;
const dayMs = 24 * 3600 * 1000;

export const tokenPattern = /^[A-Za-z0-9]{8}$/;

// in days, 0 never ends
export const lifetimes = [0, 1, 7, 30];
export const defaultLifetime = 7;

type Txn = FirebaseFirestore.Transaction;
type Snapshot = FirebaseFirestore.DocumentSnapshot;

export interface Invite {
  token: string;
  lifetimeDays: number;
  expiresAtMs: number | null;
}

export const inviteRef = (token: string) => db.collection('groupInvites').doc(token);

const newToken = () =>
  Array.from({ length: tokenLength }, () => alphabet[randomInt(alphabet.length)]).join('');

export const isPublic = (group: Snapshot) => (group.data()?.visibility ?? 'public') === 'public';

// a link anybody in a public group could share must not open it once it is private
export function isInviteOpen(invite: Snapshot, group: Snapshot): boolean {
  if (!invite.exists || !group.exists) return false;
  const ends = invite.data()?.expiresAt as admin.firestore.Timestamp | null | undefined;
  if (ends && ends.toMillis() <= clock.now()) return false;
  return isPublic(group) || invite.data()?.wasPublic !== true;
}

// every link of the group, so replacing one leaves no other behind
export async function readInvites(txn: Txn, groupId: string): Promise<Snapshot[]> {
  return (await txn.get(db.collection('groupInvites').where('groupId', '==', groupId))).docs;
}

export function toInvite(invite: Snapshot): Invite {
  const data = invite.data() ?? {};
  return {
    token: invite.id,
    lifetimeDays: data.lifetimeDays ?? 0,
    expiresAtMs: (data.expiresAt as admin.firestore.Timestamp | null)?.toMillis() ?? null,
  };
}

// keeps the token of one link or makes a new one, and closes all the others
export function writeInvite(
  txn: Txn,
  group: Snapshot,
  lifetimeDays: number,
  invites: Snapshot[],
  kept?: Snapshot,
): Invite {
  for (const invite of invites) {
    if (invite.id !== kept?.id) txn.delete(invite.ref);
  }
  const expiresAtMs = lifetimeDays === 0 ? null : clock.now() + lifetimeDays * dayMs;
  const invite = {
    groupId: group.id,
    lifetimeDays,
    wasPublic: isPublic(group),
    expiresAt: expiresAtMs === null ? null : admin.firestore.Timestamp.fromMillis(expiresAtMs),
  };
  const token = kept?.id ?? newToken();
  // a token in use fails the write instead of taking the link of another group
  if (kept) txn.set(kept.ref, invite);
  else txn.create(inviteRef(token), invite);
  return { token, lifetimeDays, expiresAtMs };
}

const secretsRef = (groupId: string) =>
  db.collection('groups').doc(groupId).collection('secrets').doc('settings');

// versions before links let people in with a code, which nobody can see or change any more
export const dropJoinCode = (txn: Txn, groupId: string) =>
  txn.set(secretsRef(groupId), { joinCode: admin.firestore.FieldValue.delete() }, { merge: true });

// removing somebody from a public group replaces no link, so what they know from its private
// time must not open it once it is private again
export async function openToPublic(groupId: string, becamePublicMs: number) {
  const isOlder = (doc: Snapshot) => doc.exists && doc.updateTime!.toMillis() < becamePublicMs;
  await db.runTransaction(async (txn) => {
    const invites = (await readInvites(txn, groupId)).filter(isOlder);
    const secrets = await txn.get(secretsRef(groupId));
    for (const invite of invites) {
      const ends = invite.data()?.expiresAt as admin.firestore.Timestamp | null | undefined;
      if (ends && ends.toMillis() <= clock.now()) txn.delete(invite.ref);
      else txn.update(invite.ref, { wasPublic: true, lifetimeDays: 0, expiresAt: null });
    }
    if (isOlder(secrets)) dropJoinCode(txn, groupId);
  });
}
