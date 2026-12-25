// the programmes on nu.edu.kz and in the registrar's timetable without the degree,
// with what a student may type instead of the name
const Map<String, List<String>> _majors = {
  'Anatomic Pathology': ['патологическая анатомия'],
  'Anesthesiology and Critical Care': ['анестезиология'],
  'Anthropology': ['антропология'],
  'Applied Artificial Intelligence and Data Science': ['maai', 'ии'],
  'Applied Mathematics': ['прикладная математика'],
  'Artificial Intelligence': ['ai', 'ии', 'искусственный интеллект'],
  'Biological Sciences': ['bbs', 'биология'],
  'Biomedical Engineering': ['bme', 'биомедицинская инженерия'],
  'Biomedical Sciences': ['биомедицина'],
  'Business Administration': ['bba', 'mba', 'emba', 'dba', 'бизнес'],
  'Chemical Engineering': ['химическая инженерия'],
  'Chemical and Materials Engineering': ['cme', 'химическая инженерия'],
  'Chemistry': ['химия'],
  'Civil Engineering': ['строительство', 'гражданская инженерия'],
  'Civil and Environmental Engineering': ['cee', 'гражданская инженерия'],
  'Computer Science': ['cs', 'компьютерные науки', 'информатика'],
  'Data Science': ['ds', 'данные', 'наука о данных'],
  'Economics': ['econ', 'экономика'],
  'Education': ['образование'],
  'Educational Leadership': ['образование'],
  'Electrical Engineering': ['ee', 'электротехника'],
  'Electrical and Computer Engineering': ['ece', 'электротехника'],
  'Endocrinology': ['эндокринология'],
  'Eurasian Business': ['bbaeabu', 'евразийский бизнес'],
  'Eurasian Studies': ['евразийские исследования'],
  'Family Medicine': ['семейная медицина'],
  'Finance': ['финансы'],
  'Foundation Year': ['nufyp', 'fyp', 'фаундейшн'],
  'Gastroenterology': ['гастроэнтерология'],
  'General Surgery': ['хирургия'],
  'Geology': ['геология'],
  'Geosciences': ['науки о земле'],
  'Global Affairs and Eurasian Studies': ['soas', 'международные отношения'],
  'Global Health': ['глобальное здоровье'],
  'Hematology': ['гематология'],
  'History': ['история'],
  'Interdisciplinary Artificial Intelligence': ['ai+x', 'ии'],
  'Internal Medicine': ['терапия', 'внутренние болезни'],
  'Life Sciences': ['науки о жизни'],
  'Linguistics and World Literature': ['wll', 'лингвистика', 'литература'],
  'Mathematics': ['математика'],
  'Mechanical Engineering': ['me', 'механика', 'машиностроение'],
  'Mechanical and Aerospace Engineering': ['mae', 'механика'],
  'Medical Oncology': ['онкология'],
  'Medical Sciences': ['медицинские науки'],
  'Medicine': ['md', 'ump', 'six-year', '6-year', 'медицина'],
  'Mining Engineering': ['горное дело'],
  'Mining and Minerals Engineering': ['горное дело'],
  'Molecular Medicine': ['молекулярная медицина'],
  'Multilingual Education': ['образование', 'многоязычное образование'],
  'Neurology': ['неврология'],
  'Nursing': ['сестринское дело'],
  'Obstetrics and Gynecology': ['акушерство', 'гинекология'],
  'Ophthalmology': ['офтальмология'],
  'Orthopaedics and Traumatology': ['ортопедия', 'травматология'],
  'Pediatric Surgery': ['детская хирургия'],
  'Pediatrics': ['педиатрия'],
  'Petroleum Engineering': ['pe', 'нефтяная инженерия'],
  'Physics': ['физика'],
  'Political Science and International Relations': [
    'psir',
    'ir',
    'политология',
    'международные отношения',
  ],
  'Psychiatry': ['психиатрия'],
  'Public Administration': ['mpa', 'государственное управление'],
  'Public Health': ['mph', 'общественное здоровье'],
  'Public Management': ['dpm', 'государственное управление'],
  'Public Policy': ['mpp', 'государственная политика'],
  'Radiology': ['радиология'],
  'Robotics': ['робототехника'],
  'Robotics Engineering': ['rob', 'робототехника'],
  'Sociology': ['социология'],
  'Undeclared': ['не выбрано'],
  'Urology': ['урология'],
};

final _space = RegExp(r'\s+');

String _plain(String text) =>
    text.trim().toLowerCase().replaceAll('ё', 'е').replaceAll(_space, ' ');

// the name as the university writes it, null when there is none like it
String? majorNamed(String text) {
  final wanted = _plain(text);
  for (final name in _majors.keys) {
    if (_plain(name) == wanted) return name;
  }
  return null;
}

// every one without a text, else the closest first
List<String> majorsLike(String text) {
  final wanted = _plain(text);
  if (wanted.isEmpty) return _majors.keys.toList();
  final ranked = <(int, String)>[
    for (final MapEntry(key: name, value: others) in _majors.entries)
      if (_distance(_plain(name), others, wanted) case final distance?)
        (distance, name),
  ];
  return [
    for (var distance = 0; distance <= 3; distance++)
      for (final (own, name) in ranked)
        if (own == distance) name,
  ];
}

int? _distance(String name, List<String> others, String wanted) {
  if (others.contains(wanted)) return 0;
  if (name.startsWith(wanted)) return 1;
  final words = name.split(' ');
  if (wanted.split(' ').every((part) => words.any((w) => w.startsWith(part)))) {
    return 2;
  }
  return others.any((other) => ' $other'.contains(' $wanted')) ? 3 : null;
}
