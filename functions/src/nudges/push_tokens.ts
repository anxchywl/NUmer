import * as admin from 'firebase-admin';
import { db } from '../shared/admin';

const maxTokensPerSend = 500;
const deadTokenCodes = ['messaging/registration-token-not-registered', 'messaging/invalid-registration-token'];

export interface PushToken {
  token: string;
  ref: FirebaseFirestore.DocumentReference;
}

// older app versions stored the token in a field of a document with another id
export function pushTokens(snap: FirebaseFirestore.QuerySnapshot): PushToken[] {
  const byToken = new Map<string, PushToken>();
  for (const doc of snap.docs) {
    const token = (doc.data().token as unknown) ?? doc.id;
    if (typeof token !== 'string' || token.trim().length === 0 || byToken.has(token)) continue;
    byToken.set(token, { token, ref: doc.ref });
  }
  return [...byToken.values()];
}

function chunks<T>(items: T[], size: number): T[][] {
  return Array.from({ length: Math.ceil(items.length / size) }, (_, i) => items.slice(i * size, (i + 1) * size));
}

export async function sendToTokens(
  tokens: PushToken[],
  message: Omit<admin.messaging.MulticastMessage, 'tokens'>,
): Promise<number> {
  let delivered = 0;
  const dead: FirebaseFirestore.DocumentReference[] = [];
  for (const group of chunks(tokens, maxTokensPerSend)) {
    const response = await admin.messaging().sendEachForMulticast({ ...message, tokens: group.map((t) => t.token) });
    delivered += response.successCount;
    response.responses.forEach((result, index) => {
      if (!result.success && deadTokenCodes.includes(result.error?.code ?? '')) dead.push(group[index].ref);
    });
  }
  for (const refs of chunks(dead, maxTokensPerSend)) {
    const batch = db.batch();
    refs.forEach((ref) => batch.delete(ref));
    await batch.commit();
  }
  return delivered;
}
