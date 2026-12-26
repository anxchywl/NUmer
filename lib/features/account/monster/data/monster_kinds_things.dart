import 'monster_kind.dart';

// things from a dormitory
const thingKinds = [
  MonsterKind(
    top: 26,
    faceY: 94,
    peak: 20,
    profile: '42 27 52 37 52 100 52 160 52 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    isPlain: true,
    tones: 'DCE6EC A9BBC6 FFFFFF 3A4A56',
    front:
        '<path d="M40 62H160" fill="none" stroke="{1}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M60 40V54M60 72V96" fill="none" stroke="#6F8492" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><circle cx="134" cy="44" r="5" fill="#F2545B"/><path d="M112 40h10v9h-10z" fill="#F9D94C" stroke="#F9D94C" stroke-width="1" stroke-linejoin="round"/><g transform="rotate(6 132 166)"><rect x="116" y="152" width="32" height="30" rx="1" fill="#FFF3B0"/><path d="M122 162h18M122 170h12" fill="none" stroke="#C9A94A" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/><circle cx="132" cy="153" r="4" fill="#F2545B"/></g><circle cx="84" cy="152" r="5" fill="#5FC24F"/>',
  ),
  MonsterKind(
    top: 66,
    faceY: 102,
    peak: 26,
    profile: '40 67 57 79 58 112 57 160 57 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    isPlain: true,
    tones: 'C9D2DE 95A1B3 EEF3F8 2F3646',
    back:
        '<path d="M154 118H170V128H154z" fill="#3B3F4E" stroke="#3B3F4E" stroke-width="4" stroke-linejoin="round"/>',
    front:
        '<rect x="58" y="72" width="84" height="6" rx="3" fill="#5B6375"/><circle cx="100" cy="186" r="10" fill="#5B6375"/><path d="M100 186l5-6" fill="none" stroke="#F2545B" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
    crown:
        '<g transform="translate(-20 4)"><path d="M-16 0V-22Q-22-34-10-36H10Q22-34 16-22V0z" fill="#B97C3A" stroke="#B97C3A" stroke-width="4" stroke-linejoin="round"/><path d="M-10 0V-22Q-14-29-7-30H7Q14-29 10-22V0z" fill="#F4DBAA" stroke="#F4DBAA" stroke-width="3" stroke-linejoin="round"/></g><g transform="translate(20 4)"><path d="M-16 0V-22Q-22-34-10-36H10Q22-34 16-22V0z" fill="#C98F4B" stroke="#C98F4B" stroke-width="4" stroke-linejoin="round"/><path d="M-10 0V-22Q-14-29-7-30H7Q14-29 10-22V0z" fill="#F4DBAA" stroke="#F4DBAA" stroke-width="3" stroke-linejoin="round"/></g>',
  ),
  MonsterKind(
    top: 30,
    faceY: 96,
    peak: 24,
    profile: '44 31 54 41 54 100 54 160 54 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    isPlain: true,
    tones: 'EEF2F5 BCC8D1 FFFFFF 34424E',
    front:
        '<path d="M40 54H160" fill="none" stroke="{1}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><rect x="58" y="40" width="26" height="8" rx="2" fill="#5B6375"/><circle cx="124" cy="44" r="5" fill="#5B8DEF"/><circle cx="140" cy="44" r="5" fill="#F2545B"/><circle cx="100" cy="99" r="46" fill="#8FA3B3"/><circle cx="100" cy="99" r="39" fill="#CDE9F7"/><path d="M61 104Q74 96 88 104 102 112 116 104 128 98 139 104A39 39 0 0 1 61 104z" fill="#7FC0E6" stroke="#7FC0E6" stroke-width="0.1" stroke-linejoin="round"/>',
  ),
  MonsterKind(
    top: 54,
    faceY: 96,
    peak: 14,
    profile: '24 58 45 78 51 110 55 160 56 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    isPlain: true,
    hasMarks: true,
    back:
        '<path d="M62 80C44 14 156 14 138 80" fill="none" stroke="{3}" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/><path d="M52 132C30 130 30 104 14 96L24 86C44 92 48 108 60 110z" fill="{0}" stroke="{0}" stroke-width="4" stroke-linejoin="round"/>',
    crown:
        '<path d="M-26 6Q0-12 26 6z" fill="{1}" stroke="{1}" stroke-width="4" stroke-linejoin="round"/><circle cx="0" cy="-9" r="7" fill="{3}"/>',
  ),
  MonsterKind(
    hasCrest: true,
    top: 46,
    faceY: 88,
    peak: 30,
    profile: '34 49 51 64 53 110 55 160 55 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    isPlain: true,
    back:
        '$_strap<path d="M82 52C80 26 120 26 118 52" fill="none" stroke="{3}" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>',
    backUnderHat: _strap,
    front:
        '<path d="M58 66Q100 50 142 66" fill="none" stroke="{8}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><rect x="62" y="156" width="76" height="60" rx="12" fill="{1}"/><path d="M70 168H130" fill="none" stroke="{6}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M124 168v10" fill="none" stroke="{6}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterKind(
    top: 48,
    faceY: 90,
    peak: 32,
    profile: '36 49 48 59 48 110 48 160 48 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    isPlain: true,
    tones: '7E879B 4D566B 9AA5BC 161A24',
    front:
        '<rect x="40" y="40" width="120" height="16" rx="0" fill="#E8A33A"/><rect x="60" y="152" width="80" height="30" rx="5" fill="#232835"/><rect x="64" y="156" width="13" height="22" rx="2" fill="#F2545B"/>',
    chestPrint: '<text x="108" y="173" font-size="15" fill="#F6F1E4">1%</text>',
    crown:
        '<rect x="-14" y="-12" width="28" height="16" rx="3" fill="#C9D2DE"/>',
  ),
  MonsterKind(
    brimLimit: 50,
    top: 34,
    faceY: 96,
    peak: 28,
    profile: '41 35 51 45 51 100 51 160 51 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    isPlain: true,
    tones: '5E6B8C 434D68 AEB9D4 1B2030',
    front:
        '<rect x="58" y="52" width="84" height="19" rx="4" fill="#C4DDB6"/><text x="100" y="62" font-size="14" fill="#2F4A2A">2+2=5</text><rect x="62" y="150" width="14" height="11" rx="3" fill="#E9E5DA"/><rect x="82" y="150" width="14" height="11" rx="3" fill="#E9E5DA"/><rect x="102" y="150" width="14" height="11" rx="3" fill="#E9E5DA"/><rect x="122" y="150" width="14" height="11" rx="3" fill="#E8A33A"/><rect x="62" y="166" width="14" height="11" rx="3" fill="#E9E5DA"/><rect x="82" y="166" width="14" height="11" rx="3" fill="#E9E5DA"/><rect x="102" y="166" width="14" height="11" rx="3" fill="#E9E5DA"/><rect x="122" y="166" width="14" height="11" rx="3" fill="#E8A33A"/><rect x="62" y="182" width="14" height="11" rx="3" fill="#E9E5DA"/><rect x="82" y="182" width="14" height="11" rx="3" fill="#E9E5DA"/><rect x="102" y="182" width="14" height="11" rx="3" fill="#E9E5DA"/><rect x="122" y="182" width="14" height="11" rx="3" fill="#E8A33A"/>',
  ),
  MonsterKind(
    top: 30,
    faceY: 84,
    peak: -4,
    profile: '34 38 55 76 47 110 35 132 40 160 44 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    isPlain: true,
    tones: 'FFE27A E0B23A FFF6CC 6B4F08',
    back:
        '<path d="M100 14V6M54 37l-7-7M146 37l7-7M31 78H21M169 78h10" fill="none" stroke="#FFE27A" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
    front:
        '<ellipse cx="72" cy="58" rx="8" ry="14" fill="#FFF9DF" transform="rotate(30 72 58)"/><rect x="40" y="140" width="120" height="100" rx="0" fill="#9AA5B5"/><path d="M40 156Q100 168 160 154M40 172Q100 184 160 170M40 188Q100 200 160 186" fill="none" stroke="#6B7686" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterKind(
    top: 58,
    faceY: 98,
    peak: 10,
    profile: '46 59 55 68 55 110 55 160 55 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    isPlain: true,
    tones: 'D2A36C A9793F EBCB9E 53340E',
    front:
        '<rect x="88" y="50" width="24" height="22" rx="0" fill="#EAD9B0"/><path d="M44 146H156" fill="none" stroke="{1}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
    chestPrint:
        '<text x="100" y="176" font-size="17" fill="#8E2C35">FRAGILE</text><path d="M68 184h64" fill="none" stroke="#8E2C35" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>',
    crown:
        '<path d="M-52 2L-70-16-24-22-4 0z" fill="{0}" stroke="{0}" stroke-width="4" stroke-linejoin="round"/><path d="M52 2L70-16 24-22 4 0z" fill="{1}" stroke="{1}" stroke-width="4" stroke-linejoin="round"/>',
  ),
  MonsterKind(
    top: 44,
    faceY: 90,
    peak: 14,
    profile: '38 49 58 84 52 118 42 138 45 165 47 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    isPlain: true,
    hasMarks: true,
    back:
        '<g transform="rotate(-30 62 46)"><path d="M42 48Q44 26 62 26T82 48z" fill="{5}" stroke="{5}" stroke-width="4" stroke-linejoin="round"/></g><g transform="rotate(30 138 46)"><path d="M118 48Q120 26 138 26T158 48z" fill="{5}" stroke="{5}" stroke-width="4" stroke-linejoin="round"/></g><path d="M84 40Q100 18 116 40" fill="none" stroke="{3}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>',
    front:
        '<circle cx="100" cy="92" r="48" fill="{3}"/><circle cx="100" cy="92" r="43" fill="#FBF7EE"/><path d="M100 54v6M62 92h5M138 92h-5" fill="none" stroke="{3}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  MonsterKind(
    top: 50,
    faceY: 98,
    peak: 34,
    profile: '44 52 51 60 51 130 51 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    isPlain: true,
    tones: 'F9F7F1 D3CEC2 FFFFFF 5A5566',
    front:
        '<path d="M50 148H150" fill="none" stroke="#C9C3B5" stroke-width="3" stroke-linecap="round" stroke-dasharray="5 7" stroke-linejoin="round"/>',
    crown:
        '<ellipse cx="0" cy="0" rx="53" ry="15" fill="#FFFFFF"/><ellipse cx="0" cy="0" rx="38" ry="10" fill="#E7E3D8"/><ellipse cx="0" cy="0" rx="28" ry="7.5" fill="#FFFFFF"/><ellipse cx="0" cy="0" rx="17" ry="5.5" fill="#A9835A"/><ellipse cx="0" cy="1" rx="12" ry="3.4" fill="#4A3A2C"/>',
  ),
  MonsterKind(
    top: 32,
    faceY: 102,
    peak: 26,
    profile: '13 35 24 60 37 100 46 140 53 170 62 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    isPlain: true,
    tones: 'F07A2E C4541A FFC49A 6B2404',
    front:
        '<rect x="20" y="58" width="160" height="14" rx="0" fill="#FBF7EE"/><rect x="20" y="142" width="160" height="18" rx="0" fill="#FBF7EE"/>',
  ),
  MonsterKind(
    top: 66,
    faceY: 98,
    peak: -7,
    profile: '52 67 57 76 56 112 54 160 54 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    head: MonsterHead.bare,
    isPlain: true,
    tones: '747D90 3E465A 8794B4 12151F',
    back:
        '<path d="M66 74L50 23" fill="none" stroke="#2B3142" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><path d="M134 74L150 23" fill="none" stroke="#2B3142" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="50" cy="22" r="5" fill="#5B6375"/><circle cx="150" cy="22" r="5" fill="#5B6375"/>',
    front:
        '<circle cx="78" cy="178" r="4" fill="#7ED07A"><animate attributeName="opacity" values="1;.35;1" dur="1.6s" begin="-0s" repeatCount="indefinite"/></circle><circle cx="92" cy="178" r="4" fill="#7ED07A"><animate attributeName="opacity" values="1;.35;1" dur="1.6s" begin="-0.5s" repeatCount="indefinite"/></circle><circle cx="106" cy="178" r="4" fill="#F9D94C"><animate attributeName="opacity" values="1;.35;1" dur="1.6s" begin="-0.9s" repeatCount="indefinite"/></circle><circle cx="120" cy="178" r="4" fill="#F2545B"/>',
  ),
  MonsterKind(
    top: 40,
    faceY: 98,
    peak: 34,
    profile: '43 41 53 51 53 100 53 160 53 230',
    neckY: 137,
    shoulderY: 148,
    hasFixedPeak: true,
    isPlain: true,
    tones: '3F57A6 2C3E7C A9B8E6 121C40',
    front:
        '<rect x="66" y="30" width="66" height="34" rx="3" fill="#C9D2DE"/><rect x="108" y="36" width="14" height="22" rx="2" fill="#3F4A63"/><rect x="60" y="150" width="80" height="60" rx="4" fill="#FBF7EE"/>',
    chestPrint:
        '<text x="100" y="170" font-size="12" fill="#4A4658">final_v9</text><path d="M70 180h60" fill="none" stroke="#C9C6DC" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
];

const _strap =
    '<path d="M50 80Q34 100 40 150L52 150z" fill="{1}" stroke="{1}" stroke-width="4" stroke-linejoin="round"/>';
