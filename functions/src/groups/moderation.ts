import * as functions from 'firebase-functions/v1';
import * as admin from 'firebase-admin';
import { db } from '../shared/admin';
import { isStaleEvent } from '../shared/event_age';
import { openToPublic } from './invite_store';
import { hasBlockedWord, loadBlockedWords } from './blocked_words';
import { hasSearchTerms, syncSearchTerms } from './search_terms';

// read at load time so that an invalid list fails the deploy
const blockedWords = loadBlockedWords(process.env.GROUP_BLOCKED_WORDS);

// what a blocked field becomes when the write had no clean earlier value
const fallbacks = { name: 'Group', description: '' };
type Field = keyof typeof fallbacks;
const fields = Object.keys(fallbacks) as Field[];

function blockedFields(data: FirebaseFirestore.DocumentData): Field[] {
  return fields.filter((field) => typeof data[field] === 'string' && hasBlockedWord(data[field], blockedWords));
}

function replacement(field: Field, previous: unknown): string {
  const clean = typeof previous === 'string' && !hasBlockedWord(previous, blockedWords);
  return clean ? previous : fallbacks[field];
}

// the current document decides, so a late event cannot undo a newer clean name
async function replaceBlockedText(
  groupRef: FirebaseFirestore.DocumentReference,
  before: FirebaseFirestore.DocumentData | undefined,
): Promise<Field[]> {
  return db.runTransaction(async (txn) => {
    const current = (await txn.get(groupRef)).data();
    if (!current) return [];
    const changes = blockedFields(current)
      .map((field) => [field, replacement(field, before?.[field])] as const)
      .filter(([field, value]) => value !== current[field]);
    if (changes.length === 0) return [];
    txn.update(groupRef, {
      ...Object.fromEntries(changes),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return changes.map(([field]) => field);
  });
}

// a trigger and not a callable, because installed versions create and rename groups by writing directly
export const onGroupWrite = functions
  .runWith({ failurePolicy: true })
  .firestore.document('groups/{groupId}')
  .onWrite(async (change, context) => {
    const after = change.after.data();
    if (!after) return;
    const becamePublic = change.before.data()?.visibility === 'private' && after.visibility === 'public';
    const isBlocked = blockedFields(after).length > 0;
    const isUnsearchable = !isBlocked && !hasSearchTerms(after);
    if (!becamePublic && !isBlocked && !isUnsearchable) return;
    if (isStaleEvent(context, 'onGroupWrite')) return;
    const { groupId } = context.params;
    if (becamePublic) await openToPublic(groupId, Date.parse(context.timestamp));
    // a replaced name writes the group again and gets its words then
    if (isUnsearchable) await syncSearchTerms(groupId);
    if (!isBlocked) return;
    const replaced = await replaceBlockedText(db.collection('groups').doc(groupId), change.before.data());
    if (replaced.length === 0) return;
    // the text itself is user content and stays out of the logs
    functions.logger.warn('group_text_replaced', { groupId, fields: replaced });
  });
