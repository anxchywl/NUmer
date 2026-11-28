type Language = 'en' | 'ru' | 'kk';

// a name has no known gender or ending, and nobody checked what its owner is doing right now
const phrases: Record<Language, string[]> = {
  en: [
    '<name> nudged you — time to study 💡',
    '<name> thinks it’s study time 👀',
    '<name> sent a nudge — let’s start',
    '<name> says: a little focus won’t hurt 🙂',
    'Study call from <name> 📚',
    'Quick nudge from <name> — let’s go',
    '<name> says it’s a good moment to study',
    'A small nudge from <name> to get started',
    '<name> thinks now’s a good time 📖',
    '<name> says: don’t miss today’s progress',
    '<name> just gave you a focus nudge',
    'Let’s go — <name> just nudged you',
  ],
  ru: [
    'Вас подталкивает <name>: время учиться 💡',
    '<name> думает, что пора учиться 👀',
    '<name> предлагает начать',
    '<name> говорит: немного сосредоточенности не повредит 🙂',
    '<name> зовёт учиться 📚',
    '<name> подталкивает вас к учёбе',
    '<name> говорит, что сейчас хорошее время для учёбы',
    '<name> напоминает: пора за учёбу',
    '<name> считает, что сейчас подходящее время 📖',
    '<name> говорит: не упустите сегодняшний прогресс',
    '<name> советует сосредоточиться',
    'Вперёд! Вас подталкивает <name>',
  ],
  kk: [
    '<name> сізді түртті: оқитын уақыт келді 💡',
    '<name> оқу уақыты келді деп ойлайды 👀',
    '<name> бастайық дейді',
    '<name> айтады: аздап зейін қойған зиян емес 🙂',
    '<name> сізді оқуға шақырады 📚',
    '<name> сабаққа отырайық дейді',
    '<name> қазір оқуға жақсы сәт дейді',
    '<name> сабаққа кірісуді ұсынады',
    '<name> қазір қолайлы уақыт деп санайды 📖',
    '<name> айтады: бүгінгі мүмкіндікті жіберіп алмаңыз',
    '<name> оқуға көңіл бөлуге кеңес береді',
    'Алға! <name> сізді түртті',
  ],
};

const titles: Record<Language, string> = { en: 'Nudge', ru: 'Напоминание', kk: 'Ескерту' };
const nameless: Record<Language, string> = { en: 'Someone', ru: 'Кто-то', kk: 'Біреу' };

export function nudgeLanguage(raw: unknown): Language {
  const code = typeof raw === 'string' ? raw.toLowerCase().slice(0, 2) : '';
  return code === 'ru' || code === 'kk' ? code : 'en';
}

export function nudgeText(language: Language, senderName: string, pick: () => number = Math.random) {
  const list = phrases[language];
  const name = senderName || nameless[language];
  return {
    title: titles[language],
    // a function, because a name may hold the patterns replace knows
    body: list[Math.floor(pick() * list.length)].replace('<name>', () => name),
  };
}
