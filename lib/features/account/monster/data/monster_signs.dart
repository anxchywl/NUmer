// what is written on a sign, the same in every language
const monsterSigns = [
  ...['ok', 'no', 'later', 'why', 'C+', 'hm', 'same', '5 min', 'BRB'],
  ...['IDK', 'TL;DR', 'AFK', 'SOS', 'N/A', 'TBA', 'WIP', 'NPC', 'TMI'],
  ...['LOL', 'RIP GPA', 'ZZZ', 'ASAP*', 'FYI: no', 'GG', 'IOU 5', 'meh'],
];

// some types have signs of their own
const monsterSignsOf = {
  'nerd': ['A+', 'FYI', 'A++'],
  'careless': ['IDC', 'N/A', 'YOLO', 'meh'],
  'nightBefore': ['SOS', 'ZZZ', '3 AM', 'HELP'],
  'gamer': ['GG', 'AFK', 'NPC', 'LAG'],
  'founder': ['CEO', 'MVP', 'IPO?', 'CEO*'],
  'ghost': ['AFK', 'BRB', '5 min', 'later'],
  'theorist': ['WHY', 'C C C', '???'],
  'eternal': ['TBA', '7th yr', 'later'],
  'foodie': ['NOM', 'BRB', 'FREE?'],
  'noIdea': ['IDK', '???', 'TBA', 'why'],
  'it': ['404', 'NaN', 'F5', 'WIP', '0 bugs*'],
  'economist': ['ROI?', 'IOU 5', '-99%'],
  'mathematician': ['1=2', 'π≈3', '√-1', 'QED?'],
  'medic': ['Rx: nap', 'ICU', 'OMG'],
  'engineer': ['DIY', 'WIP', 'π=3'],
  'scientist': ['c > v', 'E=mc³', 'H2O?', 'oops'],
  'lawyer': ['N/A', 'why', 'T&C'],
  'philosopher': ['WHY', 'IDK', 'Y?', 'I am?'],
  'designer': ['WIP', 'v99', 'Aa', 'final2'],
};

// what they were arrested for, in two short lines
const monsterCharges = [
  ...[('STOLE', 'A PEN'), ('LATE', '40 TIMES'), ('NO', 'SLEEP')],
  ...[('ATE YOUR', 'LUNCH'), ('SNORED', 'IN CLASS'), ('CTRL+C', 'CTRL+V')],
  ...[('REPLIED', 'TO ALL'), ('LEFT YOU', 'ON READ'), ('SAID', '5 MIN')],
  ...[('COMIC', 'SANS'), ('GROUP', 'GHOST'), ('NO', 'SOURCES')],
  ...[('TOOK', '2 SEATS'), ('AI', 'DID IT'), ('0 PAGES', 'READ')],
  ...[
    ('FISH IN', 'MICROWAVE'),
    ('SAT IN', 'YOUR SEAT'),
    ('PINEAPPLE', 'PIZZA'),
  ],
  ...[('WI-FI', 'THEFT'), ('FAKE', 'COUGH'), ('TOLD THE', 'ENDING')],
];
