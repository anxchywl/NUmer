import { hasSearchTerms, searchTerms } from '../../src/groups/search_terms';

describe('searchTerms', () => {
  it('has every beginning from each word on, in lower case', () => {
    expect(searchTerms('Big Ox')).toEqual(['b', 'bi', 'big', 'big o', 'big ox', 'o', 'ox']);
  });

  it('reads punctuation as a gap and keeps the letters of every alphabet', () => {
    expect(searchTerms('CSCI-151 & C++')).toEqual(expect.arrayContaining(['csci 151', '151 c', 'c']));
    expect(searchTerms('Қазақ тілі')).toEqual(expect.arrayContaining(['қаз', 'тіл']));
    expect(searchTerms('🔥!')).toEqual([]);
    expect(searchTerms(undefined)).toEqual([]);
  });

  it('stays small for the longest name', () => {
    const terms = searchTerms(Array.from({ length: 30 }, (_, i) => String.fromCharCode(97 + (i % 26))).join(' '));
    expect(terms.length).toBeLessThanOrEqual(30 * 24);
    expect(Math.max(...terms.map((term) => term.length))).toBeLessThanOrEqual(24);
  });

  it('tells a group whose words are missing or of an older name', () => {
    expect(hasSearchTerms({ name: 'Ox', searchTerms: ['o', 'ox'] })).toBe(true);
    expect(hasSearchTerms({ name: 'Ox' })).toBe(false);
    expect(hasSearchTerms({ name: 'Ex', searchTerms: ['o', 'ox'] })).toBe(false);
  });
});
