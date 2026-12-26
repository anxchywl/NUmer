import 'monster_kind.dart';

const monsterHats = [
  MonsterHat(
    height: 47,
    dip: 17,
    brim: 40,
    edge: 5,
    corner: (42, -3),
    badge: '<circle cx="0" cy="-36" r="10" fill="{6}"/>',
    body:
        '<path d="M-38 4C-40-46 40-46 38 4z" fill="{5}"/><path d="M-18-24Q-22-10-20 2M0-32V4M18-24Q22-10 20 2" fill="none" stroke="{8}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M-42-3Q0 12 42-3V9Q0 25-42 9z" fill="{6}"/>',
  ),
  MonsterHat(
    height: 37,
    dip: 18,
    brim: 37,
    edge: 4,
    corner: (58, 7),
    badge: '<circle cx="0" cy="-32" r="4" fill="{6}"/>',
    body:
        '<path d="M-38 5C-40-44 40-44 38 5Q0 17-38 5z" fill="{5}"/><path d="M0-32Q3-14 0 9" fill="none" stroke="{8}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M-2 8Q24 9 38 2 55 0 56 8 40 22 0 14z" fill="{8}" stroke="{8}" stroke-width="4" stroke-linejoin="round"/>',
  ),
  MonsterHat(
    height: 44,
    dip: 21,
    brim: 44,
    edge: 8,
    corner: (60, -9),
    body:
        '<path d="M-27 4C-30-20-24-38-12-37-6-36-4-31 0-31S6-36 12-37C24-38 30-20 27 4z" fill="{5}"/><path d="M-28-3Q0 8 28-3" fill="none" stroke="{8}" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/><path d="M-58-9C-44 4-20 6 0 6S44 4 58-9C52 14 24 19 0 19S-52 14-58-9z" fill="{5}" stroke="{5}" stroke-width="4" stroke-linejoin="round"/><path d="M-40 11Q0 25 40 11" fill="none" stroke="{8}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterHat(
    height: 42,
    dip: 13,
    brim: 35,
    edge: 2,
    corner: (41, -29),
    badge:
        '<circle cx="0" cy="-9" r="5" fill="#F2545B"/><circle cx="-21" cy="-5" r="3.5" fill="#45B1F5"/><circle cx="21" cy="-5" r="3.5" fill="#45B1F5"/>',
    body:
        '<path d="M-34 4L-40-28-19-14 0-38 19-14 40-28 34 4Q0 16-34 4z" fill="#EDB83A" stroke="#EDB83A" stroke-width="5" stroke-linejoin="round"/><path d="M-32 0Q0 12 32 0" fill="none" stroke="#E9A50A" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterHat(
    height: 40,
    dip: 13,
    brim: 38,
    edge: 3,
    corner: (51, -16),
    body:
        '<path d="M-38-12H38V7Q0 19-38 7z" fill="#33305A"/><path d="M0-37L49-16 0 3-49-16z" fill="#4A467C" stroke="#4A467C" stroke-width="4" stroke-linejoin="round"/><g class="t"><path d="M0-18L40-11V6" fill="none" stroke="#EDB83A" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/><rect x="36" y="4" width="8" height="14" rx="3" fill="#EDB83A"/></g>',
  ),
  MonsterHat(
    height: 64,
    isSmall: true,
    dip: 20,
    brim: 43,
    edge: 10,
    corner: (57, 2),
    body:
        '<path d="M-29 2C-20-26-12-48 14-60 10-44 20-22 29 2z" fill="{5}" stroke="{5}" stroke-width="4" stroke-linejoin="round"/><path d="M-27-5Q0 6 28-5" fill="none" stroke="{6}" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/><path d="M-54 2Q0 18 54 2 40 15 0 17-40 15-54 2z" fill="{8}" stroke="{8}" stroke-width="6" stroke-linejoin="round"/>',
  ),
  MonsterHat(
    height: 32,
    dip: 24,
    brim: 39,
    edge: 12,
    corner: (50, 13),
    body:
        '<path d="M-30 6L-26-24Q0-32 26-24L30 6z" fill="{5}"/><path d="M-22-17L-23-9" fill="none" stroke="{6}" stroke-width="3" stroke-linecap="round"/><path d="M-32 2Q0 14 32 2L48 13Q0 32-48 13z" fill="{8}" stroke="{8}" stroke-width="5" stroke-linejoin="round"/>',
  ),
  MonsterHat(
    height: 42,
    isPerched: true,
    dip: 0,
    brim: 18,
    body:
        '<g class="t"><path d="M-24-7C-31-13-29-22-25-24-20-17-13-18-9-18 0-22-1-38 13-38 26-38 31-25 26-15 30-3 23 8 3 8-10 8-20 3-24-7z" fill="#EDB83A" stroke="#EDB83A" stroke-width="3" stroke-linejoin="round"/><path d="M27-28l13 4-13 5z" fill="#FF8A2B" stroke="#FF8A2B" stroke-width="4" stroke-linejoin="round"/><circle cx="18" cy="-28" r="3.2" fill="#1F1B2B"/><path d="M-10-8Q0 0 10-7" fill="none" stroke="#E39A00" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></g>',
  ),
  MonsterHat(
    height: 38,
    isPerched: true,
    dip: 0,
    body:
        '<g class="t"><path d="M0 6Q-3-6 1-18" fill="none" stroke="#3C8F35" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M1-17C-2-32-18-36-30-31-28-17-14-11 1-17z" fill="#5FC24F" stroke="#5FC24F" stroke-width="3" stroke-linejoin="round"/><path d="M1-17C5-31 19-34 30-28 27-15 15-10 1-17z" fill="#7AD468" stroke="#7AD468" stroke-width="3" stroke-linejoin="round"/></g>',
  ),
  MonsterHat(
    height: 62,
    dip: 21,
    brim: 40,
    edge: 10,
    corner: (46, 9),
    body:
        '<path d="M-24 2L-6-58H6L24 2Q0 11-24 2z" fill="#E2682F" stroke="#E2682F" stroke-width="4" stroke-linejoin="round"/><path d="M-20-14L-14-33Q0-28 14-33L20-14Q0-7-20-14z" fill="#F6F1E4"/><path d="M10-58H8L20 5 26 2z" fill="#B84A1B"/><path d="M-40 2Q0 16 40 2L44 11Q0 26-44 11z" fill="#C9531F" stroke="#C9531F" stroke-width="4" stroke-linejoin="round"/>',
  ),
  MonsterHat(
    height: 24,
    isPerched: true,
    dip: 0,
    brim: 22,
    body:
        '<g class="t"><path d="M-32 2C-40-10-24-14-20-20-8-26 4-18 14-22 30-24 38-10 32 0 26 12 12 4 2 9-10 14-26 10-32 2z" fill="#FBF7EE" stroke="#FBF7EE" stroke-width="4" stroke-linejoin="round"/><path d="M-26 6Q-10 14 2 9 14 5 28 5" fill="none" stroke="#D8CFBD" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><ellipse cx="2" cy="-9" rx="13" ry="9.5" fill="#EFAE2B"/><ellipse cx="-2" cy="-12" rx="4" ry="2.5" fill="#FBE3A0" transform="rotate(-20 -2 -12)"/></g>',
  ),
  MonsterHat(
    height: 58,
    dip: 12,
    brim: 33,
    edge: 4,
    body:
        '<path d="M-33 5C-30-16-14-30-5-54L3-48 7-56C12-30 30-16 33 5Q0 15-33 5z" fill="#AEB6C4" stroke="#AEB6C4" stroke-width="4" stroke-linejoin="round"/><path d="M7-56C12-30 30-16 33 5L14 9 5-20z" fill="#8A93A6"/><path d="M-22-2L-8-24-12-6 2-30M12-14L4 4" fill="none" stroke="#DDE2EA" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterHat(
    height: 34,
    dip: 11,
    brim: 34,
    edge: 4,
    corner: (55, -10),
    body:
        '<path d="M32-7L51-10" fill="none" stroke="#3A3550" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><path d="M-34 5V-24Q0-36 34-24V5Q0 16-34 5z" fill="#7E879B"/><path d="M14-31Q28-29 34-24V5Q26 10 14 11z" fill="#646C80"/><ellipse cx="0" cy="-25" rx="34" ry="6.5" fill="#A3ABBC"/><path d="M-24-12V0" fill="none" stroke="#B9C0CE" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterHat(
    height: 40,
    dip: 8,
    brim: 43,
    edge: 2,
    body:
        '<path d="M-35 3C-37-42 37-42 35 3z" fill="#F2C230" stroke="#F2C230" stroke-width="4" stroke-linejoin="round"/><path d="M12-32C28-26 34-14 35 3H20C22-12 20-24 12-32z" fill="#CF9A14"/><path d="M-6-36H6L9 2H-9z" fill="#FFDD6B" stroke="#FFDD6B" stroke-width="3" stroke-linejoin="round"/><path d="M-44 2Q0-6 44 2L46 9Q0 2-46 9z" fill="#E0AC1C" stroke="#E0AC1C" stroke-width="4" stroke-linejoin="round"/>',
  ),
  MonsterHat(
    height: 52,
    dip: 16,
    brim: 44,
    edge: 6,
    corner: (54, -20),
    body:
        '<g class="t"><path d="M-38 14C-58 12-60-2-50-6-62-16-52-30-40-26-44-42-24-48-16-38-10-54 10-54 14-40 26-50 42-40 38-26 52-30 60-14 48-6 60-2 56 14 38 14Q0 8-38 14z" fill="#E9ECF2" stroke="#E9ECF2" stroke-width="4" stroke-linejoin="round"/><path d="M-38 7Q0 2 38 7" fill="none" stroke="#C9D2DE" stroke-width="4" stroke-linecap="round"/><path d="M-38-14q6 2 8 8M-14-28q2 8 0 14M16-30q-4 8-2 14M38-14q-8 2-10 8" fill="none" stroke="#AEB6C6" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></g>',
  ),
  MonsterHat(
    height: 38,
    dip: 12,
    brim: 36,
    edge: 4,
    corner: (40, -12),
    body:
        '<path d="M2-24L6-34" fill="none" stroke="{8}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M-34 2C-52-12-22-28 6-24 36-24 50-8 34 4Q0 12-34 2z" fill="{5}" stroke="{5}" stroke-width="5" stroke-linejoin="round"/><path d="M-32 5Q0 14 33 6" fill="none" stroke="{8}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M-24-10Q-6-18 14-16" fill="none" stroke="{8}" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterHat(
    height: 20,
    dip: 11,
    badge:
        '<circle cx="0" cy="-5" r="13" fill="#C9D2DE"/><circle cx="0" cy="-5" r="8.5" fill="#EEF3F8"/><circle cx="0" cy="-5" r="3" fill="#4A4658"/>',
    body:
        '<path d="M-36 2Q0 12 36 2" fill="none" stroke="#4A4658" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterHat(
    height: 44,
    dip: 10,
    brim: 39,
    edge: 2,
    corner: (59, 8),
    badgeX: 50,
    badge: '<circle cx="0" cy="8" r="9" fill="#FBF7EE"/>',
    body:
        '<path d="M-34 0C-32-30-8-46 16-42 38-38 50-20 50 4 42-8 34-16 26-18 32-10 34-4 34 0z" fill="#D2373F" stroke="#D2373F" stroke-width="4" stroke-linejoin="round"/><path d="M20-34Q36-26 44-8" fill="none" stroke="#A3262E" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><rect x="-41" y="-7" width="82" height="16" rx="8" fill="#FBF7EE"/>',
  ),
  MonsterHat(
    height: 48,
    dip: 13,
    brim: 39,
    edge: 2,
    corner: (49, -25),
    body:
        '<path d="M-39 3C-60-10-48-40-24-37-16-50 14-52 22-38 48-42 60-10 39 3z" fill="#BFE0F2" stroke="#BFE0F2" stroke-width="4" stroke-linejoin="round"/><circle cx="-24" cy="-20" r="4.5" fill="#7DB9DC"/><circle cx="2" cy="-32" r="4.5" fill="#7DB9DC"/><circle cx="27" cy="-19" r="4.5" fill="#7DB9DC"/><circle cx="2" cy="-10" r="4.5" fill="#7DB9DC"/><path d="M-41 3Q0 14 41 3" fill="none" stroke="#FBF7EE" stroke-width="9" stroke-linecap="round" stroke-dasharray="1 9"/><path d="M-39 1Q0 12 39 1" fill="none" stroke="#7DB9DC" stroke-width="5" stroke-linecap="round"/>',
  ),
];
