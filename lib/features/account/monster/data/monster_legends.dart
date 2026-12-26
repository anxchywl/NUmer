import 'monster_kind.dart';

// everybody knows them, nobody is named
const monsterLegends = [
  MonsterLegend(
    id: 'starman',
    hair: MonsterHat(
      height: 50,
      dip: 10,
      body:
          '<path d="M-42 8C-50-14-40-30-24-34L-20-44-6-38 4-48 14-38 28-42 28-32C44-24 50-8 42 8L32-4 24 6 14-6 4 6-6-6-16 6-26-4z" fill="#DE5427" stroke="#DE5427" stroke-width="4" stroke-linejoin="round"/><path d="M-20-30Q-24-18-22-8M0-36V-10M20-32Q24-20 20-8" fill="none" stroke="#B9401F" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: '3F6FB0',
    back:
        '<path d="M-42-6C-56 20-54 50-60 74L-46 66-40 84-26 60H26L40 84 46 66 60 74C54 50 56 20 42-6z" fill="#B9401F" stroke="#B9401F" stroke-width="4" stroke-linejoin="round"/>',
    paint:
        '<path d="M6-36L34-38 24-14 38-14 6 21 14 0 2 0z" fill="#3F86D8" stroke="#3F86D8" stroke-width="5" stroke-linejoin="round"/><path d="M8-34L31-36 21-12 35-12 9 18 17-3 5-3z" fill="#E8383F" stroke="#E8383F" stroke-width="2" stroke-linejoin="round"/>',
  ),
  MonsterLegend(
    id: 'stadium',
    hair: MonsterHat(
      height: 27,
      dip: 9,
      fall: 16,
      body:
          '<path d="M-41 20C-47-12-30-27-2-27 28-28 47-12 41 20L35 15 34 1C18-11-18-11-34 1L-35 15z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/><path d="M-24-14Q-6-20 14-17" fill="none" stroke="#4A4458" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: 'F2C531',
    clothes: 8,
    item: 24,
    back:
        '<path d="M-39 12C-47-12-30-26 0-26 30-26 47-12 39 12z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/>',
    lip:
        '<path d="M0-9C-6-15-18-13-22-4-12-2-6-2 0-5 6-2 12-2 22-4 18-13 6-15 0-9z" fill="#26222F" stroke="#26222F" stroke-width="3" stroke-linejoin="round"/>',
    neck:
        '<path d="M-34 24H-14M14 24H34M-34 38H-14M14 38H34" fill="none" stroke="#C23B36" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterLegend(
    id: 'gloomy',
    hair: MonsterHat(
      height: 42,
      dip: 10,
      body:
          '<path d="M-40 8C-44-8-40-20-30-24-34-40-8-52 14-46 36-42 44-26 34-20 44-12 44 0 40 8L34-4C14-10-14-10-34-4z" fill="#4B3327" stroke="#4B3327" stroke-width="4" stroke-linejoin="round"/><path d="M-20-26C-12-40 8-42 22-36M-8-22C2-32 16-32 26-28" fill="none" stroke="#6E4E3C" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: '6E7F5A',
    clothes: 4,
    item: 5,
  ),
  MonsterLegend(
    id: 'goth',
    hair: MonsterHat(
      height: 60,
      dip: 15,
      body:
          '<path d="M-42 10L-56-6-42-14-50-32-30-32-30-50-12-42 0-58 12-42 30-50 30-32 50-32 42-14 56-6 42 10 30 0 22 12 12-2 2 14-8-1-18 11-28 0z" fill="#26222F" stroke="#26222F" stroke-width="5" stroke-linejoin="round"/><path d="M-22-32L-14-12M2-42V-14M24-32L16-12" fill="none" stroke="#4A4458" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: '23202B',
    tones: 'EFEAE4 C5BDB8 FBF8F4 23202B',
    back:
        '<path d="M-34-14L-66-20-56-2-78 8-60 18-74 36-54 38-56 58-36 48H36L56 58 54 38 74 36 60 18 78 8 56-2 66-20 34-14z" fill="#26222F" stroke="#26222F" stroke-width="6" stroke-linejoin="round"/>',
    paint:
        '<ellipse cx="-20" cy="2" rx="20" ry="19" fill="#5B5266"/><ellipse cx="20" cy="2" rx="20" ry="19" fill="#5B5266"/>',
    underLip:
        '<path d="M-17 0C-8-8 8-9 19-2 10 11-9 11-17 0z" fill="#C2263A" stroke="#C2263A" stroke-width="4" stroke-linejoin="round"/>',
  ),
  MonsterLegend(
    id: 'king',
    hair: MonsterHat(
      height: 44,
      dip: 9,
      fall: 34,
      body:
          '<path d="M-41 34V0C-46-22-34-40-6-46 22-50 48-36 42-14 46-6 42 2 41 34L36 28 35 2C24-10 4-4-12-10-24-14-30-8-35 2L-36 28z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/><path d="M-22-22C-10-38 14-40 30-30M-14-16C0-28 18-28 30-20" fill="none" stroke="#4A4458" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: 'F7F3E8',
    clothes: 6,
    back:
        '<path d="M-41 30V0C-46-22-34-40-6-46 22-50 48-36 42-14L41 30z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/>',
    neck:
        '<path d="M-48 14L-58-16-30-6-10 26zM48 14L58-16 30-6 10 26z" fill="#FBF7EE" stroke="#FBF7EE" stroke-width="5" stroke-linejoin="round"/>',
  ),
  MonsterLegend(
    id: 'soloist',
    hair: MonsterHat(
      height: 58,
      dip: 14,
      body:
          '<circle cx="-34" cy="4" r="11" fill="#26222F"/><circle cx="-20" cy="7" r="10" fill="#26222F"/><circle cx="-6" cy="5" r="10" fill="#26222F"/><circle cx="8" cy="7" r="10" fill="#26222F"/><circle cx="22" cy="5" r="10" fill="#26222F"/><circle cx="35" cy="4" r="11" fill="#26222F"/><circle cx="-35.5" cy="2" r="9" fill="#3A2A26"/><circle cx="-21.5" cy="5" r="8" fill="#3A2A26"/><circle cx="-7.5" cy="3" r="8" fill="#3A2A26"/><circle cx="6.5" cy="5" r="8" fill="#3A2A26"/><circle cx="20.5" cy="3" r="8" fill="#3A2A26"/><circle cx="33.5" cy="2" r="9" fill="#3A2A26"/><path d="M-30-6L-34-54Q0-62 34-54L30-6z" fill="#2B2833" stroke="#2B2833" stroke-width="5" stroke-linejoin="round"/><path d="M-52-2Q0-14 52-2 40 6 0-4-40 6-52-2z" fill="#2B2833" stroke="#2B2833" stroke-width="6" stroke-linejoin="round"/><path d="M-30-14Q0-20 30-14" fill="none" stroke="#B8434B" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="-14" cy="-17" r="4" fill="#C9D2DE"/><circle cx="6" cy="-18" r="4" fill="#C9D2DE"/>',
    ),
    cloth: '2B2833',
    clothes: 6,
    item: 19,
    back:
        '<circle cx="-46" cy="14" r="16" fill="#26222F"/><circle cx="46" cy="14" r="16" fill="#26222F"/><circle cx="-52" cy="38" r="17" fill="#26222F"/><circle cx="52" cy="38" r="17" fill="#26222F"/><circle cx="-48" cy="62" r="16" fill="#26222F"/><circle cx="48" cy="62" r="16" fill="#26222F"/><circle cx="-40" cy="-4" r="14" fill="#26222F"/><circle cx="40" cy="-4" r="14" fill="#26222F"/><circle cx="-47.5" cy="12" r="14" fill="#3A2A26"/><circle cx="44.5" cy="12" r="14" fill="#3A2A26"/><circle cx="-53.5" cy="36" r="15" fill="#3A2A26"/><circle cx="50.5" cy="36" r="15" fill="#3A2A26"/><circle cx="-49.5" cy="60" r="14" fill="#3A2A26"/><circle cx="46.5" cy="60" r="14" fill="#3A2A26"/><circle cx="-41.5" cy="-6" r="12" fill="#3A2A26"/><circle cx="38.5" cy="-6" r="12" fill="#3A2A26"/>',
  ),
  MonsterLegend(
    id: 'dreamer',
    hair: MonsterHat(
      height: 22,
      dip: 9,
      fall: 44,
      body:
          '<path d="M0-20C-30-26-50-6-46 44L-36 42C-38 14-26-6 0-14 26-6 38 14 36 42L46 44C50-6 30-26 0-20z" fill="#8E5F39" stroke="#8E5F39" stroke-width="4" stroke-linejoin="round"/><path d="M0-18V-12" fill="none" stroke="#5B3A22" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: 'F6F1E4',
    back:
        '<path d="M-40-8C-56 14-54 60-50 88L-30 92H30L50 88C54 60 56 14 40-8z" fill="#7A4F2E" stroke="#7A4F2E" stroke-width="4" stroke-linejoin="round"/>',
    over:
        '<circle cx="-20" cy="0" r="19" fill="#8FC6E8" fill-opacity=".35" stroke="#B98A1C" stroke-width="3.6"/><circle cx="20" cy="0" r="19" fill="#8FC6E8" fill-opacity=".35" stroke="#B98A1C" stroke-width="3.6"/><path d="M-2-2Q0-5 2-2" fill="none" stroke="#B98A1C" stroke-width="4.8" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterLegend(
    id: 'chosen',
    hair: MonsterHat(
      height: 27,
      dip: 10,
      fall: 16,
      body:
          '<path d="M-41 20C-47-14-28-27 0-26 28-27 47-14 41 20L35 15 34-2C16-14-16-14-34-2L-35 15z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/><path d="M-26-12Q-4-18 22-14" fill="none" stroke="#4A4458" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: '23202B',
    clothes: 6,
    item: 19,
    back:
        '<path d="M-39 12C-47-12-30-26 0-26 30-26 47-12 39 12z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/>',
    neck:
        '<path d="M-46 6L-60-14-36-12-8 40-14 62H-52zM46 6L60-14 36-12 8 40 14 62H52z" fill="#23202B" stroke="#23202B" stroke-width="5" stroke-linejoin="round"/>',
  ),
  MonsterLegend(
    id: 'captain',
    hair: MonsterHat(
      height: 26,
      dip: 10,
      body:
          '<path d="M-40 6C-44-20-22-28 0-28 22-28 44-20 40 6 20-4-20-4-40 6z" fill="#B8333B" stroke="#B8333B" stroke-width="4" stroke-linejoin="round"/><path d="M-36 2Q0-9 36 2" fill="none" stroke="#8E2C35" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M22-4C30 8 26 20 32 34" fill="none" stroke="#EDB83A" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round"/><circle cx="32" cy="36" r="4.5" fill="#F6F1E4"/>',
    ),
    cloth: '7A5A3C',
    item: 19,
    back:
        '<path d="M-38 0C-54 26-46 48-54 74M-30 0C-44 40-38 60-42 88M38 0C54 26 46 48 54 74M30 0C44 40 38 60 42 88" fill="none" stroke="#3A2A22" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/><circle cx="-54" cy="76" r="5" fill="#EDB83A"/><circle cx="42" cy="90" r="5" fill="#F2545B"/><circle cx="54" cy="76" r="5" fill="#5B8DEF"/><circle cx="-42" cy="90" r="5" fill="#F6F1E4"/>',
    lip:
        '<path d="M-3-8Q-12-12-20-4M3-8Q12-12 20-4" fill="none" stroke="#3A2A22" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M-5 14L-7 28M5 14L7 28" fill="none" stroke="#3A2A22" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><circle cx="-7" cy="30" r="3.4" fill="#EDB83A"/><circle cx="7" cy="30" r="3.4" fill="#EDB83A"/>',
  ),
  MonsterLegend(
    id: 'diva',
    hair: MonsterHat(
      height: 34,
      dip: 9,
      body:
          '<circle cx="-32" cy="-6" r="16" fill="#D9B24E"/><circle cx="34" cy="-4" r="14" fill="#D9B24E"/><circle cx="-12" cy="-17" r="16" fill="#D9B24E"/><circle cx="12" cy="-17" r="17" fill="#D9B24E"/><circle cx="28" cy="-12" r="14" fill="#D9B24E"/><circle cx="-2" cy="-6" r="13" fill="#D9B24E"/><circle cx="-22" cy="2" r="10" fill="#D9B24E"/><circle cx="-33.5" cy="-8" r="14" fill="#F6DC8C"/><circle cx="32.5" cy="-6" r="12" fill="#F6DC8C"/><circle cx="-13.5" cy="-19" r="14" fill="#F6DC8C"/><circle cx="10.5" cy="-19" r="15" fill="#F6DC8C"/><circle cx="26.5" cy="-14" r="12" fill="#F6DC8C"/><circle cx="-3.5" cy="-8" r="11" fill="#F6DC8C"/><circle cx="-23.5" cy="0" r="8" fill="#F6DC8C"/>',
    ),
    cloth: 'FBF7EE',
    item: 19,
    back:
        '<circle cx="-44" cy="6" r="17" fill="#D9B24E"/><circle cx="44" cy="6" r="17" fill="#D9B24E"/><circle cx="-48" cy="28" r="16" fill="#D9B24E"/><circle cx="48" cy="28" r="16" fill="#D9B24E"/><circle cx="-42" cy="48" r="14" fill="#D9B24E"/><circle cx="42" cy="48" r="14" fill="#D9B24E"/><circle cx="-45.5" cy="4" r="15" fill="#F6DC8C"/><circle cx="42.5" cy="4" r="15" fill="#F6DC8C"/><circle cx="-49.5" cy="26" r="14" fill="#F6DC8C"/><circle cx="46.5" cy="26" r="14" fill="#F6DC8C"/><circle cx="-43.5" cy="46" r="12" fill="#F6DC8C"/><circle cx="40.5" cy="46" r="12" fill="#F6DC8C"/>',
    paint:
        '<path d="M-34-14l-8-6M-38-6l-9-2M34-14l8-6M38-6l9-2" fill="none" stroke="#1F1B2B" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"/>',
    underLip:
        '<path d="M-18-1C-10-10-4-9 0-6 4-9 10-10 18-1 10 11-10 11-18-1z" fill="#D8283C" stroke="#D8283C" stroke-width="3" stroke-linejoin="round"/>',
    lip: '<circle cx="24" cy="-8" r="2.4" fill="#1F1B2B"/>',
  ),
  MonsterLegend(
    id: 'painter',
    hair: MonsterHat(
      height: 34,
      dip: 11,
      body:
          '<path d="M0-10C-20-24-46-12-42 16L-32 6C-24-4-12-6 0-4 12-6 24-4 32 6L42 16C46-12 20-24 0-10z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/><g transform="translate(-28 -14)"><circle cx="9" cy="0" r="6" fill="#F2545B"/><circle cx="2.78147" cy="8.55941" r="6" fill="#F2545B"/><circle cx="-7.28076" cy="5.29061" r="6" fill="#F2545B"/><circle cx="-7.28174" cy="-5.28926" r="6" fill="#F2545B"/><circle cx="2.77988" cy="-8.55992" r="6" fill="#F2545B"/><circle cx="0" cy="0" r="5" fill="#F9D94C"/></g><g transform="translate(28 -14)"><circle cx="9" cy="0" r="6" fill="#F08FB4"/><circle cx="2.78147" cy="8.55941" r="6" fill="#F08FB4"/><circle cx="-7.28076" cy="5.29061" r="6" fill="#F08FB4"/><circle cx="-7.28174" cy="-5.28926" r="6" fill="#F08FB4"/><circle cx="2.77988" cy="-8.55992" r="6" fill="#F08FB4"/><circle cx="0" cy="0" r="5" fill="#F9D94C"/></g><g transform="translate(0 -22)"><circle cx="9" cy="0" r="6" fill="#F2545B"/><circle cx="2.78147" cy="8.55941" r="6" fill="#F2545B"/><circle cx="-7.28076" cy="5.29061" r="6" fill="#F2545B"/><circle cx="-7.28174" cy="-5.28926" r="6" fill="#F2545B"/><circle cx="2.77988" cy="-8.55992" r="6" fill="#F2545B"/><circle cx="0" cy="0" r="5" fill="#F9D94C"/></g><path d="M-15-22q4-8 10-4-2 8-10 4zM15-24q-4-8-10-4 2 8 10 4z" fill="#4E9E3E" stroke="#4E9E3E" stroke-width="3" stroke-linejoin="round"/>',
    ),
    cloth: 'C23B36',
    item: 19,
    back:
        '<path d="M-40-4C-54 20-48 44-44 58L-30 50V0zM40-4C54 20 48 44 44 58L30 50V0z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/>',
    over:
        '<path d="M-36-17Q-20-27-3-18Q0-16 3-18Q20-27 36-17" fill="none" stroke="#1F1B2B" stroke-width="5.4" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterLegend(
    id: 'genius',
    hair: MonsterHat(
      height: 48,
      dip: 8,
      body:
          '<path d="M-40 6L-54-8-40-14-44-30-26-28-20-44-6-34 6-46 16-32 32-40 34-24 48-22 42-10 54 0 40 6C26-10-26-10-40 6z" fill="#F6F6F9" stroke="#F6F6F9" stroke-width="5" stroke-linejoin="round"/><path d="M-22-26L-16-14M4-34V-18M26-26L20-14" fill="none" stroke="#C9C9D4" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: '8A7A66',
    clothes: 8,
    item: 0,
    back:
        '<path d="M-34-10L-64-20-54-4-72 6-54 14-66 32-44 32-36 44H36L44 32 66 32 54 14 72 6 54-4 64-20 34-10z" fill="#E9E9EE" stroke="#E9E9EE" stroke-width="7" stroke-linejoin="round"/>',
    lip:
        '<path d="M0-10C-8-17-22-13-27-2-18 0-8 0 0-4 8 0 18 0 27-2 22-13 8-17 0-10z" fill="#F1F1F5" stroke="#F1F1F5" stroke-width="4" stroke-linejoin="round"/><path d="M-16-8L-12-4M16-8L12-4" fill="none" stroke="#C9C9D4" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterLegend(
    id: 'changes',
    hair: MonsterHat(
      height: 34,
      dip: 16,
      body:
          '<path d="M-42 14C-50-12-34-30-6-28 26-34 50-14 42 14L34 2 26 14 14-2 4 12-8-2-18 13-28 1z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/><path d="M-20-18Q-14-10-14-4M2-22V-6M22-18Q20-10 20-4" fill="none" stroke="#4A4458" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: '23202B',
    clothes: 7,
    item: 24,
    back:
        '<path d="M-40-8C-54 10-50 38-52 56L-40 50-34 62-24 48H24L34 62 40 50 52 56C50 38 54 10 40-8z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/>',
  ),
];
