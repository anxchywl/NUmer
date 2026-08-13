const texts = {
  en: {
    title: 'Join the study group',
    note: 'Open the invite in NUmer.',
    open: 'Open in NUmer',
    store: 'Get the app',
    hint: 'New here? Install NUmer, then tap the link again.',
    desk: 'Open this link on your phone.',
  },
  ru: {
    title: 'Вступите в учебную группу',
    note: 'Откройте приглашение в NUmer.',
    open: 'Открыть в NUmer',
    store: 'Скачать приложение',
    hint: 'Впервые здесь? Установите NUmer и нажмите на ссылку ещё раз.',
    desk: 'Откройте эту ссылку на телефоне.',
  },
  kk: {
    title: 'Оқу тобына қосылыңыз',
    note: 'Шақыруды NUmer қолданбасында ашыңыз.',
    open: 'NUmer арқылы ашу',
    store: 'Қолданбаны жүктеу',
    hint: 'Алғаш рет пе? NUmer орнатып, сілтемені қайта басыңыз.',
    desk: 'Бұл сілтемені телефоннан ашыңыз.',
  },
};

const wanted = navigator.languages.map((tag) => tag.slice(0, 2));
const language = wanted.find((tag) => tag in texts) ?? 'en';
const text = texts[language];
const byId = (id) => document.getElementById(id);

const isAndroid = /android/i.test(navigator.userAgent);
const isApple = /iphone|ipad|ipod/i.test(navigator.userAgent)
  || (navigator.maxTouchPoints > 1 && /macintosh/i.test(navigator.userAgent));
const token = location.pathname.match(/^\/g\/([A-Za-z0-9]{8})\/?$/)?.[1];

document.documentElement.lang = language;
for (const id of ['title', 'note', 'open', 'store', 'hint']) byId(id).textContent = text[id];

if (isAndroid) byId('store').href = 'https://play.google.com/store/apps/details?id=app.anx.numer';

if (!token) {
  byId('title').textContent = 'NUmer';
  byId('note').hidden = true;
  byId('hint').hidden = true;
} else if (isAndroid || isApple) {
  byId('open').href = `numer://g/${token}`;
  byId('open').hidden = false;
} else {
  byId('note').textContent = text.desk;
  byId('hint').hidden = true;
}
