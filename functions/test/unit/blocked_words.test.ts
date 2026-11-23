import { hasBlockedWord, loadBlockedWords } from '../../src/groups/blocked_words';

const words = loadBlockedWords(' Badword , плохо,жаман, straße,');

describe('loadBlockedWords', () => {
  it('is empty without a value, so nothing is blocked', () => {
    for (const raw of [undefined, '', ' , ']) {
      expect(loadBlockedWords(raw).size).toBe(0);
    }
    expect(hasBlockedWord('badword', loadBlockedWords(''))).toBe(false);
  });

  it('rejects an entry that is not a single word', () => {
    for (const raw of ['two words', 'ok,half-word', 'dot.ted', 'star*', '!', 'a;b']) {
      expect(() => loadBlockedWords(raw)).toThrow('is not a single word');
    }
  });

  it('names the entry by position and not by its text', () => {
    expect(() => loadBlockedWords('fine,two words')).toThrow(/^blocked word 2 is not a single word$/);
  });
});

describe('hasBlockedWord', () => {
  it('matches a whole word in any case and between punctuation', () => {
    for (const text of ['badword', 'The BADWORD club', 'a,BadWord!', 'x_badword', 'Это ПЛОХО.', 'ЖАМАН топ', 'STRASSE']) {
      expect(hasBlockedWord(text, words)).toBe(true);
    }
  });

  it('leaves a word that only contains a blocked one', () => {
    for (const text of ['badwords', 'notbadword', 'badword2', 'плохой', 'bad word', '']) {
      expect(hasBlockedWord(text, words)).toBe(false);
    }
  });

  it('sees through invisible and compatibility characters', () => {
    expect(hasBlockedWord('bad­word', words)).toBe(true);
    expect(hasBlockedWord('bad​word', words)).toBe(true);
    expect(hasBlockedWord('ｂａｄｗｏｒｄ', words)).toBe(true);
  });

  it('sees through combining marks that compose with nothing', () => {
    expect(hasBlockedWord('жаман\u0301', words)).toBe(true);
    expect(hasBlockedWord('bad\u034fword', words)).toBe(true);
    expect(hasBlockedWord('қазақ\u0301', loadBlockedWords('қазақ'))).toBe(true);
  });

  it('keeps a letter that its mark composes with', () => {
    // и and a combining breve are the letter й
    expect(hasBlockedWord('мои\u0306', loadBlockedWords('мои'))).toBe(false);
    expect(hasBlockedWord('мои\u0306', loadBlockedWords('мой'))).toBe(true);
  });
});
