import 'monster_kind.dart';

// a null is a hand that holds nothing, or both hands on something
const monsterItems = [
  MonsterItem(
    half: 6,
    tilt: 14,
    lift: 15,
    body:
        '<rect x="-6" y="-36" width="12" height="56" rx="0" fill="#EDB83A"/><rect x="0" y="-36" width="6" height="56" rx="0" fill="#EFAE12"/><path d="M-6-36L0-53 6-36z" fill="#FFE3BC"/><path d="M-2.1-47L0-53 2.1-47z" fill="#1F1B2B"/><rect x="-6" y="20" width="12" height="5" rx="0" fill="#C9C6DC"/><rect x="-6" y="24" width="12" height="9" rx="4" fill="#D9707A"/>',
  ),
  MonsterItem(
    half: 3,
    tilt: 0,
    offset: 27,
    lift: 5,
    body:
        '<g class="j4"><g class="s"><path d="M-5-26q-4-5 0-10t0-9M6-26q-4-5 0-10t0-9" fill="none" stroke="#FFFFFF" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/></g></g><g transform="translate(0 -17)"><g>@F@<path d="M13 5C35-1 37 32 12 27" fill="none" stroke="#D5D0C4" stroke-width="7.5" stroke-linecap="round" stroke-linejoin="round"/><path d="M13 4.5C34 0 35 30 12 26" fill="none" stroke="#FBF7EE" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M-16 0H16V26Q16 36 6 36H-6Q-16 36-16 26z" fill="#FBF7EE"/><path d="M7 0H16V26Q16 36 6 36 9 24 7 0z" fill="#DDD8CC"/><g transform="translate(0 32)"><g transform="scale(1 0)">@G@<ellipse cx="0" cy="0" rx="15" ry="8" fill="#C9C3B5"/><ellipse cx="0" cy="0" rx="10.5" ry="5" fill="#DDD8CC"/></g></g></g><g>@R@<ellipse cx="0" cy="0" rx="16" ry="4.5" fill="#E9E5DA"/><ellipse cx="0" cy="0.6" rx="13" ry="3.2" fill="#6E452C"/><ellipse cx="-3" cy="1" rx="6" ry="1.2" fill="#8F6243"/></g></g>',
  ),
  MonsterItem(
    half: 13,
    tilt: 5,
    grip: MonsterGrip.cup,
    lift: 9,
    body:
        '<path d="M-3-26L-8-48" fill="none" stroke="#F2545B" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M-15-22H15L11 24Q0 29-11 24z" fill="#F3D3B0"/><path d="M-13.5-8H13.5L11 24Q0 29-11 24z" fill="#D9A273"/><circle cx="-5" cy="20" r="3" fill="#4A2F33"/><circle cx="4" cy="21" r="3" fill="#4A2F33"/><circle cx="-1" cy="14" r="3" fill="#4A2F33"/><circle cx="8" cy="14" r="3" fill="#4A2F33"/><circle cx="-8" cy="13" r="3" fill="#4A2F33"/><rect x="-18" y="-28" width="36" height="8" rx="4" fill="#FFFFFF"/>',
  ),
  MonsterItem(
    half: 6,
    tilt: 10,
    lift: 6,
    body:
        '<path d="M-12-12L0 22 12-12z" fill="#E9AE62" stroke="#E9AE62" stroke-width="4" stroke-linejoin="round"/><path d="M-7-6L5 8M7-6L-5 8" fill="none" stroke="#CC8B3C" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/><circle cx="-8" cy="-20" r="12" fill="#FF9FC2"/><circle cx="8" cy="-20" r="12" fill="#FFF0C9"/><circle cx="0" cy="-33" r="12" fill="#A8E3C9"/><circle cx="2" cy="-46" r="4.5" fill="#F2545B"/>',
  ),
  MonsterItem(
    half: 13,
    tilt: 4,
    grip: MonsterGrip.cup,
    lift: 6,
    body:
        '<rect x="-14" y="-30" width="28" height="52" rx="6" fill="#1F1B2B"/><rect x="-12" y="-28" width="24" height="48" rx="5" fill="{5}"/><rect x="-9" y="-25" width="12" height="12" rx="4" fill="#1F1B2B"/><circle cx="-5.5" cy="-21.5" r="2" fill="#8FA0C8"/><circle cx="-0.5" cy="-17" r="2" fill="#8FA0C8"/>',
  ),
  MonsterItem(
    half: 3,
    tilt: 10,
    lift: 5,
    body:
        '<path d="M0 24Q2 0 0-24" fill="none" stroke="#3C8F35" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M1 14Q13 8 17-1 5-1 1 14z" fill="#5FC24F" stroke="#5FC24F" stroke-width="2" stroke-linejoin="round"/><g transform="translate(0 -36)"><ellipse cx="0" cy="-10" rx="6.5" ry="9" fill="#FFFFFF"/></g><g transform="translate(0 -36) rotate(60)"><ellipse cx="0" cy="-10" rx="6.5" ry="9" fill="#FFFFFF"/></g><g transform="translate(0 -36) rotate(120)"><ellipse cx="0" cy="-10" rx="6.5" ry="9" fill="#FFFFFF"/></g><g transform="translate(0 -36) rotate(180)"><ellipse cx="0" cy="-10" rx="6.5" ry="9" fill="#FFFFFF"/></g><g transform="translate(0 -36) rotate(240)"><ellipse cx="0" cy="-10" rx="6.5" ry="9" fill="#FFFFFF"/></g><g transform="translate(0 -36) rotate(300)"><ellipse cx="0" cy="-10" rx="6.5" ry="9" fill="#FFFFFF"/></g><circle cx="0" cy="-36" r="6.5" fill="#EDB83A"/>',
  ),
  MonsterItem(
    half: 16,
    grip: MonsterGrip.palm,
    tilt: 4,
    isBitten: true,
    lift: 9,
    body:
        '<g>@BITE@<path d="M-20-4L-5-46Q0-54 5-46L20-4z" fill="#E9B54A"/><path d="M20-4L5-46Q3-50 1-51 6-30 9-4z" fill="#D79D34"/><circle cx="-1" cy="-37" r="4" fill="#B8434B"/></g><g opacity="0">@LEFT@<path d="M-20-4L-11-29Q-9-24-5-28-1-22 4-27 9-23 12-26L20-4z" fill="#E9B54A"/></g><circle cx="-7" cy="-18" r="4.5" fill="#B8434B"/><circle cx="6" cy="-20" r="4" fill="#B8434B"/><path d="M-19 0Q0-7 19 0" fill="#B8762E" stroke="#B8762E" stroke-width="9" stroke-linejoin="round"/><path d="M-18-1Q0-8 18-1" fill="none" stroke="#CF8D3E" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterItem(
    half: 4,
    tilt: 16,
    lift: 6,
    body:
        '<rect x="-4.5" y="-20" width="9" height="44" rx="4" fill="#8A5A3A"/><circle cx="0" cy="-36" r="15.5" fill="#D9F1FF" fill-opacity=".45" stroke="#4A467C" stroke-width="5"/><path d="M-7-40q3-5 8-4" fill="none" stroke="#FFFFFF" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  null,
  MonsterItem(
    half: 3,
    tilt: 2,
    isSign: true,
    hasWords: true,
    lift: 2,
    body:
        '<rect x="-27" y="-68" width="54" height="37" rx="3" fill="#B9AE99"/><rect x="-29" y="-70" width="54" height="37" rx="3" fill="#F6F1E4"/>',
  ),
  MonsterItem(
    half: 9,
    tilt: 16,
    lift: 13,
    body:
        '<g transform="translate(0 -12)"><rect x="-10.5" y="-46" width="21" height="92" rx="10.5" fill="#A9692C"/><rect x="-10.5" y="-46" width="17" height="90" rx="9" fill="#D3924A"/><path d="M-6 -28L4 -37" fill="none" stroke="#F2CF93" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M-6 -12L4 -21" fill="none" stroke="#F2CF93" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M-6 4L4 -5" fill="none" stroke="#F2CF93" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M-6 20L4 11" fill="none" stroke="#F2CF93" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M-6 34L4 25" fill="none" stroke="#F2CF93" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></g>',
  ),
  MonsterItem(
    half: 8,
    tilt: 6,
    lift: 16,
    body:
        '<path d="M-7 14L-12 27 0 22 12 27 7 14z" fill="#5C7F92" stroke="#5C7F92" stroke-width="3" stroke-linejoin="round"/><path d="M0-52C15-42 17-14 8 16H-8C-17-14-15-42 0-52z" fill="#7FA3B5"/><path d="M0-52C15-42 17-14 8 16H1C8-10 8-34 0-52z" fill="#5C7F92"/><circle cx="-3" cy="-34" r="6" fill="#FBF7EE"/><circle cx="-3" cy="-34" r="2" fill="#1F1B2B"/><path d="M-9-22Q-3-18 3-22M-6-10q4 3 8 0M-5 0q4 3 8 0" fill="none" stroke="#466678" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterItem(
    half: 6,
    tilt: 3,
    lift: 6,
    body:
        '<path d="M-15-36C-29-38-26-18-10-18M15-36C29-38 26-18 10-18" fill="none" stroke="#C28F22" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M-17-46H17C17-22 9-12 0-12S-17-22-17-46z" fill="#EDB83A"/><path d="M6-46H17C17-22 9-12 0-12 6-20 8-32 6-46z" fill="#C28F22"/><rect x="-3" y="-13" width="6" height="26" rx="1" fill="#C28F22"/><rect x="-13" y="12" width="26" height="9" rx="2" fill="#5B3A22"/><text x="-3" y="-26" font-size="16" fill="#6B4A0C">4</text>',
  ),
  MonsterItem(
    half: 4,
    tilt: 8,
    lift: 10,
    body:
        '<rect x="-3.5" y="-30" width="7" height="62" rx="3" fill="#C99A62"/><rect x="0.5" y="-30" width="3" height="62" rx="1" fill="#A3773F"/><path d="M-19-30C-19-48-10-54 0-54S19-48 19-30Q0-22-19-30z" fill="#B8434B"/><path d="M8-52C16-49 19-42 19-30 16-28 12-27 8-26 12-36 12-44 8-52z" fill="#8E2C35"/><ellipse cx="0" cy="-31" rx="19" ry="4.5" fill="#8E2C35"/>',
  ),
  null,
  MonsterItem(
    half: 3,
    tilt: 2,
    isSign: true,
    lift: 2,
    body:
        '<rect x="-31" y="-74" width="58" height="42" rx="3" fill="#F6F1E4"/><path d="M-26-68V-38H22" fill="none" stroke="#8B8798" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/><path d="M-24-64L-14-57-7-62 2-49 8-52 17-41" fill="none" stroke="#D23B3B" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round"/><path d="M10-41H17V-48" fill="none" stroke="#D23B3B" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterItem(
    half: 5,
    tilt: 8,
    lift: 30,
    body:
        '<g class="s"><circle cx="-3" cy="-28" r="3.5" fill="#9BE27A"/><circle cx="5" cy="-36" r="2.5" fill="#9BE27A"/></g><path d="M-5.5-18V14L-18 37Q-19 42-14 42H14Q19 42 18 37L5.5 14V-18z" fill="#DCE9EE" stroke="#DCE9EE" stroke-width="3" stroke-linejoin="round"/><path d="M-11 25H11L18 37Q19 42 14 42H-14Q-19 42-18 37z" fill="#79CF4F"/><circle cx="-6" cy="34" r="2.6" fill="#C4F2A6"/><circle cx="5" cy="30" r="2" fill="#C4F2A6"/><circle cx="8" cy="37" r="2.4" fill="#C4F2A6"/><rect x="-9" y="-22" width="18" height="6" rx="3" fill="#B9CDD6"/>',
  ),
  MonsterItem(
    half: 5,
    tilt: 14,
    lift: 10,
    body:
        '<rect x="-5.5" y="-30" width="11" height="62" rx="4" fill="#9AA3B4"/><rect x="1" y="-30" width="4" height="60" rx="2" fill="#747D90"/><path d="M-15-52L-6-46V-38H6V-46L15-52C20-40 14-28 0-26-14-28-20-40-15-52z" fill="#9AA3B4" stroke="#9AA3B4" stroke-width="4" stroke-linejoin="round"/><circle cx="0" cy="25" r="2.6" fill="#5B6375"/>',
  ),
  MonsterItem(
    half: 9,
    tilt: 6,
    isBitten: true,
    lift: 9,
    body:
        '<g>@BITE@<rect x="-10" y="-48" width="20" height="66" rx="9" fill="#B8453F"/><rect x="3" y="-44" width="7" height="60" rx="3.5" fill="#8E2F2F"/><ellipse cx="0" cy="-45" rx="10" ry="6.5" fill="#EE9C94"/><circle cx="-4" cy="-46" r="1.8" fill="#FBE3DC"/><circle cx="3" cy="-47" r="1.5" fill="#FBE3DC"/><circle cx="1" cy="-42.5" r="1.6" fill="#FBE3DC"/></g><g opacity="0">@LEFT@<path d="M-10-24Q-8-31-3-27 0-35 5-28 9-31 10-24V10H-10z" fill="#EE9C94"/><rect x="-10" y="-23" width="20" height="41" rx="5" fill="#B8453F"/><rect x="3" y="-22" width="7" height="38" rx="3.5" fill="#8E2F2F"/></g><path d="M-9-14H9M-9 14H9" fill="none" stroke="#F3D9B0" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/><path d="M0 18V25M-4 29L0 25 4 29" fill="none" stroke="#F3D9B0" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  null,
  MonsterItem(
    half: 18,
    grip: MonsterGrip.palm,
    tilt: 4,
    isBitten: true,
    lift: 9,
    body:
        '<g>@BITE@<path d="M-23-26L10-48Q22-42 25-26z" fill="#FFE58F"/><rect x="-23" y="-27" width="48" height="26" rx="2" fill="#F4BE3B"/><circle cx="-11" cy="-17" r="4.5" fill="#D8961C"/><circle cx="5" cy="-9" r="3.5" fill="#D8961C"/><circle cx="15" cy="-19" r="4" fill="#D8961C"/><ellipse cx="7" cy="-35" rx="5" ry="2.6" fill="#F0C75A"/></g><g opacity="0">@LEFT@<path d="M-23-14Q-19-22-13-18-10-27-2-22 2-30 9-25L14-39Q23-36 25-26V-1H-23z" fill="#F4BE3B"/><path d="M9-26L14-39Q23-36 25-26z" fill="#FFE58F"/><circle cx="5" cy="-9" r="3.5" fill="#D8961C"/><circle cx="15" cy="-17" r="4" fill="#D8961C"/><circle cx="-13" cy="-9" r="3" fill="#D8961C"/></g><rect x="-23" y="-5" width="48" height="6" rx="2" fill="#E0A528"/>',
  ),
  MonsterItem(
    half: 10,
    tilt: 8,
    isBitten: true,
    lift: 9,
    body:
        '<g>@BITE@<circle cx="-6" cy="-41" r="5" fill="#5FA84A"/><circle cx="1" cy="-44" r="5" fill="#D6483E"/><circle cx="7" cy="-40" r="5" fill="#8A5232"/><path d="M-12-36Q0-44 12-36L10 0H-10z" fill="#EBC189" stroke="#EBC189" stroke-width="3" stroke-linejoin="round"/><path d="M-7-30q3 3 1 8M5-26q3 3 0 7" fill="none" stroke="#C48A4B" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></g><g opacity="0">@LEFT@<circle cx="-5" cy="-26" r="4.5" fill="#8A5232"/><circle cx="4" cy="-28" r="4.5" fill="#5FA84A"/><path d="M-12-20Q-8-28-3-23 3-29 12-22L10 0H-10z" fill="#EBC189" stroke="#EBC189" stroke-width="3" stroke-linejoin="round"/></g><path d="M-14-14L-8-9-3-15 3-9 8-15 14-11 9 22Q0 27-9 22z" fill="#C9D2DE"/><path d="M5-12L8-15 14-11 9 22 3 24z" fill="#98A3B5"/>',
  ),
  MonsterItem(
    half: 13,
    tilt: 4,
    grip: MonsterGrip.cup,
    lift: 10,
    body:
        '<g class="s"><path d="M-6-44q-4-5 0-10M5-46q-4-5 0-10" fill="none" stroke="#FFFFFF" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/></g><path d="M9-24L19-56" fill="none" stroke="#C9D2DE" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M-14-24C-16-33-5-36-1-32 4-37 16-33 14-24z" fill="#F6D27A" stroke="#F6D27A" stroke-width="3" stroke-linejoin="round"/><path d="M-10-26q3-6 7 0t7 0 7 0M-6-31q3-4 6 0" fill="none" stroke="#D9A63E" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/><path d="M-16-24H16L11 24Q0 28-11 24z" fill="#F6F1E4"/><path d="M-14.7-12H14.7L12.5 10H-12.5z" fill="#D6483E"/><path d="M8-24H16L11 24 5 26z" fill="rgba(60,20,30,.16)"/><path d="M-6-5q3-4 6 0t6 0M-6 2q3-4 6 0t6 0" fill="none" stroke="#F6D27A" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterItem(
    half: 3,
    tilt: 8,
    isBitten: true,
    lift: 9,
    body:
        '<rect x="-2.5" y="-22" width="5" height="52" rx="2.5" fill="#A9B3C2"/><path d="M-7-40V-29Q-7-22 0-22T7-29V-40M0-40V-24" fill="none" stroke="#A9B3C2" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><g>@BITE@<path d="M-19-36C-19-54 19-56 19-36 12-28-12-28-19-36z" fill="#F4E3C4" stroke="#F4E3C4" stroke-width="3" stroke-linejoin="round"/><path d="M-17-36q4 5 8 1 4 5 9 1 4 4 8 0 5 3 8-2" fill="none" stroke="#CBAA78" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/><path d="M-7-47q6-3 12 0" fill="none" stroke="#FFFFFF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></g><g opacity="0">@LEFT@<path d="M-7-41V-38M0-41V-38M7-41V-38" fill="none" stroke="#D5DCE6" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></g>',
  ),
  MonsterItem(
    half: 3,
    tilt: 10,
    lift: 14,
    body:
        '<rect x="-3" y="-24" width="6" height="62" rx="2" fill="#8D98AA"/><rect x="-6" y="-30" width="12" height="12" rx="3" fill="#3B4356"/><circle cx="0" cy="-40" r="11" fill="#5B6375"/><path d="M-7-43l10 10M-2-48l10 10M7-46L-6-34" fill="none" stroke="#9AA5B5" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  // the new year
  MonsterItem(
    half: 3,
    tilt: 12,
    lift: 8,
    body:
        '<path d="M0 28V-24" fill="none" stroke="#8D98AA" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M0-20V-42" fill="none" stroke="#4A4658" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><g class="s"><path d="M0-42l0 -17" fill="none" stroke="#FFD23F" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M0-42l12 -12" fill="none" stroke="#FFF0AE" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M0-42l17 0" fill="none" stroke="#FFD23F" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M0-42l12 12" fill="none" stroke="#FFF0AE" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M0-42l-12 12" fill="none" stroke="#FFD23F" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M0-42l-17 0" fill="none" stroke="#FFF0AE" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M0-42l-12 -12" fill="none" stroke="#FFD23F" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><circle cx="0" cy="-42" r="5" fill="#FFFFFF"/></g>',
  ),
  MonsterItem(
    half: 18,
    tilt: 4,
    grip: MonsterGrip.palm,
    lift: 2,
    body:
        '<rect x="-22" y="-42" width="46" height="38" rx="3" fill="{5}"/><rect x="-24" y="-46" width="50" height="12" rx="3" fill="{5}"/><rect x="-4" y="-46" width="10" height="42" rx="0" fill="{6}"/><path d="M1-47C-6-62-20-58-16-50M1-47C8-62 22-58 18-50" fill="none" stroke="{6}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterItem(
    half: 14,
    tilt: 4,
    grip: MonsterGrip.palm,
    lift: 9,
    body:
        '<circle cx="1" cy="-18" r="20" fill="#F59A2C"/><ellipse cx="-6" cy="-26" rx="5" ry="3" fill="#FFC777" transform="rotate(-30 -6 -26)"/><path d="M2-37C8-48 20-48 24-41 18-35 8-34 2-37z" fill="#4E9E3E" stroke="#4E9E3E" stroke-width="3" stroke-linejoin="round"/><path d="M1-34V-40" fill="none" stroke="#5B7A2A" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterItem(
    half: 4,
    tilt: 10,
    lift: 12,
    body:
        '<rect x="-4" y="-26" width="8" height="62" rx="4" fill="#C98A4B"/><rect x="-22" y="-52" width="11" height="30" rx="3" fill="#FBF7EE"/><path d="M-21-46h9M-21-40h9M-21-34h9M-21-28h9" fill="none" stroke="#CFD8E3" stroke-width="2"/><rect x="-13" y="-56" width="17" height="38" rx="7" fill="#A96A33"/>',
  ),
];
