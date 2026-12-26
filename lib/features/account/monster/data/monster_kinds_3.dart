import 'monster_kind.dart';

const monsterKinds3 = [
  MonsterKind(
    isBusy: true,
    hasCrest: true,
    top: 48,
    profile: '28 52 47 80 48 114 50 162 51 230',
    faceY: 87,
    neckY: 137,
    shoulderY: 148,
    peak: 14,
    hasFixedPeak: true,
    isPlain: true,
    back:
        '$_beeWings<path d="M86 52Q84 32 72 26" fill="none" stroke="{3}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><circle cx="71" cy="25" r="6.5" fill="{3}"/><path d="M114 52Q116 32 128 26" fill="none" stroke="{3}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><circle cx="129" cy="25" r="6.5" fill="{3}"/>',
    backUnderHat: _beeWings,
    front:
        '<path d="M40 132Q100 146 160 132" fill="none" stroke="{3}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/><path d="M40 160Q100 174 160 160" fill="none" stroke="{3}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/><path d="M40 188Q100 202 160 188" fill="none" stroke="{3}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterKind(
    isBusy: true,
    hasCrest: true,
    top: 48,
    profile: '28 52 47 80 48 114 50 162 51 230',
    faceY: 87,
    neckY: 137,
    shoulderY: 148,
    peak: 16,
    hasFixedPeak: true,
    hasMarks: true,
    back:
        '$_butterflyWings<path d="M88 52Q86 30 66 24M83 36l-12 2M85 42l-11 4" fill="none" stroke="{1}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M112 52Q114 30 134 24M117 36l12 2M115 42l11 4" fill="none" stroke="{1}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
    backUnderHat: _butterflyWings,
    front:
        '<path d="M60 142l9 12 9-9 11 11 11-11 11 11 11-11 9 9 9-12z" fill="{2}" stroke="{2}" stroke-width="5" stroke-linejoin="round"/>',
  ),
  MonsterKind(
    isBusy: true,
    top: 50,
    profile: '30 54 50 84 44 114 46 162 48 230',
    faceY: 88,
    neckY: 137,
    shoulderY: 148,
    peak: 16,
    hasFixedPeak: true,
    hasNose: true,
    hasMarks: true,
    back:
        '$_tails<g transform="translate(67 62) rotate(-18)"><path d="M-13 10L0-32 13 10z" fill="{0}" stroke="{0}" stroke-width="8" stroke-linejoin="round"/><path d="M-5 6L0-14.4 5 6z" fill="{2}" stroke="{2}" stroke-width="4" stroke-linejoin="round"/></g><g transform="translate(133 62) rotate(18)"><path d="M-13 10L0-32 13 10z" fill="{0}" stroke="{0}" stroke-width="8" stroke-linejoin="round"/><path d="M-5 6L0-14.4 5 6z" fill="{2}" stroke="{2}" stroke-width="4" stroke-linejoin="round"/></g>',
    backUnderHat: _tails,
    front:
        '<path d="M44 104C64 98 88 104 100 112 112 104 136 98 156 104 152 130 124 141 100 141S48 130 44 104z" fill="{2}"/><path d="M100 62l4 7-4 7-4-7z" fill="{5}" stroke="{5}" stroke-width="4" stroke-linejoin="round"/>',
  ),
  MonsterKind(
    top: 46,
    profile: '34 50 58 78 54 112 36 130 40 150 46 170 48 230',
    faceY: 86,
    neckY: 133,
    shoulderY: 153,
    peak: 14,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    front:
        '<path d="M100 46V126M76 48C58 70 60 104 78 126M124 48C142 70 140 104 122 126" fill="none" stroke="{1}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>',
    crown:
        '<path d="M0 2C0-10 4-14 12-20" fill="none" stroke="#3C8F35" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/><path d="M6 0C16-14 32-14 38-4 28 6 16 8 6 0z" fill="#5FC24F" stroke="#5FC24F" stroke-width="4" stroke-linejoin="round"/>',
  ),
  MonsterKind(
    top: 58,
    profile: '28 62 46 90 47 122 50 165 50 230',
    faceY: 95,
    neckY: 141,
    shoulderY: 151,
    peak: 6,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    isPlain: true,
    back:
        '<g transform="translate(100 64) rotate(-52)"><path d="M-10 0Q-11-15.6 0-26 11-15.6 10 0z" fill="#5FC24F" stroke="#5FC24F" stroke-width="5" stroke-linejoin="round"/></g><g transform="translate(100 64) rotate(48)"><path d="M-10 0Q-11-15.6 0-26 11-15.6 10 0z" fill="#5FC24F" stroke="#5FC24F" stroke-width="5" stroke-linejoin="round"/></g><g transform="translate(100 64) rotate(-27)"><path d="M-10 0Q-11-24 0-40 11-24 10 0z" fill="#3C8F35" stroke="#3C8F35" stroke-width="5" stroke-linejoin="round"/></g><g transform="translate(100 64) rotate(24)"><path d="M-10 0Q-11-24 0-40 11-24 10 0z" fill="#5FC24F" stroke="#5FC24F" stroke-width="5" stroke-linejoin="round"/></g><g transform="translate(100 64)"><path d="M-10 0Q-11-30 0-50 11-30 10 0z" fill="#5FC24F" stroke="#5FC24F" stroke-width="5" stroke-linejoin="round"/></g>',
    front:
        '<path d="M-60 40l140 190M20 40l-140 190" fill="none" stroke="{1}" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/><path d="M-20 40l140 190M60 40l-140 190" fill="none" stroke="{1}" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/><path d="M20 40l140 190M100 40l-140 190" fill="none" stroke="{1}" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/><path d="M60 40l140 190M140 40l-140 190" fill="none" stroke="{1}" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/><path d="M100 40l140 190M180 40l-140 190" fill="none" stroke="{1}" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/><path d="M140 40l140 190M220 40l-140 190" fill="none" stroke="{1}" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/><path d="M180 40l140 190M260 40l-140 190" fill="none" stroke="{1}" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/><ellipse cx="100" cy="104" rx="39" ry="27" fill="{0}"/>',
  ),
  MonsterKind(
    isBusy: true,
    top: 52,
    profile: '34 56 44 84 44 116 40 140 44 165 46 230',
    faceY: 88,
    neckY: 137,
    shoulderY: 148,
    peak: 26,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    hasMarks: true,
    back:
        '<circle cx="62" cy="77" r="24" fill="{1}"/><circle cx="142" cy="77" r="24" fill="{1}"/><circle cx="82" cy="57" r="23" fill="{1}"/><circle cx="120" cy="53" r="25" fill="{1}"/><circle cx="52" cy="105" r="20" fill="{1}"/><circle cx="152" cy="105" r="20" fill="{1}"/><circle cx="66" cy="125" r="16" fill="{1}"/><circle cx="138" cy="125" r="16" fill="{1}"/><circle cx="60" cy="74" r="24" fill="{0}"/><circle cx="140" cy="74" r="24" fill="{0}"/><circle cx="80" cy="54" r="23" fill="{0}"/><circle cx="118" cy="50" r="25" fill="{0}"/><circle cx="50" cy="102" r="20" fill="{0}"/><circle cx="150" cy="102" r="20" fill="{0}"/><circle cx="64" cy="122" r="16" fill="{0}"/><circle cx="136" cy="122" r="16" fill="{0}"/>',
  ),
  MonsterKind(
    isBusy: true,
    top: 50,
    profile: '30 54 48 82 44 112 38 130 44 160 47 230',
    faceY: 86,
    neckY: 137,
    shoulderY: 148,
    peak: 14,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    hasMarks: true,
    back:
        '<g class="t" style="transform-origin:100px 90px"><g transform="translate(100 92)"><path d="M-9-50L0-78 9-50z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 92) rotate(30)"><path d="M-9-50L0-70 9-50z" fill="{6}" stroke="{6}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 92) rotate(60)"><path d="M-9-50L0-78 9-50z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 92) rotate(90)"><path d="M-9-50L0-70 9-50z" fill="{6}" stroke="{6}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 92) rotate(120)"><path d="M-9-50L0-78 9-50z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 92) rotate(150)"><path d="M-9-50L0-70 9-50z" fill="{6}" stroke="{6}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 92) rotate(180)"><path d="M-9-50L0-78 9-50z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 92) rotate(210)"><path d="M-9-50L0-70 9-50z" fill="{6}" stroke="{6}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 92) rotate(240)"><path d="M-9-50L0-78 9-50z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 92) rotate(270)"><path d="M-9-50L0-70 9-50z" fill="{6}" stroke="{6}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 92) rotate(300)"><path d="M-9-50L0-78 9-50z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 92) rotate(330)"><path d="M-9-50L0-70 9-50z" fill="{6}" stroke="{6}" stroke-width="6" stroke-linejoin="round"/></g></g>',
  ),
  MonsterKind(
    isBusy: true,
    hasCrest: true,
    top: 46,
    profile: '34 50 59 80 54 112 40 132 42 155 48 230',
    faceY: 84,
    neckY: 136,
    shoulderY: 148,
    peak: 22,
    hasFixedPeak: true,
    back:
        '$_fins<g transform="translate(100 88) rotate(-56)"><path d="M-6-50L0-66 6-50z" fill="{1}" stroke="{1}" stroke-width="5" stroke-linejoin="round"/></g><g transform="translate(100 88) rotate(-36)"><path d="M-6-50L0-66 6-50z" fill="{1}" stroke="{1}" stroke-width="5" stroke-linejoin="round"/></g><g transform="translate(100 88) rotate(-16)"><path d="M-6-50L0-66 6-50z" fill="{1}" stroke="{1}" stroke-width="5" stroke-linejoin="round"/></g><g transform="translate(100 88) rotate(16)"><path d="M-6-50L0-66 6-50z" fill="{1}" stroke="{1}" stroke-width="5" stroke-linejoin="round"/></g><g transform="translate(100 88) rotate(36)"><path d="M-6-50L0-66 6-50z" fill="{1}" stroke="{1}" stroke-width="5" stroke-linejoin="round"/></g><g transform="translate(100 88) rotate(56)"><path d="M-6-50L0-66 6-50z" fill="{1}" stroke="{1}" stroke-width="5" stroke-linejoin="round"/></g>',
    backUnderHat: _fins,
    front: '<ellipse cx="100" cy="128" rx="48" ry="30" fill="{2}"/>',
  ),
  MonsterKind(
    isBusy: true,
    top: 36,
    profile: '34 42 55 72 48 104 42 128 47 160 50 230',
    faceY: 84,
    neckY: 136,
    shoulderY: 148,
    peak: 7,
    hasFixedPeak: true,
    hasMarks: true,
    back:
        '<g class="t u" style="transform-origin:60px 150px"><path d="M60 162C28 170 45 126 31 108" fill="none" stroke="{0}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/></g><g class="t" style="transform-origin:60px 150px"><path d="M60 173C36 183 27 145 23 130" fill="none" stroke="{1}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/></g><g class="t u" style="transform-origin:140px 150px"><path d="M140 162C172 170 155 126 169 108" fill="none" stroke="{0}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/></g><g class="t" style="transform-origin:140px 150px"><path d="M140 173C164 183 173 145 177 130" fill="none" stroke="{1}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/></g>',
    front:
        '<circle cx="72" cy="56" r="6" fill="{1}"/><circle cx="88" cy="47" r="4" fill="{1}"/><circle cx="130" cy="60" r="5" fill="{1}"/>',
  ),
  MonsterKind(
    top: 48,
    profile: '42 49 51 60 47 88 51 118 47 146 54 172 53 230',
    faceY: 85,
    neckY: 137,
    shoulderY: 148,
    peak: 26,
    hasFixedPeak: true,
    eyes: MonsterEyes.visor,
    isPlain: true,
    back:
        '<rect x="40" y="64" width="26" height="20" rx="6" fill="{1}"/><rect x="134" y="64" width="26" height="20" rx="6" fill="{1}"/>',
    front:
        '<path d="M70 50l8 14-9 9M142 104l-13 7 3 12M62 160l13 9-2 14M124 166l9 12" fill="none" stroke="{1}" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"/><ellipse cx="100" cy="46" rx="40" ry="11" fill="#6CCB5F"/><ellipse cx="78" cy="54" rx="9" ry="9" fill="#6CCB5F"/><ellipse cx="122" cy="53" rx="7" ry="8" fill="#6CCB5F"/>',
  ),
  MonsterKind(
    top: 48,
    profile: '28 52 47 80 48 114 50 162 51 230',
    faceY: 87,
    neckY: 137,
    shoulderY: 148,
    peak: 20,
    hasFixedPeak: true,
    back:
        '$_earsAndTail<g transform="translate(75 56) scale(-1 1)"><path d="M-9 4C-8-10 0-24 16-30 14-14 12-4 8 8z" fill="{3}" stroke="{3}" stroke-width="5" stroke-linejoin="round"/></g><g transform="translate(125 56) scale(1 1)"><path d="M-9 4C-8-10 0-24 16-30 14-14 12-4 8 8z" fill="{3}" stroke="{3}" stroke-width="5" stroke-linejoin="round"/></g>',
    backUnderHat: _earsAndTail,
  ),
  MonsterKind(
    isBusy: true,
    top: 50,
    profile: '36 54 56 84 55 116 48 140 50 165 52 230',
    faceY: 80,
    neckY: 142,
    shoulderY: 152,
    mouthY: 108,
    mouthScale: 1.4,
    peak: 10,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    back:
        '<g class="t u" style="transform-origin:56px 112px"><g transform="translate(60 112) scale(-1 1)"><path d="M4-10C18-22 30-22 36-12 30-6 30 2 36 10 26 18 14 14 4 8z" fill="{5}" stroke="{5}" stroke-width="5" stroke-linejoin="round"/></g></g><g class="t" style="transform-origin:144px 112px"><g transform="translate(140 112) scale(1 1)"><path d="M4-10C18-22 30-22 36-12 30-6 30 2 36 10 26 18 14 14 4 8z" fill="{5}" stroke="{5}" stroke-width="5" stroke-linejoin="round"/></g></g>',
    crown:
        '<g class="t u" style="transform-origin:0px 0px"><path d="M0 0C-6-30 26-46 42-22" fill="none" stroke="{3}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><circle cx="43" cy="-10" r="17" fill="rgba(255,246,170,.45)"/><circle cx="43" cy="-10" r="10.5" fill="#FFF6B0"/></g>',
  ),
  MonsterKind(
    isBusy: true,
    top: 54,
    profile: '28 58 44 84 44 114 46 160 48 230',
    faceY: 89,
    neckY: 137,
    shoulderY: 148,
    peak: 16,
    hasFixedPeak: true,
    hasNose: true,
    hasMarks: true,
    back:
        '<circle cx="86.9" cy="143.4" r="18" fill="{8}"/><circle cx="64.1" cy="131.6" r="18" fill="{5}"/><circle cx="49.4" cy="110.6" r="18" fill="{8}"/><circle cx="46.4" cy="85.4" r="18" fill="{5}"/><circle cx="55.7" cy="61.7" r="18" fill="{8}"/><circle cx="75.1" cy="45" r="18" fill="{5}"/><circle cx="100.2" cy="39" r="18" fill="{8}"/><circle cx="125.3" cy="45.2" r="18" fill="{5}"/><circle cx="144.6" cy="62.1" r="18" fill="{8}"/><circle cx="153.6" cy="85.8" r="18" fill="{5}"/><circle cx="150.4" cy="111" r="18" fill="{8}"/><circle cx="135.6" cy="131.8" r="18" fill="{5}"/><circle cx="112.7" cy="143.5" r="18" fill="{8}"/><circle cx="100" cy="92" r="52" fill="{5}"/><circle cx="66" cy="56" r="14" fill="{0}"/><circle cx="66" cy="56" r="7.5" fill="{2}"/><circle cx="134" cy="56" r="14" fill="{0}"/><circle cx="134" cy="56" r="7.5" fill="{2}"/>',
    front: '<ellipse cx="100" cy="112" rx="24" ry="15" fill="{2}"/>',
  ),
  MonsterKind(
    isBusy: true,
    top: 48,
    profile: '28 52 47 80 48 114 50 162 51 230',
    faceY: 87,
    neckY: 137,
    shoulderY: 148,
    peak: 12,
    hasFixedPeak: true,
    hasNose: true,
    back:
        '$_batWings<g transform="translate(69 62) rotate(-16)"><path d="M-13 10L0-36 13 10z" fill="{0}" stroke="{0}" stroke-width="8" stroke-linejoin="round"/><path d="M-5 6L0-16.2 5 6z" fill="#D9707A" stroke="#D9707A" stroke-width="4" stroke-linejoin="round"/></g><g transform="translate(131 62) rotate(16)"><path d="M-13 10L0-36 13 10z" fill="{0}" stroke="{0}" stroke-width="8" stroke-linejoin="round"/><path d="M-5 6L0-16.2 5 6z" fill="#D9707A" stroke="#D9707A" stroke-width="4" stroke-linejoin="round"/></g>',
    backUnderHat: _batWings,
    front:
        '<path d="M70 144l8 11 7-7 8 9 7-9 7 9 8-9 7 7 8-11z" fill="{2}" stroke="{2}" stroke-width="5" stroke-linejoin="round"/>',
  ),
  MonsterKind(
    top: 44,
    profile: '31 49 53 80 53 116 52 160 54 230',
    faceY: 88,
    neckY: 142,
    shoulderY: 152,
    mouthY: 113,
    peak: 4,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    isPlain: true,
    front: '<path d="M40 122C66 110 134 110 160 122V230H40z" fill="{2}"/>',
    crown:
        '<path d="M-7 4L0-40 7 4z" fill="#FFF0D2" stroke="#FFF0D2" stroke-width="4" stroke-linejoin="round"/><path d="M-7-3l13-5M-5-14l9-4M-3-24l6-3" fill="none" stroke="#E9BE84" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterKind(
    hasCrest: true,
    top: 46,
    profile: '25 51 43 78 42 108 46 158 50 230',
    faceY: 82,
    neckY: 137,
    shoulderY: 148,
    mouthY: 121,
    mouthScale: 0.75,
    peak: 18,
    hasFixedPeak: true,
    isPlain: true,
    hasBigEars: true,
    back:
        '$_horseEars<g transform="translate(84 49) rotate(-16)"><path d="M-7 6L0 -14 7 6z" fill="{3}" stroke="{3}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(94 49) rotate(-6)"><path d="M-7 6L0 -20 7 6z" fill="{3}" stroke="{3}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(106 49) rotate(6)"><path d="M-7 6L0 -20 7 6z" fill="{3}" stroke="{3}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(116 49) rotate(16)"><path d="M-7 6L0 -14 7 6z" fill="{3}" stroke="{3}" stroke-width="6" stroke-linejoin="round"/></g>',
    backUnderHat: _horseEars,
    front:
        '<path d="M44 60L76 65" fill="none" stroke="{3}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><path d="M44 78L66 83" fill="none" stroke="{3}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><path d="M44 136L60 141" fill="none" stroke="{3}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><path d="M44 156L66 161" fill="none" stroke="{3}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><path d="M44 174L60 179" fill="none" stroke="{3}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><path d="M156 60L124 65" fill="none" stroke="{3}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><path d="M156 78L134 83" fill="none" stroke="{3}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><path d="M156 136L140 141" fill="none" stroke="{3}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><path d="M156 156L134 161" fill="none" stroke="{3}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><path d="M156 174L140 179" fill="none" stroke="{3}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><ellipse cx="100" cy="112" rx="29" ry="18" fill="{2}"/><ellipse cx="90" cy="106" rx="2.8" ry="3.6" fill="{3}"/><ellipse cx="110" cy="106" rx="2.8" ry="3.6" fill="{3}"/>',
  ),
  MonsterKind(
    top: 48,
    profile: '28 52 47 80 48 114 50 162 51 230',
    faceY: 87,
    neckY: 137,
    shoulderY: 148,
    peak: 26,
    hasFixedPeak: true,
    hasNose: true,
    front:
        '<path d="M112 58C132 60 146 78 142 100 128 108 110 100 106 84z" fill="{1}" stroke="{1}" stroke-width="4" stroke-linejoin="round"/><ellipse cx="100" cy="112" rx="25" ry="16" fill="{2}"/>',
    over:
        '<g class="t u" style="transform-origin:66px 60px"><g transform="translate(66 58) scale(-1 1)"><path d="M-6 0C6-10 22-4 26 14 30 34 24 46 16 46 6 44 8 24-6 0z" fill="{3}" stroke="{3}" stroke-width="6" stroke-linejoin="round"/></g></g><g class="t" style="transform-origin:134px 60px"><g transform="translate(134 58) scale(1 1)"><path d="M-6 0C6-10 22-4 26 14 30 34 24 46 16 46 6 44 8 24-6 0z" fill="{3}" stroke="{3}" stroke-width="6" stroke-linejoin="round"/></g></g>',
  ),
  MonsterKind(
    top: 48,
    profile: '28 52 47 80 48 114 50 162 51 230',
    faceY: 87,
    neckY: 137,
    shoulderY: 148,
    peak: 26,
    hasFixedPeak: true,
    hasNose: true,
    hasMarks: true,
    back:
        '<circle cx="62" cy="58" r="18" fill="{3}"/><circle cx="138" cy="58" r="18" fill="{3}"/>',
    front:
        '<path d="M40 40H160V136H40z" fill="{2}"/><ellipse cx="80" cy="90" rx="18" ry="22" fill="{1}" transform="rotate(-24 80 90)"/><ellipse cx="120" cy="90" rx="18" ry="22" fill="{1}" transform="rotate(24 120 90)"/>',
  ),
  MonsterKind(
    isBusy: true,
    top: 50,
    profile: '50 51 58 58 58 116 50 124 28 128 34 146 43 165 45 230',
    faceY: 80,
    neckY: 133,
    shoulderY: 154,
    mouthY: 101,
    mouthScale: 0.8,
    eyeScale: 0.85,
    peak: 2,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    back:
        '<path d="M98 52L74 22M102 52L128 20" fill="none" stroke="{3}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><circle cx="74" cy="21" r="6.5" fill="{5}"/><circle cx="128" cy="19" r="6.5" fill="{5}"/>',
    front:
        '<rect x="48" y="57" width="91" height="60" rx="16" fill="{1}"/><rect x="51" y="60" width="85" height="54" rx="13" fill="{2}"/><circle cx="147" cy="74" r="3.5" fill="{3}"/><circle cx="147" cy="86" r="3.5" fill="{3}"/>',
  ),
  MonsterKind(
    top: 52,
    profile: '46 53 53 60 53 100 54 150 54 230',
    faceY: 90,
    neckY: 137,
    shoulderY: 148,
    peak: 34,
    hasFixedPeak: true,
    isPlain: true,
    front:
        '<path d="M58 66V90M58 102V104" fill="none" stroke="{2}" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/><circle cx="68" cy="158" r="6" fill="{2}"/><circle cx="136" cy="146" r="4.5" fill="{2}"/><circle cx="128" cy="176" r="8" fill="{2}"/><circle cx="78" cy="182" r="4" fill="{2}"/>',
  ),
];

const _beeWings =
    '<g transform="translate(16 0) scale(.84 1)"><g class="t u" style="transform-origin:60px 120px"><ellipse cx="38" cy="104" rx="34" ry="22" fill="#FFFFFF" transform="rotate(28 38 104)"/><ellipse cx="42" cy="134" rx="25" ry="15" fill="#FFFFFF" transform="rotate(-16 42 134)"/></g><g class="t" style="transform-origin:140px 120px"><ellipse cx="162" cy="104" rx="34" ry="22" fill="#FFFFFF" transform="rotate(-28 162 104)"/><ellipse cx="158" cy="134" rx="25" ry="15" fill="#FFFFFF" transform="rotate(16 158 134)"/></g></g>';

const _butterflyWings =
    '<g transform="translate(24 0) scale(.76 1)"><g class="t u" style="transform-origin:60px 120px"><g transform="translate(62 124) scale(-1 1)"><path d="M0 0C4-40 34-62 58-54 64-30 48-6 26 2 44 4 52 22 42 40 24 46 6 32 0 14z" fill="{5}" stroke="{5}" stroke-width="5" stroke-linejoin="round"/><circle cx="38" cy="-30" r="11" fill="{6}"/><circle cx="38" cy="-30" r="5" fill="{8}"/><circle cx="29" cy="22" r="7" fill="{6}"/></g></g><g class="t" style="transform-origin:140px 120px"><g transform="translate(138 124) scale(1 1)"><path d="M0 0C4-40 34-62 58-54 64-30 48-6 26 2 44 4 52 22 42 40 24 46 6 32 0 14z" fill="{5}" stroke="{5}" stroke-width="5" stroke-linejoin="round"/><circle cx="38" cy="-30" r="11" fill="{6}"/><circle cx="38" cy="-30" r="5" fill="{8}"/><circle cx="29" cy="22" r="7" fill="{6}"/></g></g></g>';

const _tails =
    '<g transform="translate(27 -7) scale(.73 1)"><g class="t u" style="transform-origin:100px 170px"><g transform="translate(100 170) rotate(-76)"><ellipse cx="0" cy="-66" rx="15.8" ry="44.8" fill="#1F1B2B"/><ellipse cx="0" cy="-67" rx="14.5" ry="43" fill="{0}"/><path d="M-13.2-85Q0-72 13.2-85C11-103 5-110 0-110S-11-103-13.2-85z" fill="{2}"/></g></g><g class="t" style="transform-origin:100px 170px"><g transform="translate(100 170) rotate(-52)"><ellipse cx="0" cy="-66" rx="15.8" ry="44.8" fill="#1F1B2B"/><ellipse cx="0" cy="-67" rx="14.5" ry="43" fill="{0}"/><path d="M-13.2-85Q0-72 13.2-85C11-103 5-110 0-110S-11-103-13.2-85z" fill="{2}"/></g></g><g class="t u" style="transform-origin:100px 170px"><g transform="translate(100 170) rotate(-28)"><ellipse cx="0" cy="-66" rx="15.8" ry="44.8" fill="#1F1B2B"/><ellipse cx="0" cy="-67" rx="14.5" ry="43" fill="{0}"/><path d="M-13.2-85Q0-72 13.2-85C11-103 5-110 0-110S-11-103-13.2-85z" fill="{2}"/></g></g><g class="t" style="transform-origin:100px 170px"><g transform="translate(100 170) rotate(28)"><ellipse cx="0" cy="-66" rx="15.8" ry="44.8" fill="#1F1B2B"/><ellipse cx="0" cy="-67" rx="14.5" ry="43" fill="{0}"/><path d="M-13.2-85Q0-72 13.2-85C11-103 5-110 0-110S-11-103-13.2-85z" fill="{2}"/></g></g><g class="t u" style="transform-origin:100px 170px"><g transform="translate(100 170) rotate(52)"><ellipse cx="0" cy="-66" rx="15.8" ry="44.8" fill="#1F1B2B"/><ellipse cx="0" cy="-67" rx="14.5" ry="43" fill="{0}"/><path d="M-13.2-85Q0-72 13.2-85C11-103 5-110 0-110S-11-103-13.2-85z" fill="{2}"/></g></g><g class="t" style="transform-origin:100px 170px"><g transform="translate(100 170) rotate(76)"><ellipse cx="0" cy="-66" rx="15.8" ry="44.8" fill="#1F1B2B"/><ellipse cx="0" cy="-67" rx="14.5" ry="43" fill="{0}"/><path d="M-13.2-85Q0-72 13.2-85C11-103 5-110 0-110S-11-103-13.2-85z" fill="{2}"/></g></g></g>';

const _fins =
    '<g transform="translate(100 88) rotate(-96)"><path d="M-6-50L0-66 6-50z" fill="{1}" stroke="{1}" stroke-width="5" stroke-linejoin="round"/></g><g transform="translate(100 88) rotate(-76)"><path d="M-6-50L0-66 6-50z" fill="{1}" stroke="{1}" stroke-width="5" stroke-linejoin="round"/></g><g transform="translate(100 88) rotate(76)"><path d="M-6-50L0-66 6-50z" fill="{1}" stroke="{1}" stroke-width="5" stroke-linejoin="round"/></g><g transform="translate(100 88) rotate(96)"><path d="M-6-50L0-66 6-50z" fill="{1}" stroke="{1}" stroke-width="5" stroke-linejoin="round"/></g><g class="t u" style="transform-origin:56px 100px"><g transform="translate(60 100) scale(-1 1)"><path d="M4-10C18-22 30-22 36-12 30-6 30 2 36 10 26 18 14 14 4 8z" fill="{5}" stroke="{5}" stroke-width="5" stroke-linejoin="round"/></g></g><g class="t" style="transform-origin:144px 100px"><g transform="translate(140 100) scale(1 1)"><path d="M4-10C18-22 30-22 36-12 30-6 30 2 36 10 26 18 14 14 4 8z" fill="{5}" stroke="{5}" stroke-width="5" stroke-linejoin="round"/></g></g>';

const _earsAndTail =
    '<g class="t" style="transform-origin:60px 170px"><path d="M70 186C36 190 26 160 38 138" fill="none" stroke="{1}" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/><g transform="translate(38 134) rotate(12)"><path d="M-10 4L0-14 10 4z" fill="{1}" stroke="{1}" stroke-width="6" stroke-linejoin="round"/></g></g><g transform="translate(52 92) rotate(-74)"><path d="M-13 10L0-20 13 10z" fill="{0}" stroke="{0}" stroke-width="8" stroke-linejoin="round"/><path d="M-5 6L0-9 5 6z" fill="{2}" stroke="{2}" stroke-width="4" stroke-linejoin="round"/></g><g transform="translate(148 92) rotate(74)"><path d="M-13 10L0-20 13 10z" fill="{0}" stroke="{0}" stroke-width="8" stroke-linejoin="round"/><path d="M-5 6L0-9 5 6z" fill="{2}" stroke="{2}" stroke-width="4" stroke-linejoin="round"/></g>';

const _batWings =
    '<g transform="translate(16 0) scale(.84 1)"><g class="t u" style="transform-origin:56px 134px"><g transform="translate(60 134) scale(-1 1)"><path d="M0 12C10-24 30-40 54-38 46-26 48-16 56-8 44-9 38-4 37 6 28 2 20 8 16 22z" fill="{3}" stroke="{3}" stroke-width="5" stroke-linejoin="round"/><path d="M8 6Q22-22 48-32M12 10Q26-4 42-6" fill="none" stroke="{1}" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/></g></g><g class="t" style="transform-origin:144px 134px"><g transform="translate(140 134) scale(1 1)"><path d="M0 12C10-24 30-40 54-38 46-26 48-16 56-8 44-9 38-4 37 6 28 2 20 8 16 22z" fill="{3}" stroke="{3}" stroke-width="5" stroke-linejoin="round"/><path d="M8 6Q22-22 48-32M12 10Q26-4 42-6" fill="none" stroke="{1}" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/></g></g></g>';

const _horseEars =
    '<g transform="translate(71 58) rotate(-22)"><ellipse cx="0" cy="-14" rx="10" ry="20" fill="{0}"/><ellipse cx="0" cy="-12" rx="5.5" ry="13.6" fill="{2}"/></g><g transform="translate(129 58) rotate(22)"><ellipse cx="0" cy="-14" rx="10" ry="20" fill="{0}"/><ellipse cx="0" cy="-12" rx="5.5" ry="13.6" fill="{2}"/></g>';
