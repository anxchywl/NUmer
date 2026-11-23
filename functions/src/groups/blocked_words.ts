const wordPattern = /^[\p{L}\p{M}\p{N}]+$/u;
const separatorPattern = /[^\p{L}\p{M}\p{N}]+/u;

// invisible characters and the marks left uncomposed are dropped so they cannot change a word,
// and upper then lower case folds forms that lowercasing alone keeps apart
function fold(text: string): string {
  return text.normalize('NFKC').replace(/\p{Cf}/gu, '').replace(/\p{Mn}/gu, '').toUpperCase().toLowerCase();
}

export function loadBlockedWords(raw: string | undefined): ReadonlySet<string> {
  const entries = (raw ?? '').split(',').map((entry) => entry.trim()).filter(Boolean);
  return new Set(entries.map((entry, index) => {
    const word = fold(entry);
    if (!wordPattern.test(word)) throw new Error(`blocked word ${index + 1} is not a single word`);
    return word;
  }));
}

export function hasBlockedWord(text: string, words: ReadonlySet<string>): boolean {
  return fold(text).split(separatorPattern).some((word) => words.has(word));
}
