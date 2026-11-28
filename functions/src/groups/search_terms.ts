import { db } from '../shared/admin';

// the app cuts what is typed at the same length, GroupSearch in the app prepares text the same way
const maxTermLength = 24;

function searchText(name: unknown): string {
  if (typeof name !== 'string') return '';
  return name.toLowerCase().replace(/[^\p{L}\p{M}\p{N}]+/gu, ' ').trim();
}

// every beginning of the name from each of its words on, so "linear alg" and "alg" both match
export function searchTerms(name: unknown): string[] {
  const words = searchText(name).split(' ').filter(Boolean);
  const terms = new Set<string>();
  words.forEach((_, first) => {
    const rest = Array.from(words.slice(first).join(' ')).slice(0, maxTermLength);
    rest.forEach((_, last) => terms.add(rest.slice(0, last + 1).join('').trimEnd()));
  });
  return [...terms];
}

export function hasSearchTerms(data: FirebaseFirestore.DocumentData): boolean {
  const wanted = searchTerms(data.name);
  const stored = data.searchTerms;
  return Array.isArray(stored) && stored.length === wanted.length && wanted.every((term, i) => term === stored[i]);
}

// the current name decides, so a late event cannot bring back the words of an older one
export async function syncSearchTerms(groupId: string): Promise<boolean> {
  const ref = db.collection('groups').doc(groupId);
  return db.runTransaction(async (txn) => {
    const group = (await txn.get(ref)).data();
    if (!group || hasSearchTerms(group)) return false;
    txn.update(ref, { searchTerms: searchTerms(group.name) });
    return true;
  });
}
