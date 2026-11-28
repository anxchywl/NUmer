import { nudgeLanguage, nudgeText } from '../../src/nudges/nudge_text';

const all = (language: 'en' | 'ru' | 'kk', name = 'Aru') =>
  Array.from({ length: 12 }, (_, i) => nudgeText(language, name, () => i / 12).body);

describe('nudge text', () => {
  it('follows the language of the receiver and falls back to English', () => {
    expect(['ru', 'kk', 'kk_KZ', 'RU', 'en', 'de', undefined, 7].map(nudgeLanguage)).toEqual([
      'ru', 'kk', 'kk', 'ru', 'en', 'en', 'en', 'en',
    ]);
    expect(nudgeText('ru', 'Aru').title).toBe('Напоминание');
  });

  it('names the sender once in every phrase', () => {
    for (const language of ['en', 'ru', 'kk'] as const) {
      const bodies = all(language);
      expect(new Set(bodies).size).toBe(12);
      for (const body of bodies) expect(body.split('Aru')).toHaveLength(2);
    }
  });

  it('does not claim that the sender studies or waits', () => {
    expect(all('en').join()).not.toMatch(/is studying|is waiting|is on it|together|streak/);
    expect(all('ru').join()).not.toMatch(/учится|ждёт|уже в деле|вместе/);
    expect(all('kk').join()).not.toMatch(/оқып жатыр|күтіп тұр|бірге/);
  });

  it('keeps a name with replacement patterns and has a word for none', () => {
    expect(all('en', '$& $1')[0]).toBe('$& $1 nudged you — time to study 💡');
    expect(all('kk', '')[2]).toBe('Біреу бастайық дейді');
  });
});
