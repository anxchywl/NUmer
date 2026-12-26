import 'monster_kind.dart';

const monsterKinds1 = [
  MonsterKind(
    top: 46,
    profile: '24 50 44 76 50 118 52 170 51 230',
    faceY: 88,
    neckY: 131,
    shoulderY: 143,
    peak: 30,
    hasMarks: true,
    back: _horns,
    backUnderHat: '<g transform="translate(-33 19) scale(1.33 1)">$_horns</g>',
  ),
  MonsterKind(
    hasCrest: true,
    top: 42,
    profile: '26 48 46 76 50 112 53 160 55 230',
    faceY: 90,
    neckY: 133,
    shoulderY: 145,
    peak: 26,
    back:
        '$_sideSpines<g transform="translate(86 50) rotate(-24)"><path d="M-7 6L0 -16 7 6z" fill="{0}" stroke="{0}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 47) rotate(4)"><path d="M-8 6L0 -21 8 6z" fill="{0}" stroke="{0}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(114 50) rotate(30)"><path d="M-7 6L0 -14 7 6z" fill="{0}" stroke="{0}" stroke-width="6" stroke-linejoin="round"/></g>',
    backUnderHat: _sideSpines,
    front:
        '<path d="M78 146l7 13 8-8 7 12 7-12 8 8 7-13z" fill="{2}" stroke="{2}" stroke-width="5" stroke-linejoin="round"/>',
  ),
  MonsterKind(
    top: 32,
    profile: '32 40 53 70 42 104 21 126 26 144 37 164 39 230',
    faceY: 80,
    neckY: 129,
    shoulderY: 152,
    peak: -4,
    hasMarks: true,
    back:
        '<g class="t u" style="transform-origin:80px 44px"><path d="M80 46Q78 28 66 20" fill="none" stroke="{1}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><circle cx="65" cy="18" r="8" fill="{5}"/><circle cx="62" cy="15" r="2.6" fill="#FFFFFF"/></g><g class="t" style="transform-origin:120px 44px"><path d="M120 46Q122 28 134 20" fill="none" stroke="{1}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><circle cx="135" cy="18" r="8" fill="{5}"/><circle cx="132" cy="15" r="2.6" fill="#FFFFFF"/></g>',
    backUnderHat: '',
  ),
  MonsterKind(
    top: 58,
    profile: '28 63 51 90 51 118 50 160 52 230',
    faceY: 60,
    neckY: 135,
    shoulderY: 146,
    mouthY: 100,
    mouthScale: 1.25,
    peak: 42,
    eyes: MonsterEyes.stalks,
    head: MonsterHead.raised,
    hasMarks: true,
    back:
        '<circle cx="73" cy="60" r="21" fill="{0}"/><circle cx="127" cy="60" r="21" fill="{0}"/>',
  ),
  MonsterKind(
    isBusy: true,
    top: 48,
    profile: '32 55 54 86 43 112 32 128 38 150 44 180 45 230',
    faceY: 88,
    neckY: 131,
    shoulderY: 147,
    peak: 32,
    hasMarks: true,
    back:
        '<g class="t u" style="transform-origin:56px 66px"><g transform="translate(56 66) rotate(-34) scale(-1 1)"><path d="M0 0H20" fill="none" stroke="{5}" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><path d="M8 0l3-9M15 0l3-8M8 0l3 9M15 0l3 8" fill="none" stroke="{5}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></g></g><g class="t" style="transform-origin:49px 84px"><g transform="translate(49 84) rotate(-4) scale(-1 1)"><path d="M0 0H20" fill="none" stroke="{5}" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><path d="M8 0l3-9M15 0l3-8M8 0l3 9M15 0l3 8" fill="none" stroke="{5}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></g></g><g class="t u" style="transform-origin:53px 102px"><g transform="translate(53 102) rotate(24) scale(-1 1)"><path d="M0 0H20" fill="none" stroke="{5}" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><path d="M8 0l3-9M15 0l3-8M8 0l3 9M15 0l3 8" fill="none" stroke="{5}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></g></g><g class="t u" style="transform-origin:144px 66px"><g transform="translate(144 66) rotate(-34) scale(1 1)"><path d="M0 0H20" fill="none" stroke="{5}" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><path d="M8 0l3-9M15 0l3-8M8 0l3 9M15 0l3 8" fill="none" stroke="{5}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></g></g><g class="t" style="transform-origin:151px 84px"><g transform="translate(151 84) rotate(-4) scale(1 1)"><path d="M0 0H20" fill="none" stroke="{5}" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><path d="M8 0l3-9M15 0l3-8M8 0l3 9M15 0l3 8" fill="none" stroke="{5}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></g></g><g class="t u" style="transform-origin:147px 102px"><g transform="translate(147 102) rotate(24) scale(1 1)"><path d="M0 0H20" fill="none" stroke="{5}" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><path d="M8 0l3-9M15 0l3-8M8 0l3 9M15 0l3 8" fill="none" stroke="{5}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></g></g>',
  ),
  MonsterKind(
    hasCrest: true,
    top: 46,
    profile: '23 50 42 76 48 108 49 158 52 230',
    faceY: 80,
    neckY: 137,
    shoulderY: 148,
    mouthY: 119,
    mouthScale: 0.8,
    peak: 30,
    hasMarks: true,
    back:
        '$_sideHorns<g transform="translate(66 66) rotate(-48)"><path d="M-8 6L0 -13 8 6z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(81 49) rotate(-24)"><path d="M-8 6L0 -13 8 6z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 43)"><path d="M-8 6L0 -13 8 6z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(119 49) rotate(24)"><path d="M-8 6L0 -13 8 6z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(134 66) rotate(48)"><path d="M-8 6L0 -13 8 6z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g>',
    backUnderHat: _sideHorns,
    front:
        '<ellipse cx="100" cy="110" rx="31" ry="19" fill="{2}"/><ellipse cx="90" cy="103" rx="2.8" ry="3.6" fill="{3}"/><ellipse cx="110" cy="103" rx="2.8" ry="3.6" fill="{3}"/>',
  ),
  MonsterKind(
    top: 32,
    profile: '5 38 19 58 42 92 51 130 55 230',
    faceY: 96,
    neckY: 138,
    shoulderY: 149,
    peak: 32,
    hasMarks: true,
    front:
        '<circle cx="66" cy="168" r="5" fill="{2}"/><circle cx="132" cy="152" r="3.5" fill="{2}"/><circle cx="126" cy="172" r="6" fill="{2}"/>',
  ),
  MonsterKind(
    top: 42,
    profile: '29 49 48 80 51 120 50 170 48 230',
    faceY: 84,
    neckY: 136,
    shoulderY: 146,
    peak: 26,
    lips: MonsterLips.beak,
    hasMarks: true,
    back:
        '<g transform="translate(68 58) scale(-1 1)"><path d="M-14 2L9-22 12 16z" fill="{0}" stroke="{0}" stroke-width="7" stroke-linejoin="round"/></g><g transform="translate(132 58) scale(1 1)"><path d="M-14 2L9-22 12 16z" fill="{0}" stroke="{0}" stroke-width="7" stroke-linejoin="round"/></g>',
    backUnderHat: '',
    front:
        '<circle cx="82" cy="84" r="23" fill="{2}"/><circle cx="118" cy="84" r="23" fill="{2}"/>',
  ),
  MonsterKind(
    top: 52,
    profile: '26 58 46 86 48 118 50 165 52 230',
    faceY: 92,
    neckY: 134,
    shoulderY: 146,
    peak: 6,
    hasFixedPeak: true,
    hasMarks: true,
    hasBigEars: true,
    back:
        '<g class="t u" style="transform-origin:80px 62px"><g transform="translate(80 66) rotate(-14)"><ellipse cx="0" cy="-26" rx="12" ry="34" fill="{0}"/><ellipse cx="0" cy="-24" rx="6" ry="24" fill="{2}"/></g></g><g class="t" style="transform-origin:120px 62px"><g transform="translate(120 66) rotate(14)"><ellipse cx="0" cy="-26" rx="12" ry="34" fill="{0}"/><ellipse cx="0" cy="-24" rx="6" ry="24" fill="{2}"/></g></g>',
    backUnderHat:
        '<g class="t u" style="transform-origin:70px 74px"><g transform="translate(70 74) rotate(-40)"><ellipse cx="0" cy="-26" rx="12" ry="34" fill="{0}"/><ellipse cx="0" cy="-24" rx="6" ry="24" fill="{2}"/></g></g><g class="t" style="transform-origin:130px 74px"><g transform="translate(130 74) rotate(40)"><ellipse cx="0" cy="-26" rx="12" ry="34" fill="{0}"/><ellipse cx="0" cy="-24" rx="6" ry="24" fill="{2}"/></g></g>',
  ),
  MonsterKind(
    top: 42,
    profile: '29 48 51 82 50 116 52 165 54 230',
    faceY: 88,
    neckY: 134,
    shoulderY: 146,
    peak: -4,
    hasFixedPeak: true,
    hasNose: true,
    hasMarks: true,
    back:
        '<circle cx="62" cy="58" r="18" fill="{0}"/><circle cx="62" cy="58" r="10" fill="{2}"/><circle cx="138" cy="58" r="18" fill="{0}"/><circle cx="138" cy="58" r="10" fill="{2}"/>',
  ),
  MonsterKind(
    hasCrest: true,
    top: 50,
    profile: '36 51 47 62 47 106 38 120 36 130 45 150 47 230',
    faceY: 84,
    neckY: 128,
    shoulderY: 149,
    peak: 34,
    eyes: MonsterEyes.visor,
    hasMarks: true,
    back:
        '<g class="t" style="transform-origin:100px 50px"><path d="M100 52V32" fill="none" stroke="{3}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><circle cx="100" cy="27" r="8" fill="{5}"/><circle cx="97" cy="24" r="2.6" fill="#FFFFFF"/></g><rect x="47" y="74" width="10" height="24" rx="5" fill="{1}"/><rect x="143" y="74" width="10" height="24" rx="5" fill="{1}"/>',
    backUnderHat:
        '<rect x="47" y="74" width="10" height="24" rx="5" fill="{1}"/><rect x="143" y="74" width="10" height="24" rx="5" fill="{1}"/>',
  ),
  MonsterKind(
    isBusy: true,
    top: 66,
    profile: '30 68 40 96 43 124 47 160 48 230',
    faceY: 103,
    neckY: 143,
    shoulderY: 152,
    peak: 66,
    head: MonsterHead.mushroom,
    hasMarks: true,
  ),
  MonsterKind(
    top: 30,
    profile: '22 36 34 58 28 82 17 100 17 118 33 142 46 166 49 230',
    faceY: 61,
    neckY: 111,
    shoulderY: 156,
    mouthY: 83,
    eyeScale: 0.82,
    peak: 14,
    hasMarks: true,
    back:
        '<g transform="translate(74 48) rotate(-62)"><ellipse cx="0" cy="-11" rx="7" ry="14" fill="{0}"/><ellipse cx="0" cy="-10" rx="3.5" ry="9" fill="{2}"/></g><g transform="translate(126 48) rotate(62)"><ellipse cx="0" cy="-11" rx="7" ry="14" fill="{0}"/><ellipse cx="0" cy="-10" rx="3.5" ry="9" fill="{2}"/></g>',
  ),
  MonsterKind(
    top: 42,
    profile: '28 48 49 80 53 116 54 165 55 230',
    faceY: 84,
    neckY: 139,
    shoulderY: 149,
    peak: 42,
    lips: MonsterLips.tusks,
    hasMarks: true,
  ),
  MonsterKind(
    isBusy: true,
    top: 40,
    profile: '24 46 41 74 34 106 23 124 30 144 40 166 42 230',
    faceY: 80,
    neckY: 133,
    shoulderY: 153,
    eyeScale: 0.88,
    peak: 40,
    head: MonsterHead.helmet,
    hasMarks: true,
  ),
  MonsterKind(
    top: 74,
    profile: '24 78 43 102 48 128 51 165 52 230',
    faceY: 42,
    neckY: 139,
    shoulderY: 150,
    mouthY: 108,
    mouthScale: 1.1,
    peak: 12,
    eyes: MonsterEyes.single,
    head: MonsterHead.stalk,
    hasMarks: true,
    back:
        '<path d="M100 90Q92 70 100 46" fill="none" stroke="{0}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/><circle cx="100" cy="42" r="29" fill="{0}"/>',
  ),
  MonsterKind(
    top: 40,
    profile: '25 47 40 74 42 118 43 170 43 230',
    faceY: 86,
    neckY: 134,
    shoulderY: 144,
    peak: 24,
    hasFlower: true,
    hasMarks: true,
    front:
        '<path d="M76 58V66" fill="none" stroke="{1}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M100 46V66" fill="none" stroke="{1}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M124 58V66" fill="none" stroke="{1}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M62 112l-4-4M62 112l4-4" fill="none" stroke="{2}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M138 112l-4-4M138 112l4-4" fill="none" stroke="{2}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M63 70l-4-4M63 70l4-4" fill="none" stroke="{2}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M137 70l-4-4M137 70l4-4" fill="none" stroke="{2}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M88 158l-4-4M88 158l4-4" fill="none" stroke="{2}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M112 158l-4-4M112 158l4-4" fill="none" stroke="{2}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M88 182l-4-4M88 182l4-4" fill="none" stroke="{2}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M112 182l-4-4M112 182l4-4" fill="none" stroke="{2}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterKind(
    top: 50,
    profile: '30 56 49 86 52 120 52 165 50 230',
    faceY: 99,
    neckY: 142,
    shoulderY: 152,
    peak: 50,
    lips: MonsterLips.beak,
    head: MonsterHead.eggshell,
    hasMarks: true,
  ),
  MonsterKind(
    isBusy: true,
    hasCrest: true,
    top: 44,
    profile: '24 48 43 76 47 108 50 158 52 230',
    faceY: 80,
    neckY: 137,
    shoulderY: 148,
    mouthY: 119,
    mouthScale: 0.8,
    peak: 26,
    hasFixedPeak: true,
    hasMarks: true,
    back:
        '$_dragonWings<g transform="translate(75 56) scale(-1 1)"><path d="M-8 6C-8-12 0-24 14-30 13-16 12-4 8 8z" fill="#FFE9BF" stroke="#FFE9BF" stroke-width="4" stroke-linejoin="round"/><path d="M-4-4l10 4" fill="none" stroke="#EBC27A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></g><g transform="translate(125 56) scale(1 1)"><path d="M-8 6C-8-12 0-24 14-30 13-16 12-4 8 8z" fill="#FFE9BF" stroke="#FFE9BF" stroke-width="4" stroke-linejoin="round"/><path d="M-4-4l10 4" fill="none" stroke="#EBC27A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></g><g transform="translate(90 48) rotate(-14)"><path d="M-6 6L0 -9 6 6z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(110 48) rotate(14)"><path d="M-6 6L0 -9 6 6z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(100 45)"><path d="M-7 6L0 -14 7 6z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g>',
    backUnderHat: _dragonWings,
    front:
        '<ellipse cx="100" cy="110" rx="30" ry="18" fill="{2}"/><ellipse cx="90" cy="103" rx="3" ry="3.8" fill="{3}"/><ellipse cx="110" cy="103" rx="3" ry="3.8" fill="{3}"/>',
  ),
  MonsterKind(
    isBusy: true,
    top: 46,
    profile: '25 51 44 78 44 110 48 158 50 230',
    faceY: 82,
    neckY: 138,
    shoulderY: 149,
    mouthY: 121,
    mouthScale: 0.75,
    peak: 6,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    hasMarks: true,
    back:
        '<g transform="translate(68 58) rotate(-24)"><path d="M-8 8L0-20 8 8z" fill="{0}" stroke="{0}" stroke-width="6" stroke-linejoin="round"/><path d="M-3 4L0-10 3 4z" fill="{2}" stroke="{2}" stroke-width="3" stroke-linejoin="round"/></g><g transform="translate(132 58) rotate(24)"><path d="M-8 8L0-20 8 8z" fill="{0}" stroke="{0}" stroke-width="6" stroke-linejoin="round"/><path d="M-3 4L0-10 3 4z" fill="{2}" stroke="{2}" stroke-width="3" stroke-linejoin="round"/></g><circle cx="52" cy="74" r="17" fill="{5}"/><circle cx="47" cy="98" r="18" fill="{6}"/><circle cx="50" cy="124" r="17" fill="{5}"/><circle cx="62" cy="54" r="15" fill="{6}"/>',
    front:
        '<ellipse cx="100" cy="112" rx="31" ry="20" fill="{2}"/><ellipse cx="90" cy="106" rx="2.8" ry="3.6" fill="{3}"/><ellipse cx="110" cy="106" rx="2.8" ry="3.6" fill="{3}"/>',
    crown:
        '<path d="M-8 0L0-42 8 0z" fill="#EDB83A" stroke="#EDB83A" stroke-width="4" stroke-linejoin="round"/><path d="M-8-7l14-5M-5-18l9-4M-3-28l6-3" fill="none" stroke="#E39A00" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/><circle cx="-13" cy="4" r="12" fill="{5}"/><circle cx="4" cy="6" r="12" fill="{6}"/><circle cx="17" cy="9" r="9" fill="{5}"/>',
  ),
];

const _sideSpines =
    '<g transform="translate(53 100) rotate(-112)"><path d="M-7 6L0 -11 7 6z" fill="{0}" stroke="{0}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(51 116) rotate(-118)"><path d="M-7 6L0 -11 7 6z" fill="{0}" stroke="{0}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(147 100) rotate(112)"><path d="M-7 6L0 -11 7 6z" fill="{0}" stroke="{0}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(149 116) rotate(118)"><path d="M-7 6L0 -11 7 6z" fill="{0}" stroke="{0}" stroke-width="6" stroke-linejoin="round"/></g>';

const _sideHorns =
    '<g transform="translate(60 88) rotate(-74)"><path d="M-8 6L0 -13 8 6z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g><g transform="translate(140 88) rotate(74)"><path d="M-8 6L0 -13 8 6z" fill="{5}" stroke="{5}" stroke-width="6" stroke-linejoin="round"/></g>';

const _dragonWings =
    '<g transform="translate(16 0) scale(.84 1)"><g class="t u" style="transform-origin:56px 138px"><g transform="translate(60 132) scale(-1 1)"><path d="M0 12C10-24 30-40 52-38 46-26 48-16 54-8 44-9 38-4 37 6 28 2 20 8 16 22z" fill="{5}" stroke="{5}" stroke-width="5" stroke-linejoin="round"/><path d="M8 6Q22-22 46-32M12 10Q26-4 40-6" fill="none" stroke="{8}" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/></g></g><g class="t" style="transform-origin:144px 138px"><g transform="translate(140 132) scale(1 1)"><path d="M0 12C10-24 30-40 52-38 46-26 48-16 54-8 44-9 38-4 37 6 28 2 20 8 16 22z" fill="{5}" stroke="{5}" stroke-width="5" stroke-linejoin="round"/><path d="M8 6Q22-22 46-32M12 10Q26-4 40-6" fill="none" stroke="{8}" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/></g></g></g>';

const _horns =
    '<g transform="translate(70 58) scale(-1 1)"><path d="M-9 4C-8-8 2-14 14-20 15-6 10 4 6 10z" fill="#FFE9BF" stroke="#FFE9BF" stroke-width="4" stroke-linejoin="round"/><path d="M-5-3l9 5M2-9l8 4" fill="none" stroke="#EBC27A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></g><g transform="translate(130 58) scale(1 1)"><path d="M-9 4C-8-8 2-14 14-20 15-6 10 4 6 10z" fill="#FFE9BF" stroke="#FFE9BF" stroke-width="4" stroke-linejoin="round"/><path d="M-5-3l9 5M2-9l8 4" fill="none" stroke="#EBC27A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></g>';
