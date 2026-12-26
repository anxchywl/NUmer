import 'monster_kind.dart';

// every crowd on the campus, at its loudest
const monsterSubcultures = [
  MonsterLegend(
    id: 'punk',
    hair: MonsterHat(
      height: 62,
      dip: 6,
      body:
          '<path d="M-15 6L-34-22-17-18-28-46-9-32-4-62 7-36 22-54 18-26 36-32 15 6Q0 11-15 6z" fill="#E23D7D" stroke="#E23D7D" stroke-width="4" stroke-linejoin="round"/><path d="M-14-24L-6-2M0-42V-6M16-28L8-2" fill="none" stroke="#A8235A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: '23202B',
    item: 19,
    lip:
        '<circle cx="11" cy="17" r="4.5" fill="none" stroke="#C9D2DE" stroke-width="3"/>',
    hasNecklace: true,
    neck:
        '<path d="M-50 2Q0 34 50 2" fill="none" stroke="#26222F" stroke-width="13" stroke-linecap="round" stroke-linejoin="round"/><path d="M-39 14.9l5 13 5-13z" fill="#C9D2DE" stroke="#C9D2DE" stroke-width="2" stroke-linejoin="round"/><path d="M-22 19.5l5 13 5-13z" fill="#C9D2DE" stroke="#C9D2DE" stroke-width="2" stroke-linejoin="round"/><path d="M-5 21.0l5 13 5-13z" fill="#C9D2DE" stroke="#C9D2DE" stroke-width="2" stroke-linejoin="round"/><path d="M12 19.5l5 13 5-13z" fill="#C9D2DE" stroke="#C9D2DE" stroke-width="2" stroke-linejoin="round"/><path d="M29 14.9l5 13 5-13z" fill="#C9D2DE" stroke="#C9D2DE" stroke-width="2" stroke-linejoin="round"/>',
  ),
  MonsterLegend(
    id: 'emo',
    hair: MonsterHat(
      height: 34,
      dip: 8,
      fall: 36,
      body:
          '<path d="M-42 30C-54-8-36-36-4-35 32-38 52-12 45 36L38 26 35 42 29 32 21 38C21 20 7 3-12-2-24 4-32 14-34 26z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/><path d="M-6-28C16-22 32-4 32 26M8-30C28-24 40-6 40 14" fill="none" stroke="#E23D7D" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: '2B2833',
    clothes: 8,
    item: 4,
    back:
        '<path d="M-40-6C-56 20-50 46-58 66L-44 58-38 74-26 56H26L38 74 44 58 58 66C50 46 56 20 40-6z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/>',
    paint: '<ellipse cx="-18" cy="1" rx="20" ry="19" fill="#6B4A72"/>',
  ),
  MonsterLegend(
    id: 'raven',
    hair: MonsterHat(
      height: 26,
      dip: 8,
      fall: 40,
      body:
          '<path d="M0-22C-34-28-52-4-46 40L-36 34C-38 12-28-4 0-12 28-4 38 12 36 34L46 40C52-4 34-28 0-22z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/>',
    ),
    cloth: '23202B',
    item: 19,
    tones: 'EFEAE4 C5BDB8 FBF8F4 23202B',
    back:
        '<path d="M-40-8C-58 16-56 64-56 94L-34 100H34L56 94C56 64 58 16 40-8z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/>',
    paint:
        '<ellipse cx="-18" cy="0" rx="19.5" ry="18.5" fill="#6B4A72"/><ellipse cx="18" cy="0" rx="19.5" ry="18.5" fill="#6B4A72"/>',
    underLip:
        '<path d="M-16-1C-8-10-4-8 0-5 4-8 8-10 16-1 9 10-9 10-16-1z" fill="#8E2F55" stroke="#8E2F55" stroke-width="3" stroke-linejoin="round"/>',
    hasNecklace: true,
    neck:
        '<path d="M-50 0Q0 26 50 0" fill="none" stroke="#26222F" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/><path d="M0 18V40M-7 25H7" fill="none" stroke="#C9D2DE" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterLegend(
    id: 'hippie',
    hair: MonsterHat(
      height: 24,
      dip: 8,
      fall: 46,
      body:
          '<path d="M0-20C-34-28-54-4-46 46L-34 42C-38 14-26-6 0-14 26-6 38 14 34 42L46 46C54-4 34-28 0-20z" fill="#A8642F" stroke="#A8642F" stroke-width="4" stroke-linejoin="round"/><path d="M-42 6Q0-12 42 6" fill="none" stroke="#5FC24F" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="0" cy="-5" r="6" fill="#FBF7EE"/><circle cx="0" cy="-5" r="2.5" fill="#F9D94C"/>',
    ),
    cloth: 'E08A3C',
    item: 19,
    back:
        '<path d="M-40-8C-58 14-54 66-52 92L-30 96H30L52 92C54 66 58 14 40-8z" fill="#8E5226" stroke="#8E5226" stroke-width="4" stroke-linejoin="round"/>',
    over:
        '<circle cx="-19" cy="0" r="18" fill="#F08FB4" fill-opacity=".5" stroke="#8E3F66" stroke-width="3.6"/><circle cx="19" cy="0" r="18" fill="#F08FB4" fill-opacity=".5" stroke="#8E3F66" stroke-width="3.6"/><path d="M-1-2Q0-4 1-2" fill="none" stroke="#8E3F66" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"/>',
    hasNecklace: true,
    neck:
        '<path d="M-48 0Q0 40 48 0" fill="none" stroke="#7A4F2E" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><circle cx="0" cy="34" r="11" fill="#FBF7EE"/><circle cx="0" cy="34" r="9.5" fill="none" stroke="#3A7F5A" stroke-width="3"/><path d="M0 25V43M0 34l-6 6M0 34l6 6" fill="none" stroke="#3A7F5A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterLegend(
    id: 'metal',
    hair: MonsterHat(
      height: 30,
      dip: 7,
      fall: 52,
      body:
          '<path d="M-2-28C-38-34-56-4-48 52L-38 46C-42 16-30-2-6-16 24-6 40 14 37 46L48 52C56-4 36-36-2-28z" fill="#6B3F24" stroke="#6B3F24" stroke-width="4" stroke-linejoin="round"/>',
    ),
    cloth: '23202B',
    item: 24,
    tones: 'F1EEE8 C5BDB8 FBF8F4 23202B',
    back:
        '<path d="M-40-8C-60 14-52 40-62 70L-50 66-56 96-38 86-30 100H30L38 86 56 96 50 66 62 70C52 40 60 14 40-8z" fill="#55301A" stroke="#55301A" stroke-width="4" stroke-linejoin="round"/>',
    paint:
        '<path d="M-38-4L-24-28-18-19-10-26-2-2-10 14-18 20-24 16z" fill="#26222F" stroke="#26222F" stroke-width="3" stroke-linejoin="round"/><path d="M38-4L24-28 18-19 10-26 2-2 10 14 18 20 24 16z" fill="#26222F" stroke="#26222F" stroke-width="3" stroke-linejoin="round"/>',
    underLip:
        '<path d="M-22 1L-28 10-16 14-9 26 0 15 9 26 16 14 28 10 22 1Q0 25-22 1z" fill="#26222F" stroke="#26222F" stroke-width="3" stroke-linejoin="round"/>',
  ),
  MonsterLegend(
    id: 'gopnik',
    hair: MonsterHat(
      height: 28,
      dip: 10,
      body:
          '<path d="M-42 4C-50-20-24-32 0-31 26-32 50-18 42 4 20-8-20-8-42 4z" fill="#5C6470" stroke="#5C6470" stroke-width="4" stroke-linejoin="round"/><path d="M-38 4Q0-12 38 4 26 16 0 14-26 16-38 4z" fill="#444B56" stroke="#444B56" stroke-width="4" stroke-linejoin="round"/><circle cx="0" cy="-31" r="4" fill="#444B56"/>',
    ),
    cloth: '2F6FD0',
    clothes: 8,
    item: 19,
    lip:
        '<path d="M7 6L23 12" fill="none" stroke="#C98A4B" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round"/>',
    neck:
        '<path d="M-46 10L-40-10Q0 14 40-10L46 10Q0 40-46 10z" fill="#2559AC" stroke="#2559AC" stroke-width="5" stroke-linejoin="round"/><path d="M0 14V60" fill="none" stroke="#FBF7EE" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M-52 26L-60 70M-45 29L-51 72M52 26L60 70M45 29L51 72" fill="none" stroke="#FBF7EE" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterLegend(
    id: 'hipster',
    hair: MonsterHat(
      height: 50,
      dip: 9,
      body:
          '<path d="M-40 6C-46-16-26-27 0-27 26-27 46-16 40 6L34-5C16-14-16-14-34-5z" fill="#7A4327" stroke="#7A4327" stroke-width="4" stroke-linejoin="round"/><path d="M-13-28C-22-50 20-54 14-28z" fill="#7A4327" stroke="#7A4327" stroke-width="4" stroke-linejoin="round"/><path d="M-10-28H11" fill="none" stroke="#E0A13C" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: 'B8433C',
    clothes: 4,
    item: 1,
    underLip:
        '<path d="M-31-12Q-22-2 0-7T31-12C35 14 25 38 0 38S-35 14-31-12z" fill="#7A4327" stroke="#7A4327" stroke-width="4" stroke-linejoin="round"/><ellipse cx="0" cy="6" rx="21" ry="15" fill="{2}"/><path d="M-9 27l2 4M4 26l-1 6" fill="none" stroke="#5B311D" stroke-width="3" stroke-linecap="round"/>',
  ),
  MonsterLegend(
    id: 'raver',
    hair: MonsterHat(
      height: 46,
      dip: 9,
      body:
          '<circle cx="-30" cy="-24" r="17" fill="#35D6C0"/><circle cx="30" cy="-24" r="17" fill="#35D6C0"/><path d="M-41 8C-46-14-26-26 0-26 26-26 46-14 41 8 34-4 22-10 0-10-22-10-34-4-41 8z" fill="#35D6C0" stroke="#35D6C0" stroke-width="4" stroke-linejoin="round"/><path d="M0-24V-12" fill="none" stroke="#1FA594" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: 'D93FA8',
    item: 19,
    over:
        '<path d="M-38-13H38Q42 14 22 15 8 15 0 5-8 15-22 15-42 14-38-13z" fill="#5B2FC2" stroke="#5B2FC2" stroke-width="4" stroke-linejoin="round"/><path d="M-28-6L-18 7M-16-6L-10 2M12-6L22 7" fill="none" stroke="#F9A8E4" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>',
    hasNecklace: true,
    neck:
        '<path d="M-48 0Q0 40 48 0" fill="none" stroke="#5B2FC2" stroke-width="3"/><circle cx="-44" cy="3.2" r="5.6" fill="#F9D94C"/><circle cx="-33" cy="10.5" r="5.6" fill="#FF5FA2"/><circle cx="-22" cy="15.8" r="5.6" fill="#35D6C0"/><circle cx="-11" cy="18.9" r="5.6" fill="#F9D94C"/><circle cx="0" cy="20.0" r="5.6" fill="#FF5FA2"/><circle cx="11" cy="18.9" r="5.6" fill="#35D6C0"/><circle cx="22" cy="15.8" r="5.6" fill="#F9D94C"/><circle cx="33" cy="10.5" r="5.6" fill="#FF5FA2"/><circle cx="44" cy="3.2" r="5.6" fill="#35D6C0"/>',
  ),
  MonsterLegend(
    id: 'otaku',
    hair: MonsterHat(
      height: 52,
      dip: 9,
      fall: 30,
      body:
          '<path d="M-40-8L-38-48-14-26zM40-8L38-48 14-26z" fill="#26222F" stroke="#26222F" stroke-width="4" stroke-linejoin="round"/><path d="M-34-20L-33-38-21-27zM34-20L33-38 21-27z" fill="#FF9FC2" stroke="#FF9FC2" stroke-width="2" stroke-linejoin="round"/><path d="M-42 30C-50-10-32-28 0-28 32-28 50-10 42 30L34 4 24 8 14-6 4 8-6-6-16 8-26-2-34 6z" fill="#FF8AB8" stroke="#FF8AB8" stroke-width="4" stroke-linejoin="round"/><path d="M-26-14Q-12-22 4-20" fill="none" stroke="#FFC2DA" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>',
    ),
    cloth: '5B6FD8',
    item: 19,
    back:
        '<path d="M-40-4C-70-12-82 24-68 74L-58 60-50 70C-52 40-44 20-32 14zM40-4C70-12 82 24 68 74L58 60 50 70C52 40 44 20 32 14z" fill="#FF8AB8" stroke="#FF8AB8" stroke-width="4" stroke-linejoin="round"/><circle cx="-46" cy="4" r="7" fill="#F9D94C"/><circle cx="46" cy="4" r="7" fill="#F9D94C"/>',
    paint:
        '<ellipse cx="-31" cy="18" rx="8" ry="4.5" fill="#FF6F91"/><ellipse cx="31" cy="18" rx="8" ry="4.5" fill="#FF6F91"/>',
    neck:
        '<path d="M0 22l-13-7v15zM0 22l13-7v15z" fill="#F2545B" stroke="#F2545B" stroke-width="4" stroke-linejoin="round"/>',
  ),
];
