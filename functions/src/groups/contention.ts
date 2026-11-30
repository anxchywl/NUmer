import * as functions from 'firebase-functions/v1';
import { db } from '../shared/admin';

const aborted = 10;

// every join changes the group document, so many at once push each other out; the app tries this one again
export async function runJoin<T>(join: (txn: FirebaseFirestore.Transaction) => Promise<T>): Promise<T> {
  try {
    return await db.runTransaction(join);
  } catch (error) {
    if ((error as { code?: unknown }).code !== aborted) throw error;
    throw new functions.https.HttpsError('aborted', 'Many people are joining. Try again.');
  }
}
