// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AppLocalizationsKk extends AppLocalizations {
  AppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get settingsTitle => 'Баптаулар';

  @override
  String get account => 'Аккаунт';

  @override
  String get profile => 'Профиль';

  @override
  String get appearance => 'Сыртқы түрі';

  @override
  String get system => 'Жүйелік';

  @override
  String get light => 'Ашық';

  @override
  String get dark => 'Түн';

  @override
  String get language => 'Тіл';

  @override
  String get english => 'Ағылшын';

  @override
  String get russian => 'Орыс';

  @override
  String get kazakh => 'Қазақ';

  @override
  String get accentColor => 'Акцент түсі';

  @override
  String get tabsTitle => 'Қойындылар';

  @override
  String get tabsHidden => 'Жасырын';

  @override
  String get tabHide => 'Жасыру';

  @override
  String get tabShow => 'Көрсету';

  @override
  String get avatarAnimations => 'Аватар анимациясы';

  @override
  String get iconInAccent => 'Белгіше қолданба түсінде';

  @override
  String get touchFeedbackTitle => 'Дыбыс пен діріл';

  @override
  String get touchSounds => 'Дыбыстар';

  @override
  String get touchVibration => 'Діріл';

  @override
  String get preview => 'Алдын ала қарау';

  @override
  String get customColor => 'Өз түсіңіз';

  @override
  String get hue => 'Түс реңі';

  @override
  String get saturation => 'Қанықтылық';

  @override
  String get presets => 'Пресеттер';

  @override
  String get defaultPreset => 'Әдепкі';

  @override
  String get rosePreset => 'Алқызыл';

  @override
  String get emeraldPreset => 'Изумруд';

  @override
  String get indigoPreset => 'Индиго';

  @override
  String get coralPreset => 'Коралл';

  @override
  String get tealPreset => 'Көкшіл';

  @override
  String get lettersOnly => 'Әріптер мен бос орындар';

  @override
  String get max16Symbols => 'Макс. 16 таңба';

  @override
  String get deletePreset => 'Пресетті жою';

  @override
  String get weekStartsOn => 'Апта басталуы';

  @override
  String get displayProgressBar => 'Прогресс жолағы';

  @override
  String get notificationsTitle => 'Хабарландырулар';

  @override
  String get notificationsSessions => 'Оқу сессиялары';

  @override
  String get notificationsGroups => 'Топтардан еске салулар';

  @override
  String get notificationsCampus => 'Кампус еске салулары';

  @override
  String get yes => 'Иә';

  @override
  String get no => 'Жоқ';

  @override
  String get exportToCalendar => 'Күнтізбеге экспорттау';

  @override
  String get allCourses => 'Барлық курстар';

  @override
  String get courseFallback => 'Курс';

  @override
  String get export => 'Экспорттау';

  @override
  String exportFailedMessage(String error) {
    return 'Экспорттау сәтсіз аяқталды: $error';
  }

  @override
  String sessionsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сессия табылды',
      zero: 'Сессия табылмады',
    );
    return '$_temp0';
  }

  @override
  String get fileSavedAt => 'Файл келесі жерде сақталды:';

  @override
  String get unknownPath => 'Белгісіз жол';

  @override
  String get deleteAccount => 'Есептік жазбаны жою';

  @override
  String get deleteAccountFinalTitle => 'Соңғы растау';

  @override
  String get deleteAccountPhrase => 'Есептік жазбамды шынымен жойғым келеді';

  @override
  String get deleteAccountPhraseHint => 'Жоғарыдағы тіркесті теріңіз';

  @override
  String get deleteAccountPhraseMismatch => 'Тіркес сәйкес келмейді';

  @override
  String get deleteAccountForever => 'Біржола жою';

  @override
  String get deletingAccount => 'Есептік жазба жойылуда...';

  @override
  String get deleteAccountWrongPassword => 'Құпиясөз қате. Қайталап көріңіз.';

  @override
  String get deleteAccountNetworkError => 'Байланыс жоқ. Қайталап көріңіз.';

  @override
  String get deleteAccountFailed =>
      'Аккаунтты жою мүмкін болмады. Қайталап көріңіз.';

  @override
  String get accountDeleted => 'Есептік жазба жойылды';

  @override
  String get pleaseSignInToViewAccount =>
      'Есептік жазбаңызды көру үшін кіріңіз.';

  @override
  String get signOut => 'Шығу';

  @override
  String get syncNow => 'Қазір синхрондау';

  @override
  String get home => 'Басты бет';

  @override
  String get statistics => 'Статистика';

  @override
  String get groups => 'Топтар';

  @override
  String get addCourse => 'Курсты қосу';

  @override
  String get addTime => 'Уақыт қосу';

  @override
  String get courseName => 'Курс атауы';

  @override
  String get required => 'Міндетті';

  @override
  String get color => 'Түс';

  @override
  String get save => 'Сақтау';

  @override
  String get cancel => 'Бас тарту';

  @override
  String get delete => 'Жою';

  @override
  String timeSavedMessage(String courseName) {
    return '\"$courseName\" үшін уақыт сақталды';
  }

  @override
  String get aiAnalysisComingSoon => 'Курс талдауы жақында пайда болады.';

  @override
  String get courseAnalysis => 'Курс талдауы';

  @override
  String get sixMonths => '6 ай';

  @override
  String get analysisUpdatesEveryPeriod =>
      'Талдау әр жаңа кезеңде жаңартылады.';

  @override
  String get analysisAlreadyGenerated =>
      'Бұл кезең үшін талдау бұрын жасалған.';

  @override
  String get daily => 'Күндік';

  @override
  String get weekly => 'Апталық';

  @override
  String get studyNothingYet => 'Әзірге ештеңе жоқ';

  @override
  String get chooseACourse => 'Курсты таңдаңыз';

  @override
  String get start => 'Бастау';

  @override
  String get stop => 'Тоқтату';

  @override
  String get reset => 'Қалпына\nкелтіру';

  @override
  String get ok => 'ОК';

  @override
  String anotherSessionRunning(String sessionType) {
    return 'Қазір $sessionType жүріп тұр';
  }

  @override
  String anotherSessionRunningOn(String sessionType, String courseName) {
    return 'Қазір $sessionType жүріп тұр: $courseName';
  }

  @override
  String get alreadyStudiedThisPeriod =>
      'Сіз бұл уақыт аралығында бұрыннан оқығансыз.';

  @override
  String get enterTimeFirst => 'Алдымен уақытты енгізіңіз';

  @override
  String get nothingToSave => 'Сақтайтын ештеңе жоқ';

  @override
  String get maxTimeCapped => 'Ең ұзақ сессия: 3 сағ';

  @override
  String get studiedLabel => 'Оқылды';

  @override
  String get timer => 'таймер';

  @override
  String get stopwatch => 'секундомер';

  @override
  String get pomodoro => 'помодоро';

  @override
  String get session => 'сеанс';

  @override
  String get editCourse => 'Курсты өңдеу';

  @override
  String get today => 'Бүгін';

  @override
  String get tomorrow => 'Ертең';

  @override
  String get upcomingTitle => 'Алдағы';

  @override
  String get edit => 'Өңдеу';

  @override
  String get timerTab => 'Таймер';

  @override
  String get stopwatchTab => 'Секундомер';

  @override
  String get pomodoroTab => 'Помодоро';

  @override
  String get sessionHours => 'сағат';

  @override
  String get sessionMinutes => 'минут';

  @override
  String get sessionSeconds => 'секунд';

  @override
  String sessionLeftOf(String duration) {
    return 'қалды, барлығы $duration';
  }

  @override
  String sessionSpent(String spent, String total) {
    return '$spent / $total';
  }

  @override
  String sessionClock(String name, String clock) {
    return '$name $clock';
  }

  @override
  String sessionClockLeft(String name, String clock) {
    return '$name, $clock қалды';
  }

  @override
  String get pomodoroReset => 'Тазарту';

  @override
  String get pomodoroResetDone => 'Помодоро тазартылды';

  @override
  String get unknownCourse => 'Белгісіз курс';

  @override
  String get maxTime => '3 сағатқа дейін';

  @override
  String completedPomodoros(int completed) {
    return '4 раундтан $completed аяқталды';
  }

  @override
  String get work => 'Жұмыс';

  @override
  String get shortBreak => 'Қысқа үзіліс';

  @override
  String get longBreak => 'Ұзын үзіліс';

  @override
  String get paused => 'кідіртілді';

  @override
  String get resume => 'Жалғастыру';

  @override
  String get pause => 'Кідірту';

  @override
  String get skipBreak => 'Үзілісті өткізіп жіберу';

  @override
  String get exitAnyway => 'Қалай болғанда да шығу';

  @override
  String get tip => 'Кеңес';

  @override
  String get nextDay => 'Келесі күн';

  @override
  String get history => 'Тарих';

  @override
  String get week => 'Апта';

  @override
  String get month => 'Ай';

  @override
  String get year => 'Жыл';

  @override
  String get previousWeek => 'Алдыңғы апта';

  @override
  String get previousMonth => 'Алдыңғы ай';

  @override
  String get previousYear => 'Алдыңғы жыл';

  @override
  String get nextWeek => 'Келесі апта';

  @override
  String get nextMonth => 'Келесі ай';

  @override
  String get nextYear => 'Келесі жыл';

  @override
  String get hours => 'Сағат';

  @override
  String get minutes => 'Минут';

  @override
  String totalThisPeriod(String period) {
    return 'Осы $period ішінде барлығы';
  }

  @override
  String get targetPerDay => 'Күніне';

  @override
  String semester(int weeks) {
    return 'Семестр, $weeks апта';
  }

  @override
  String get createGroup => 'Топ құру';

  @override
  String get createGroupTitle => 'Топ құру';

  @override
  String get createGroupFailed =>
      'Топты құру мүмкін болмады. Қайталап көріңіз.';

  @override
  String get joinGroup => 'Топқа қосылу';

  @override
  String get groupName => 'Топ атауы';

  @override
  String get groupNameRequired => 'Топ атауын енгізіңіз';

  @override
  String get description => 'Сипаттама';

  @override
  String get privacy => 'Құпиялылық';

  @override
  String get public => 'Ашық';

  @override
  String get private => 'Жабық';

  @override
  String get members => 'Қатысушылар';

  @override
  String get leaveGroup => 'Топтан шығу';

  @override
  String get deleteGroup => 'Топты жою';

  @override
  String get groupSettings => 'Топ баптаулары';

  @override
  String groupRange(String start, String end) {
    return '$start мен $end аралығы';
  }

  @override
  String groupPlace(int place) {
    return '$place-орын';
  }

  @override
  String get groupStudyingNow => 'қазір оқып жатыр';

  @override
  String get groupCopyCode => 'Көшіру';

  @override
  String get groupCodeCopied => 'Көшірілді';

  @override
  String get groupNudgeTooSoon =>
      'Бұл қатысушыны түртіп қойдыңыз. Кейінірек қайталап көріңіз.';

  @override
  String get noGroupsYet => 'Сіз әлі бірде-бір топқа кірмедіңіз';

  @override
  String get noSearchResults => 'Топтар табылмады';

  @override
  String get publicGroupsEmpty => 'Әзірге ашық топ жоқ';

  @override
  String get groupsLoadError => 'Топтарды жүктеу мүмкін болмады.';

  @override
  String get createOrJoinPrompt =>
      'Жаңа топ құрыңыз немесе бар топқа қосылып, басқалармен бірлесе жұмыс істеңіз';

  @override
  String get signInPrompt => 'Топтарды көру үшін кіріңіз.';

  @override
  String get findPublicGroupHint => 'Топты табу';

  @override
  String get joinedSuccessfully => 'Сіз топқа қосылдыңыз';

  @override
  String get joinLimitReached =>
      'Күніне 10 топқа дейін қосылуға болады. Ертең қайталап көріңіз.';

  @override
  String get joinError => 'Топқа қосылу мүмкін болмады. Қайталап көріңіз.';

  @override
  String membersCount(int count) {
    return '$count қатысушы';
  }

  @override
  String get unableToLoadGroup => 'Топ деректерін жүктеу мүмкін болмады';

  @override
  String get retry => 'Қайталау';

  @override
  String get groupNotFound => 'Топ табылмады немесе жойылды.';

  @override
  String get signInToManage => 'Бұл топты басқару үшін жүйеге кіру керек.';

  @override
  String get noLongerMember => 'Сіз бұл топтың мүшесі емессіз.';

  @override
  String get groupNameHint => 'Топ атауын енгізіңіз';

  @override
  String get visibility => 'Көрінуі';

  @override
  String get descriptionHint => 'Тобыңызды бірнеше сөзбен сипаттаңыз';

  @override
  String get saving => 'Сақталуда...';

  @override
  String get saveChanges => 'Өзгерістерді сақтау';

  @override
  String get membersTitle => 'Қатысушылар';

  @override
  String get unableToLoadMembers => 'Қатысушылар тізімін жүктеу мүмкін болмады';

  @override
  String get noMembersYetLabel => 'Әлі қатысушы жоқ.';

  @override
  String get youAdmin => 'Сіз (админ)';

  @override
  String get youMember => 'Сіз';

  @override
  String get youOwner => 'Сіз (иесі)';

  @override
  String get removeMemberTitle => 'Қатысушыны жою керек пе?';

  @override
  String get removeMemberMessage =>
      'Осы қатысушыны топтан жою керек пе? Ол бірден қолжетімділіктен айырылады.';

  @override
  String get removeMemberAction => 'Жою';

  @override
  String get memberRemoved => 'Қатысушы жойылды';

  @override
  String get groupUpdated => 'Топ жаңартылды';

  @override
  String get failedToUpdateGroup =>
      'Топты жаңарту мүмкін болмады. Қайталап көріңіз.';

  @override
  String get failedToDeleteGroup =>
      'Топты жою мүмкін болмады. Қайталап көріңіз.';

  @override
  String get failedToLeaveGroup =>
      'Топтан шығу мүмкін болмады. Қайталап көріңіз.';

  @override
  String get failedToRemoveMember =>
      'Қатысушыны жою мүмкін болмады. Қайталап көріңіз.';

  @override
  String get dailyGoal => 'Күндік';

  @override
  String get errorLoadingLeaderboard =>
      'Көшбасшылар тақтасын жүктеу мүмкін болмады.';

  @override
  String get hideFromLeaderboard => 'Көшбасшылар тақтасынан жасыру';

  @override
  String get noDataAvailable => 'Бұл кезеңге дерек жоқ';

  @override
  String get groupLeaderboard => 'Көшбасшылар тақтасы';

  @override
  String get sunday => 'Жексенбі';

  @override
  String get monday => 'Дүйсенбі';

  @override
  String get tuesday => 'Сейсенбі';

  @override
  String get wednesday => 'Сәрсенбі';

  @override
  String get thursday => 'Бейсенбі';

  @override
  String get friday => 'Жұма';

  @override
  String get saturday => 'Сенбі';

  @override
  String get may => 'Мамыр';

  @override
  String get june => 'Маусым';

  @override
  String get august => 'Тамыз';

  @override
  String get total => 'Барлығы';

  @override
  String get groupSummary => 'Топ қорытындысы';

  @override
  String get average => 'Орташа';

  @override
  String get leader => 'Көшбасшы';

  @override
  String get lowest => 'Ең төмен';

  @override
  String get vsAverage => 'орташамен салыстырғанда';

  @override
  String get studyTimeComparison => 'Оқу уақытының салыстыруы';

  @override
  String get performanceVsGroup => 'Топқа қатысты көрсеткіш';

  @override
  String get ofAverage => 'орташаның';

  @override
  String get studyTimeByDay => 'Күндер бойынша оқу уақыты';

  @override
  String get bestDay => 'Ең жақсы күн';

  @override
  String get avgDay => 'Күніне орташа';

  @override
  String get member => 'Қатысушы';

  @override
  String get todayDataTable => 'Бүгін';

  @override
  String get monthDataTable => 'Ай';

  @override
  String get hour => 'сағат';

  @override
  String get minute => 'минут';

  @override
  String get second => 'секунд';

  @override
  String get via => 'арқылы';

  @override
  String get startTime => 'Бастау';

  @override
  String get endTime => 'Аяқтау';

  @override
  String get duration => 'Ұзақтығы';

  @override
  String get overThis => 'осы';

  @override
  String get credits => 'Кредит';

  @override
  String get deleteSession => 'Сеансты жою керек пе?';

  @override
  String get deleteSessionMessage =>
      'Бұл сеансты тарих пен статистикадан алып тастайды.';

  @override
  String get sessionDeleted => 'Сеанс жойылды';

  @override
  String get leaveGroupTitle => 'Топтан шығасыз ба?';

  @override
  String get leave => 'Шығу';

  @override
  String get deleteGroupTitle => 'Топты жою керек пе?';

  @override
  String get deleteGroupMessage =>
      'Бұл топты барлық мүшелер үшін біржола жояды.';

  @override
  String get manageGroup => 'Топты басқару';

  @override
  String get admin => 'Админ';

  @override
  String get removeMember => 'Қатысушыны жою';

  @override
  String get makeAdmin => 'Әкімші ету';

  @override
  String get removeAdmin => 'Әкімшіден алу';

  @override
  String get groupAdminsEdit => 'Админдер топты өзгерте алады';

  @override
  String get groupMembersInvite => 'Қатысушылар шақыра алады';

  @override
  String get groupNudges => 'Түртулер';

  @override
  String get groupNudgesOff => 'Бұл топта түртулер өшірулі.';

  @override
  String get makeOwner => 'Топ иесі ету';

  @override
  String get makeOwnerTitle => 'Топ иесі ету керек пе?';

  @override
  String get makeOwnerMessage => 'Сіз топта админ болып қаласыз.';

  @override
  String get ownerChanged => 'Топтың жаңа иесі бар';

  @override
  String get failedToMakeOwner =>
      'Топ иесін ауыстыру мүмкін болмады. Қайталап көріңіз.';

  @override
  String get leaveOwnGroupMessage =>
      'Топ иесі басқа админ немесе қатысушы болады.';

  @override
  String get owner => 'Иесі';

  @override
  String get memberPromoted => 'Қатысушы әкімші болып тағайындалды';

  @override
  String get adminDemoted => 'Әкімші қатысушы деңгейіне түсірілді';

  @override
  String get failedToPromote => 'Әкімші етіп тағайындау мүмкін болмады';

  @override
  String get failedToDemote => 'Әкімші деңгейін түсіру мүмкін болмады';

  @override
  String timeAddedToCourse(String courseName) {
    return 'Уақыт $courseName курсына қосылды';
  }

  @override
  String get currentDay => 'Бүгін';

  @override
  String get dayGoalLabel => 'Күндік';

  @override
  String get weekGoalLabel => 'Апталық';

  @override
  String get off => 'Өшірулі';

  @override
  String get customPhotosUnavailable =>
      'Пайдаланушы фотолары уақытша қолжетімсіз.';

  @override
  String get unableToPickImage => 'Сол суретті таңдау мүмкін болмады.';

  @override
  String get couldNotSaveProfile =>
      'Профильді сақтау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get nameHint => 'Аты';

  @override
  String get nameRequired => 'Аты міндетті';

  @override
  String get majorHint => 'Мамандығы';

  @override
  String get majorRequired => 'Мамандық міндетті';

  @override
  String get contactHint => 'Телефон немесе Telegram';

  @override
  String get personalGoalHint => 'Жеке мақсат';

  @override
  String get photoLibraryUnavailable => 'Фотокітапхана қолжетімсіз';

  @override
  String get saved => 'Сақталды';

  @override
  String get done => 'Дайын';

  @override
  String get leavePomodoroTitle => 'Помодородан шығу керек пе?';

  @override
  String get leavePomodoroMessage =>
      'Раундтар басынан басталады. Уақыт сақталады.';

  @override
  String get addCourseFirst => 'Алдымен курс қосыңыз';

  @override
  String get signIn => 'Кіру';

  @override
  String get register => 'Тіркелу';

  @override
  String get loginSubtitle => 'Сізді сағындық';

  @override
  String get registerSubtitle => '<3';

  @override
  String get emailAddress => 'Эл. пошта';

  @override
  String get password => 'Құпиясөз';

  @override
  String get displayName => 'Көрсетілетін ат';

  @override
  String get createAccount => 'Есептік жазба жасау';

  @override
  String get authNameStep => 'Атыңыз кім';

  @override
  String get authEmailStep => 'Поштаңыз';

  @override
  String get authPasswordStep => 'Құпиясөз ойлаңыз';

  @override
  String get authNext => 'Келесі';

  @override
  String get afterCreatingAccount =>
      'Есептік жазба жасағаннан кейін қолданбаны пайдалану үшін эл. поштаны растау қажет болады.';

  @override
  String get signedInSuccessfully => 'Сәтті кірдіңіз';

  @override
  String get enterEmail => 'Эл. поштаңызды енгізіңіз.';

  @override
  String get invalidEmail => 'Дұрыс эл. пошта мекенжайын енгізіңіз.';

  @override
  String get enterPassword => 'Құпиясөзді енгізіңіз.';

  @override
  String get displayNameLength =>
      'Көрсетілетін ат кемінде 2 таңба болуы керек.';

  @override
  String get passwordLength => 'Құпиясөз кемінде 8 таңба болуы керек.';

  @override
  String get passwordInvalidChars =>
      'Тек A–Z, a–z, 0–9 және рұқсат етілген белгілерге қолдау көрсетіледі.';

  @override
  String get displayNameInvalidChars =>
      'Көрсетілетін ат тек әріптерден, сандардан, дефис пен апострофтан тұруы мүмкін.';

  @override
  String get min8Chars => 'Кемінде 8 таңба.';

  @override
  String get loadingProfile => 'Профиль жүктелуде';

  @override
  String get loggingOut => 'Аккаунттан шығу...';

  @override
  String get forgotPassword => 'Құпиясөзді ұмыттыңыз ба?';

  @override
  String get resetPasswordTitle => 'Құпиясөзді қалпына келтіру';

  @override
  String get resetPasswordSubtitle =>
      'Поштаңызды енгізіңіз. 6 таңбалы код жібереміз.';

  @override
  String get backToSignIn => 'Кіру бетіне оралу';

  @override
  String get invalidEmailFormat => 'Дұрыс email енгізіңіз.';

  @override
  String get failedToPrepareData => 'Деректерді дайындау мүмкін болмады.';

  @override
  String get skip => 'Өткізіп жіберу';

  @override
  String nudgeWaitMinutes(int minutes) {
    return 'Қайта түртпес бұрын $minutes минут күте тұрыңыз.';
  }

  @override
  String nudgeWaitSeconds(int seconds) {
    return 'Қайта түртпес бұрын $seconds секунд күте тұрыңыз.';
  }

  @override
  String get memberCannotReceiveNudges =>
      'Бұл мүше әлі түртпелерді ала алмайды.';

  @override
  String get cannotNudgeSelf => 'Өзіңізді түртпелей алмайсыз.';

  @override
  String get userProhibitedNudge =>
      'Бұл пайдаланушы түртпелерді өшіріп тастаған.';

  @override
  String get habitsNavLabel => 'Әдеттер';

  @override
  String get habitsAddHabit => 'Әдет қосу';

  @override
  String get habitRequirementMarkDone => 'Орындалды деп белгілеу';

  @override
  String get habitFrequencyEveryDay => 'Күн сайын';

  @override
  String get habitLogSetTotal => 'Барлығын орнату';

  @override
  String get habitLogAddMore => 'Қосу';

  @override
  String get habitUpdateProgress => 'Прогресті жаңарту';

  @override
  String habitProgressLabel(String date) {
    return 'Прогресс, $date';
  }

  @override
  String habitLogSettingTotal(String total) {
    return '$total ретінде орнату';
  }

  @override
  String habitLogAdding(String value, String existing) {
    return '$value мәнін $existing үстіне қосу';
  }

  @override
  String get habitCreateTitle => 'Жаңа әдет құру';

  @override
  String get habitTrackingTitle => 'Қалай белгілеу';

  @override
  String get habitExplainHabit => 'Әдетті сипаттаңыз';

  @override
  String get habitNameLabel => 'Әдет атауы';

  @override
  String get habitCategoryLabel => 'Санат';

  @override
  String get habitCategoryNew => 'Жаңа санат';

  @override
  String get habitCategoryNameLabel => 'Санат атауы';

  @override
  String get habitCategoryDeleteTitle => 'Санатты жою';

  @override
  String habitCategoryDeleteMessage(String name) {
    return '\"$name\" жойылсын ба? Бұны қайтару мүмкін емес.';
  }

  @override
  String get habitCategoryCreateAction => 'Өзгеше жасау';

  @override
  String get habitBack => 'Артқа';

  @override
  String get habitNext => 'Әрі қарай';

  @override
  String get habitYesNo => 'Орындалды не жоқ';

  @override
  String get habitNumeric => 'Саны';

  @override
  String get habitTime => 'Уақыт';

  @override
  String get habitComparatorAtLeast => 'Кемінде';

  @override
  String get habitComparatorLessThan => 'Ең көбі';

  @override
  String get habitComparatorExactly => 'Дәл';

  @override
  String get habitValueLabel => 'Қанша';

  @override
  String get habitUnitLabel => 'Бірлік';

  @override
  String get habitUnitHint => 'Бірлік, мысалы бет';

  @override
  String get habitPerDay => 'күніне';

  @override
  String get habitFrequencySpecificTitle => 'Нақты күндер';

  @override
  String get habitFrequencyDailyDescription =>
      'Әдетті күн сайын үзіліссіз орындаңыз.';

  @override
  String get habitFrequencySpecificDescription =>
      'Апта күндерін немесе нақты күндерді таңдаңыз.';

  @override
  String get habitFrequencyPeriodWeekLabel => 'Апта';

  @override
  String get habitFrequencyPeriodMonthLabel => 'Ай';

  @override
  String get habitFrequencyPeriodYearLabel => 'Жыл';

  @override
  String get habitFrequencyTimesPerPeriodTitle => 'Кезең ішінде';

  @override
  String get habitFrequencyTimesPerPeriodDescription =>
      'Апта, ай немесе жыл ішінде қанша күн орындау керегін қойыңыз.';

  @override
  String get habitSchedulingTitle => 'Кесте';

  @override
  String get habitStartDateLabel => 'Басталу күні';

  @override
  String get habitEndDateLabel => 'Аяқталу күні';

  @override
  String get habitNoEndDate => 'Аяқтау күні жоқ';

  @override
  String get habitCreateAction => 'Әдетті құру';

  @override
  String get habitAddDateAction => 'Күн қосу';

  @override
  String get habitFromTomorrow =>
      'Бүгін белгіленіп қойған, өзгеріс ертең басталады';

  @override
  String get habitFrequencySectionTitle => 'Жиілік';

  @override
  String get habitSelectDatePlaceholder => 'Таңдау';

  @override
  String get habitEditTitle => 'Әдетті өңдеу';

  @override
  String get habitConnectCourse => 'Курсты байланыстыру';

  @override
  String get habitArchivedLabel => 'Архивте';

  @override
  String get connectionsTabLabel => 'Адамдар';

  @override
  String get addPersonTitle => 'Адам қосу';

  @override
  String get editPersonTitle => 'Өңдеу';

  @override
  String get personNameLabel => 'Аты';

  @override
  String get personNameHint => 'Толық атын енгізіңіз';

  @override
  String get groupsLabel => 'Топтар';

  @override
  String get tagsLabel => 'Тегтер';

  @override
  String get phoneLabel => 'Телефон';

  @override
  String get emailLabel => 'Email';

  @override
  String get notesLabel => 'Жазбалар';

  @override
  String get lastContactedLabel => 'Соңғы байланыс';

  @override
  String get remindMeLabel => 'Хабарласуды еске салу';

  @override
  String get manageGroupsTitle => 'Топтарды басқару';

  @override
  String get interactionLogTitle => 'Қарым-қатынас журналы';

  @override
  String get markContactedToday => 'Бүгін хабарласты деп белгілеу';

  @override
  String get noConnectionsPlaceholder => 'Әзірге адамдар жоқ';

  @override
  String get searchConnectionsHint => 'Адамдарды іздеу...';

  @override
  String get filterAll => 'Барлығы';

  @override
  String get sortByRecent => 'Соңғы';

  @override
  String get sortByName => 'Аты';

  @override
  String get sortByPriority => 'Басымдық';

  @override
  String get deleteContactTitle => 'Контактіні жою керек пе?';

  @override
  String deleteContactMessage(String name) {
    return '\"$name\" жойылсын ба?';
  }

  @override
  String get deleteConnectionGroupTitle => 'Топты жою керек пе?';

  @override
  String deleteConnectionGroupMessage(String name) {
    return 'Бұл \"$name\" тобын барлық контактілерден өшіреді. Қайтару мүмкін емес.';
  }

  @override
  String get renameGroup => 'Атын өзгерту';

  @override
  String get newGroup => 'Жаңа топ';

  @override
  String get editGroup => 'Топты өңдеу';

  @override
  String get groupNameLabel => 'Топ атауы';

  @override
  String get noInteractionsYet => 'Қарым-қатынас әлі жоқ';

  @override
  String get addInteractionHint => 'Не туралы сөйлестіңіздер?';

  @override
  String get habitsCalendarTitle => 'Календарь';

  @override
  String get habitCategoryStudy => 'Оқу';

  @override
  String get habitCategorySports => 'Спорт';

  @override
  String get habitCategoryQuitBadHabit => 'Жаман әдеттен бас тарту';

  @override
  String get habitCategoryHome => 'Үй';

  @override
  String get habitCategoryHealth => 'Денсаулық';

  @override
  String get habitCategoryWork => 'Жұмыс';

  @override
  String get shareFile => 'Файлды бөлісу';

  @override
  String get exportSuccess => 'Экспорт сәтті';

  @override
  String get exportSuccessMessage => 'Файл сәтті сақталды';

  @override
  String get openFile => 'Файлды ашу';

  @override
  String get close => 'Жабу';

  @override
  String get interactionCalendarTitle => 'Қарым-қатынас күнтізбесі';

  @override
  String get signInToViewConnections => 'Адамдарыңызды көру үшін кіріңіз.';

  @override
  String get personNotFound => 'Адам табылмады';

  @override
  String errorSaving(String error) {
    return 'Сақтау қатесі: $error';
  }

  @override
  String get add => 'Қосу';

  @override
  String get habitWeekNext => 'Келесі апта';

  @override
  String get habitWeekLast => 'Өткен апта';

  @override
  String get habitCategoryTaken => 'Мұндай санат бар';

  @override
  String get habitNothingDue => 'Ештеңе жоқ';

  @override
  String get habitReorder => 'Әдеттердің ретін өзгерту';

  @override
  String get habitRestore => 'Қайтару';

  @override
  String habitRestoreNamed(String name) {
    return '«$name» әдетін қайтару';
  }

  @override
  String habitDeleteNamed(String name) {
    return '«$name» әдетін жою';
  }

  @override
  String habitDeleteNamedTitle(String name) {
    return '«$name» жойылсын ба?';
  }

  @override
  String get habitDeleteBody => 'Тарихы да жойылады.';

  @override
  String habitAddedFirstOn(String date) {
    return 'Қосылды, алғашқы күні $date';
  }

  @override
  String get habitAddedNoDays => 'Қосылды, бірақ алда күні жоқ';

  @override
  String habitLimit(int count) {
    return 'Ең көбі $count әдет жүргізуге болады';
  }

  @override
  String habitAmountOf(String done, String target) {
    return '$target ішінен $done';
  }

  @override
  String habitOfTarget(String target) {
    return 'мақсат: $target';
  }

  @override
  String get habitStateDone => 'Орындалды';

  @override
  String get habitStateNotDone => 'Орындалмады';

  @override
  String get habitStateTodo => 'Күтуде';

  @override
  String get habitStateRest => 'Демалыс';

  @override
  String get habitStateToday => 'бүгін';

  @override
  String habitDateRange(String start, String end) {
    return '$start мен $end аралығы';
  }

  @override
  String habitTodayNamed(String day) {
    return 'Бүгін, $day';
  }

  @override
  String habitMarkNamed(String name) {
    return '«$name» орындалды деп белгілеу';
  }

  @override
  String habitUnmarkNamed(String name) {
    return '«$name» белгісін алу';
  }

  @override
  String habitLogNamed(String name) {
    return '«$name» бойынша жазу';
  }

  @override
  String habitLessNamed(String amount) {
    return 'Азайту: $amount';
  }

  @override
  String habitMoreNamed(String amount) {
    return 'Қосу: $amount';
  }

  @override
  String habitCycle(int work, int rest) {
    return '$work күн жұмыс, $rest күн демалыс';
  }

  @override
  String habitMonthDays(int count, String days) {
    return 'Ай сайын $days күні';
  }

  @override
  String habitMonthDayCount(int count) {
    return 'Айына $count күн';
  }

  @override
  String habitYearDayCount(int count) {
    return 'Жылына $count күн';
  }

  @override
  String habitTimesAWeek(int count) {
    return 'Аптасына $count рет';
  }

  @override
  String habitTimesAMonth(int count) {
    return 'Айына $count рет';
  }

  @override
  String habitTimesAYear(int count) {
    return 'Жылына $count рет';
  }

  @override
  String get habitTimesPerWeek => 'рет аптасына';

  @override
  String get habitTimesPerMonth => 'рет айына';

  @override
  String get habitTimesPerYear => 'рет жылына';

  @override
  String get habitAWeek => 'аптасына';

  @override
  String get habitAMonth => 'айына';

  @override
  String get habitAYear => 'жылына';

  @override
  String get habitNoDays => 'Күндер таңдалмаған';

  @override
  String habitSeconds(int count) {
    return '$count с';
  }

  @override
  String habitMoreUnit(String unit) {
    return 'Көбейту: $unit';
  }

  @override
  String habitFewerUnit(String unit) {
    return 'Азайту: $unit';
  }

  @override
  String habitDayOfMonth(int day) {
    return '$day күні';
  }

  @override
  String habitRemoveDate(String date) {
    return '$date күнін алып тастау';
  }

  @override
  String get habitRemoveEndDate => 'Аяқталу күнін алып тастау';

  @override
  String get habitPreviousMonth => 'Алдыңғы ай';

  @override
  String get habitNextMonth => 'Келесі ай';

  @override
  String habitColorNumber(int index) {
    return '$index-түс';
  }

  @override
  String habitIconNumber(int index) {
    return '$index-белгіше';
  }

  @override
  String get copiedToClipboard => 'Алмасу буферіне көшірілді';

  @override
  String get sessionNotificationTitle => 'Сессия туралы еске салу';

  @override
  String sessionNotificationBody(String name) {
    return '$name сессиясының уақыты келді.';
  }

  @override
  String get memberFallbackName => 'Мүше';

  @override
  String get sessionNotificationAction => 'Сессияны бастау';

  @override
  String get updateRequiredTitle => 'NUmer қолданбасын жаңартыңыз';

  @override
  String get updateRequiredBody =>
      'Бұл нұсқаға енді қолдау көрсетілмейді. Жалғастыру үшін соңғы нұсқаны орнатыңыз.';

  @override
  String get updateRequiredAction => 'Жаңарту';

  @override
  String get codeScreenTitle => 'Кодты енгізіңіз';

  @override
  String codeScreenSubtitle(String email) {
    return '$email мекенжайына 6 таңбалы код жібердік';
  }

  @override
  String get codeFieldLabel => '6 таңбалы код';

  @override
  String get verifyCodeButton => 'Растау';

  @override
  String get resendCode => 'Қайта жіберу';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds с кейін қайта жіберу';
  }

  @override
  String get newCodeSent => 'Жаңа код жіберілді.';

  @override
  String codeInvalid(int count) {
    return 'Код қате. $count мүмкіндік қалды.';
  }

  @override
  String get codeInvalidOrExpired =>
      'Код қате немесе мерзімі өткен. Жаңасын сұраңыз.';

  @override
  String get codeExpired => 'Кодтың мерзімі өтті. Жаңасын сұраңыз.';

  @override
  String get codeTooManyAttempts => 'Қате әрекет тым көп. Жаңа код сұраңыз.';

  @override
  String codeRateLimited(int seconds) {
    return 'Сұраныс тым көп. $seconds с кейін қайталаңыз.';
  }

  @override
  String get codeDeliveryFailed =>
      'Хатты жіберу мүмкін болмады. Қайталап көріңіз.';

  @override
  String get codeCheckFailed =>
      'Кодты тексеру мүмкін болмады. Қайталап көріңіз.';

  @override
  String get codeOffline => 'Байланыс жоқ. Желіні тексеріп, қайталаңыз.';

  @override
  String get emailVerifiedMessage => 'Пошта расталды.';

  @override
  String get sendResetCode => 'Код жіберу';

  @override
  String resetCodeSentGeneric(String email) {
    return '$email мекенжайымен аккаунт бар болса, код жіберіледі.';
  }

  @override
  String get newPasswordTitle => 'Жаңа құпиясөз орнатыңыз';

  @override
  String get newPasswordLabel => 'Жаңа құпиясөз';

  @override
  String get confirmPasswordLabel => 'Құпиясөзді қайталаңыз';

  @override
  String get passwordsDontMatch => 'Құпиясөздер сәйкес келмейді.';

  @override
  String get savePasswordButton => 'Құпиясөзді сақтау';

  @override
  String get passwordResetSuccess =>
      'Құпиясөз өзгертілді. Жаңа құпиясөзбен кіріңіз.';

  @override
  String get passwordResetUnconfirmed =>
      'Жаңа құпиясөзбен кіріңіз. Кіре алмасаңыз, оны қайта қалпына келтіріңіз.';

  @override
  String get resetSessionExpired =>
      'Қалпына келтіру уақыты өтті. Қайта бастаңыз.';

  @override
  String get resetStartOver => 'Қайта бастау';

  @override
  String get resetRequestFailed =>
      'Сұранысты жіберу мүмкін болмады. Қайталап көріңіз.';

  @override
  String get passwordSaveFailed =>
      'Құпиясөзді сақтау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get loadingHint => 'Жүктелуде';

  @override
  String get focusDone => 'Дайын';

  @override
  String get emailInUseHint =>
      'Бұл поштамен аккаунт бар. Кіріңіз немесе құпиясөзді қалпына келтіріңіз.';

  @override
  String get authWrongCredentials =>
      'Пошта немесе құпиясөз қате. Қайталап көріңіз.';

  @override
  String get authAccountDisabled =>
      'Бұл аккаунт өшірілген. Басқа аккаунтпен кіріңіз.';

  @override
  String get authTooManyAttempts =>
      'Әрекет тым көп. Біраз күтіп, қайталап көріңіз.';

  @override
  String get authSignInFailed => 'Кіру мүмкін болмады. Қайталап көріңіз.';

  @override
  String get authAccountCreationFailed =>
      'Аккаунт жасау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get authNotSignedIn =>
      'Аккаунттан шығып кеттіңіз. Кіріп, қайталап көріңіз.';

  @override
  String get authEmailNotVerified =>
      'Пошта әлі расталмаған. Жіберілген кодты енгізіңіз.';

  @override
  String get authVerificationCheckFailed =>
      'Растауды тексеру мүмкін болмады. Қайталап көріңіз.';

  @override
  String get authDataDownloadFailed =>
      'Деректеріңізді жүктеу мүмкін болмады. Байланысты тексеріп, қайталап көріңіз.';

  @override
  String get loadingProfileFailed => 'Профильді жүктеу мүмкін болмады.';

  @override
  String get authSignedOutElsewhere =>
      'Аккаунтқа басқа құрылғыдан кіргендіктен, бұл құрылғыдан шықтыңыз.';

  @override
  String get authSessionExpired => 'Кіру мерзімі өтті. Қайта кіріңіз.';

  @override
  String get notificationsAskTitle => 'Хабарландыруларды қосу керек пе?';

  @override
  String get notificationsAskBody =>
      'NUmer жазылып жатқан оқу сессиясын, брондаулар мен іс-шараларды және топтардан еске салуларды көрсетеді.';

  @override
  String get notificationsAskConfirm => 'Қосу';

  @override
  String get completeProfileTitle => 'Профильді толтырыңыз';

  @override
  String get completeSetupButton => 'Баптауды аяқтау';

  @override
  String get nudgeNotificationTitle => 'Ескерту';

  @override
  String get navStudy => 'Оқу';

  @override
  String get studyCoursesTitle => 'Курстар';

  @override
  String get studyNoSessions => 'Әзірге сессия жоқ';

  @override
  String courseDeleteTitle(String name) {
    return '$name жойылсын ба?';
  }

  @override
  String get courseDeleteBody =>
      'Бағалары, сессиялары мен уақыты бірге жойылады.';

  @override
  String get goalWeeklyTitle => 'Апталық мақсат';

  @override
  String goalWeekSoFar(String time) {
    return 'Осы аптада $time';
  }

  @override
  String get sessionDeleteAction => 'Сессияны жою';

  @override
  String statsUpNow(String period, String time) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Бір апта бұрынғыдан $time артық',
      'month': 'Бір ай бұрынғыдан $time артық',
      'other': 'Бір жыл бұрынғыдан $time артық',
    });
    return '$_temp0';
  }

  @override
  String statsDownNow(String period, String time) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Бір апта бұрынғыдан $time кем',
      'month': 'Бір ай бұрынғыдан $time кем',
      'other': 'Бір жыл бұрынғыдан $time кем',
    });
    return '$_temp0';
  }

  @override
  String statsUpPast(String period, String time) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Алдыңғы аптадан $time артық',
      'month': 'Алдыңғы айдан $time артық',
      'other': 'Алдыңғы жылдан $time артық',
    });
    return '$_temp0';
  }

  @override
  String statsDownPast(String period, String time) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Алдыңғы аптадан $time кем',
      'month': 'Алдыңғы айдан $time кем',
      'other': 'Алдыңғы жылдан $time кем',
    });
    return '$_temp0';
  }

  @override
  String statsSame(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Алдыңғы аптамен бірдей',
      'month': 'Алдыңғы аймен бірдей',
      'other': 'Алдыңғы жылмен бірдей',
    });
    return '$_temp0';
  }

  @override
  String get navCampus => 'Кампус';

  @override
  String get settingsTooltip => 'Баптаулар';

  @override
  String get privacyPolicy => 'Құпиялық саясаты';

  @override
  String get contactSupport => 'Қолдау қызметіне жазу';

  @override
  String get appVersion => 'Нұсқа';

  @override
  String get clavisTabLabel => 'Фортепиано';

  @override
  String get campusSoon => 'Жақында';

  @override
  String get campusSearchHint => 'Іздеу';

  @override
  String get campusNoMatch => 'Ештеңе табылмады.';

  @override
  String get campusClearSearch => 'Тазалау';

  @override
  String get homeOffline => 'Байланыс жоқ. Өзгерістер құрылғыда сақталды.';

  @override
  String homeDayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'күн қатарынан',
    );
    return '$_temp0';
  }

  @override
  String get homeEdit => 'Бастыны өзгерту';

  @override
  String get homeAddWidget => 'Виджет қосу';

  @override
  String get homeNoWidgets => 'Бастыда виджет жоқ.';

  @override
  String get homeOnHome => 'Бастыда';

  @override
  String get homeSizeSmall => 'Шағын';

  @override
  String get homeSizeMedium => 'Орташа';

  @override
  String get homeSizeLarge => 'Үлкен';

  @override
  String get homeWidgetRemove => 'Алу';

  @override
  String get homeWidgetOptions => 'өлшемін өзгерту немесе алу';

  @override
  String get homeMoveEarlier => 'Алдыға жылжыту';

  @override
  String get homeMoveLater => 'Артқа жылжыту';

  @override
  String homeWidgetPosition(String name, int index, int total) {
    return '$name, $total ішінен $index-орын';
  }

  @override
  String homeWidgetAdded(String name) {
    return 'Қосылды: $name';
  }

  @override
  String homeWidgetRemoved(String name) {
    return 'Алынды: $name';
  }

  @override
  String homeRemoveTitle(String name) {
    return '«$name» виджетін алу керек пе?';
  }

  @override
  String get homeRemoveBody => 'Оны галереядан қайта қосуға болады.';

  @override
  String get homeWidgetToday => 'Бүгінгі оқу';

  @override
  String get homeWidgetWeek => 'Оқу аптасы';

  @override
  String get homeWidgetGroup => 'Оқу тобы';

  @override
  String get homeWidgetTodayInfo => 'Бүгінгі минуттар және күндік мақсатыңыз.';

  @override
  String get homeWidgetHabitsInfo => 'Әдеттерді белгілеп, күн өткізіп алмаңыз.';

  @override
  String get homeWidgetUpcomingInfo => 'Кампустағы жақын брондар мен шаралар.';

  @override
  String get homeWidgetWeekInfo => 'Осы аптаны өткен аптамен салыстырыңыз.';

  @override
  String get homeWidgetGroupInfo => 'Топтың мақсаты және кім алда.';

  @override
  String get homeWidgetGpaInfo => 'Семестрдегі GPA және мақсатыңыз.';

  @override
  String get homeSyncFailed =>
      'Синхрондау мүмкін болмады. Өзгерістер құрылғыда сақталды.';

  @override
  String get homeSyncParked =>
      'Кейбір өзгерістер синхрондалмады. Олар құрылғыда сақталды.';

  @override
  String homeOf(String total) {
    return '/ $total';
  }

  @override
  String homeCountOf(String done, String total) {
    return '$done / $total';
  }

  @override
  String get homeGoalReached => 'Орындалды';

  @override
  String get homeNoCourses => 'Әзірге курс жоқ';

  @override
  String get homeNoStudyToday => 'Бүгін әлі сабақ болған жоқ';

  @override
  String homeSessionNow(String course) {
    return '$course, қазір';
  }

  @override
  String get homeHabitsDone => 'орындалды';

  @override
  String get homeHabitsWord => 'әдет';

  @override
  String homeHabitsToday(int done, int total) {
    return 'Бүгін $done / $total';
  }

  @override
  String homeHabitsLeft(int count) {
    return '$count қалды';
  }

  @override
  String get homeHabitsAllDone => 'Бәрі орындалды';

  @override
  String get homeHabitsEveryDone => 'Барлық әдет орындалды';

  @override
  String get homeHabitsNone => 'Әзірге әдет жоқ';

  @override
  String get homeHabitsPitch => 'Күн сайын шағын істерді белгілеңіз';

  @override
  String get homeHabitsHint => 'Әдеттеріңіз бен серияларыңыз осында көрінеді.';

  @override
  String get homeHabitsNothingDue => 'Бүгінге әдет жоқ';

  @override
  String homeHabitsWeekDone(int count) {
    return 'Соңғы 7 күннің $count күнінде бәрі орындалды';
  }

  @override
  String homeHabitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күн',
    );
    return '$_temp0';
  }

  @override
  String homeHabitWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count апта',
    );
    return '$_temp0';
  }

  @override
  String homeHabitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ай',
    );
    return '$_temp0';
  }

  @override
  String homeHabitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count жыл',
    );
    return '$_temp0';
  }

  @override
  String get homeUpcomingNone => 'Жоспар жоқ';

  @override
  String get homeUpcomingNoneWeek => 'Бұл аптаға жоспар жоқ';

  @override
  String get homeUpcomingNoneElse => 'Басқа жоспар жоқ';

  @override
  String get homeUpcomingBrowse => 'Іс-шараларды көру';

  @override
  String homeUpcomingMore(int count) {
    return 'Тағы $count';
  }

  @override
  String get homeUpcomingSoon => 'Жақында басталады';

  @override
  String get homeUpcomingBooking => 'Бронь';

  @override
  String get homeUpcomingEvent => 'Іс-шара';

  @override
  String get homeUpcomingCancelled => 'Болдырылмады';

  @override
  String get homeWeekTitle => 'Осы апта';

  @override
  String homeWeekUp(String time) {
    return 'Бір апта бұрынғыдан $time артық';
  }

  @override
  String homeWeekDown(String time) {
    return 'Бір апта бұрынғыдан $time кем';
  }

  @override
  String get homeWeekSame => 'Бір апта бұрынғыдай';

  @override
  String get homeWeekStarts => 'Аптаңыз осыдан басталады';

  @override
  String get homeWeekStudyOnce => 'Бір рет оқысаңыз, күндер толады';

  @override
  String get homeWeekDaysHere => 'Күндер осында көрінеді';

  @override
  String get homeWeekOnceStudied => 'Сабақ оқыған соң';

  @override
  String get homeWeekTopCourse => 'Басты курс';

  @override
  String get homeExampleCourseA => 'Матанализ II';

  @override
  String get homeExampleCourseB => 'Жалпы физика I';

  @override
  String get homeExampleHabitRead => '20 бет оқу';

  @override
  String get homeExampleHabitGym => 'Спортзал';

  @override
  String get homeExampleHabitWater => 'Су ішу';

  @override
  String get homeExampleHabitNotes => 'Конспект қайталау';

  @override
  String get homeExampleEvent => 'Жұмыс жәрмеңкесі';

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours сағ $minutes мин';
  }

  @override
  String durationHours(int hours) {
    return '$hours сағ';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get newsTitle => 'Жаңалықтар';

  @override
  String get newsPinned => 'Бекітілген';

  @override
  String get newsEmpty => 'Әзірге жаңалық жоқ.';

  @override
  String get newsRefresh => 'Жаңарту';

  @override
  String get newsLoadError => 'Жаңалықтарды жүктеу мүмкін болмады.';

  @override
  String newsUpdatedMinutes(int minutes) {
    return '$minutes мин бұрын жаңартылды';
  }

  @override
  String newsUpdatedHours(int hours) {
    return '$hours сағ бұрын жаңартылды';
  }

  @override
  String get newsSourceNumer => 'NUmer';

  @override
  String get newsKindEvent => 'Іс-шара';

  @override
  String get newsOpenLink => 'Сілтемені ашу';

  @override
  String get moduleGradusTitle => 'GPA';

  @override
  String get homeGpaCumulative => 'CGPA';

  @override
  String get homeGpaSemester => 'Семестр';

  @override
  String homeGpaCredits(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value кредит',
      one: '$value кредит',
    );
    return '$_temp0';
  }

  @override
  String get homeGpaEmpty => 'Әзірге баға жоқ';

  @override
  String get homeGpaNone => 'Әзірге GPA жоқ';

  @override
  String get homeGroupTitle => 'Оқу тобы';

  @override
  String get homeGroupEmpty => 'Әзірге топ жоқ';

  @override
  String get homeGroupEmptyHint => 'Ортақ аптаны көру үшін топқа қосылыңыз';

  @override
  String get homeGroupUnavailable => 'Топты жүктеу мүмкін болмады';

  @override
  String get homeGroupNewWeek => 'Жаңа апта';

  @override
  String get homeGroupNobodyYet => 'Әзірге ешкім оқымады';

  @override
  String get homeGroupThisWeek => 'осы аптада';

  @override
  String homeGroupAhead(String time, String name) {
    return '$name $time артта';
  }

  @override
  String homeGroupBehind(String time, String name) {
    return '$name $time алда';
  }

  @override
  String homeGroupLevel(String name) {
    return '$name: уақыты тең';
  }

  @override
  String get homeGroupAlone => 'Әзірге тек сіз';

  @override
  String homeGroupRankSuffix(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'many': '-шы',
      'other': '-ші',
    });
    return '$_temp0';
  }

  @override
  String homeGroupHoursShort(int hours, String minutes) {
    return '$hours сағ $minutes';
  }

  @override
  String homeGroupQuiet(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days күн',
      one: '$days күн',
    );
    return '0 мин, $_temp0 үзіліс';
  }

  @override
  String homeNudge(String name) {
    return 'Түрту: $name';
  }

  @override
  String homeNudged(String name) {
    return 'Түртілді: $name';
  }

  @override
  String get homeNudgeFailed => 'Түрту мүмкін болмады.';

  @override
  String get homeNudgeDailyLimit => 'Бүгінгі түрту саны таусылды.';

  @override
  String get homeMarketCaughtUp => 'Бәрі қаралды';

  @override
  String get homeWidgetMarketInfo => 'Басқалар не сатып жатқанын қараңыз.';

  @override
  String get homeMarketNew => 'Сізге жаңа';

  @override
  String homeMarketPassed(int count) {
    return 'Қызық емес $count';
  }

  @override
  String homeMarketSaved(int count) {
    return 'Сақталды $count';
  }

  @override
  String get homeMarketSave => 'Сақтау';

  @override
  String get homeMarketPass => 'Қызық емес';

  @override
  String get homeMarketFree => 'Тегін';

  @override
  String get homeMarketSwap => 'Айырбас';

  @override
  String get homeMarketOffline => 'Байланыс жоқ';

  @override
  String get homeExampleOffers => 'Шам,Оқулық,Құлып,Орындық';

  @override
  String get homeExampleSemester => '2026 күз';

  @override
  String get homeExampleGrades => 'Анализ,Физика,Код,Тарих,Алгебра,Химия';

  @override
  String get homeExampleGroup => 'Оқу клубы';

  @override
  String get homeExampleNames => 'Аружан,Данияр,Мәди,Зарина';

  @override
  String get moduleClavisTitle => 'Фортепиано бөлмесі';

  @override
  String get moduleClavisSubtitle => 'Жаттығу бөлмесін брондау';

  @override
  String get clavisOpeningBody =>
      'Келесі аптаға брондау 5 минуттан кейін ашылады.';

  @override
  String clavisReminderBodyTomorrow(String time) {
    return 'Фортепиано бөлмесін брондау ертең сағат $time-да.';
  }

  @override
  String clavisReminderBody(String time) {
    return 'Фортепиано бөлмесін брондау сағат $time-да басталады.';
  }

  @override
  String get moduleEventsTitle => 'Іс-шаралар';

  @override
  String get moduleEventsSubtitle => 'Кампустағы іс-шаралар';

  @override
  String get moduleMutoTitle => 'Маркетплейс';

  @override
  String get moduleMutoSubtitle => 'Студенттер арасында сату және сатып алу';

  @override
  String get moduleMenu => 'Тағы';

  @override
  String eventsReminderBody(String title, String time) {
    return '$title сағат $time-да басталады.';
  }

  @override
  String eventsReminderBodyTomorrow(String title, String time) {
    return '$title ертең сағат $time-да басталады.';
  }

  @override
  String get communityRulesTitle => 'Қауымдастық ережелері';

  @override
  String get communityRule1 => 'Тек өзіңізге тиесілі нәрсені сатыңыз.';

  @override
  String get communityRule2 =>
      'Қару, есірткі, алкоголь, темекі, дәрі-дәрмек, жалған тауар және Қазақстанда заңсыз нәрселерді сатуға болмайды.';

  @override
  String get communityRule3 =>
      'Заттарды шынайы сипаттап, өз суреттеріңізді қолданыңыз.';

  @override
  String get communityRule4 =>
      'Құрметпен қараңыз. Өшпенділік, қуғын-сүргін және ересектерге арналған мазмұнға жол жоқ.';

  @override
  String get communityRule5 =>
      'Кампустың көпшілік орындарында кездесіп, төлемес бұрын затты тексеріңіз.';

  @override
  String get communityRulesFooter =>
      'Ережені бұзған хабарландыруларды өшіреміз және аккаунтты тоқтата аламыз. Хабарландыруға шағымдану үшін сатушыны басыңыз.';

  @override
  String get communityRulesAccept => 'Қабылдау';

  @override
  String get mutoAddContacts => 'Контакт қосу';

  @override
  String get mutoContactCalls => 'Қоңыраулар';

  @override
  String get mutoContactEmail => 'Пошта';

  @override
  String get mutoBlockedSellers => 'Бұғатталған сатушылар';

  @override
  String get mutoContactsLoadFailed => 'Контактілер жүктелмеді.';

  @override
  String get mutoContactsSaveFailed => 'Сақталмады. Қайталап көріңіз.';

  @override
  String get termsTitle => 'Пайдалану шарттары';

  @override
  String get termsIntro =>
      'NUmer қолданбасында қорлайтын және орынсыз контентке мүлдем жол берілмейді.';

  @override
  String get termsRuleContent =>
      'Қорлау, өшпенділік, қудалау, жыныстық, зорлық-зомбылық сипатындағы немесе заңсыз контент жарияламаңыз.';

  @override
  String get termsRuleMarketplace =>
      'Маркетплейсте хабарландыруға шағымданып, сатушыны бұғаттауға болады.';

  @override
  String termsRuleGroups(String email) {
    return 'Топқа шағымдану үшін $email мекенжайына жазыңыз.';
  }

  @override
  String get termsRuleEnforcement =>
      'Ережені бұзатын контент өшіріледі, ал аккаунт тоқтатылуы мүмкін.';

  @override
  String get termsAgreement =>
      '«Қабылдау» түймесін басу арқылы пайдалану шарттары мен құпиялық саясатына келісесіз.';

  @override
  String get termsReadFull => 'Шарттардың толық мәтіні';

  @override
  String get termsAccept => 'Қабылдау';

  @override
  String get termsAcceptFailed =>
      'Жауабыңызды сақтау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get courseCredits => 'Кредит';

  @override
  String get creditsFewer => 'Кредитті азайту';

  @override
  String get creditsMore => 'Кредитті көбейту';

  @override
  String get durationUnderMinute => '< 1 мин';

  @override
  String courseColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Қызыл',
      'orange': 'Қызғылт сары',
      'yellow': 'Сары',
      'green': 'Жасыл',
      'blue': 'Көк',
      'indigo': 'Индиго',
      'violet': 'Күлгін',
      'lime': 'Ашық жасыл',
      'teal': 'Көгілдір жасыл',
      'cyan': 'Көгілдір',
      'brown': 'Қоңыр',
      'magenta': 'Қызыл күлгін',
      'pink': 'Қызғылт',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String sessionSpan(String start, String end) {
    return '$start - $end';
  }

  @override
  String get inviteFriends => 'Достарды шақыру';

  @override
  String get inviteShare => 'Сілтемемен бөлісу';

  @override
  String get inviteWorksFor => 'Сілтеме мерзімі';

  @override
  String inviteDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күн',
      one: '$count күн',
    );
    return '$_temp0';
  }

  @override
  String get inviteAlways => 'Әрдайым';

  @override
  String inviteUntil(String time) {
    return '$time дейін';
  }

  @override
  String get inviteNoEnd => 'Ауыстырғанша жұмыс істейді';

  @override
  String get inviteReplace => 'Сілтемені ауыстыру';

  @override
  String get inviteReplaceTitle => 'Сілтемені ауыстыру керек пе?';

  @override
  String get inviteReplaceBody =>
      'Ескі сілтеме мен код жұмысын тоқтатады. Мүшелер қалады.';

  @override
  String get inviteReplaceVerb => 'Ауыстыру';

  @override
  String get inviteLoadFailed => 'Сілтемені жүктеу мүмкін болмады.';

  @override
  String get inviteChangeFailed =>
      'Сілтемені өзгерту мүмкін болмады. Қайталап көріңіз.';

  @override
  String get inviteGone => 'Бұл сілтеме енді жұмыс істемейді';

  @override
  String get inviteGoneNote => 'Досыңыздан жаңасын сұраңыз.';

  @override
  String get inviteTooMany => 'Бүгін әрекет тым көп болды';

  @override
  String get inviteTooManyNote => 'Сілтемені ертең қайта ашыңыз.';

  @override
  String get inviteOpenFailed => 'Шақыруды ашу мүмкін болмады';

  @override
  String get inviteOpenFailedNote => 'Желіні тексеріп, қайталап көріңіз.';

  @override
  String get inviteOpenGroup => 'Топты ашу';

  @override
  String get inviteAlreadyIn => 'Сіз бұл топтасыз';

  @override
  String get inviteShows =>
      'Мүшелер профиліңізді, курстарыңызды және оқу уақытыңызды көреді.';

  @override
  String get inviteSignIn => 'Шақыруды ашу үшін кіріңіз';

  @override
  String get publicGroup => 'Ашық топ';

  @override
  String get privateGroup => 'Жабық топ';

  @override
  String get removeMemberInvite => 'Шақыру сілтемесі ауыстырылады.';

  @override
  String get leavePublicGroupMessage =>
      'Кез келген уақытта қайта қосыла аласыз.';

  @override
  String get leavePrivateGroupMessage => 'Қайту үшін шақыру керек болады.';

  @override
  String get groupDeleted => 'Топ жойылды';

  @override
  String get courseCompleted => 'Аяқталған';

  @override
  String courseCompletedWith(String percent) {
    return 'Аяқталған, $percent%';
  }

  @override
  String get courseInProgress => 'Оқылуда';

  @override
  String get courseNoGrade => 'Баға жоқ';

  @override
  String get courseGrade => 'Баға';

  @override
  String get courseChangeGrade => 'Өзгерту';

  @override
  String get courseRemoveGrade => 'Бағаны алып тастау';

  @override
  String get courseCreditsFirst => 'Алдымен кредитті көрсетіңіз';

  @override
  String get gradesSaveFailed => 'Бағаны сақтау мүмкін болмады.';

  @override
  String get gradesStillSyncing =>
      'Синхрондау әлі жүріп жатыр, сәлден кейін қайталап көріңіз.';

  @override
  String get addTimeDate => 'Күні';

  @override
  String semesterFall(String year) {
    return 'Күз $year';
  }

  @override
  String semesterSpring(String year) {
    return 'Көктем $year';
  }

  @override
  String semesterSummer(String year) {
    return 'Жаз $year';
  }

  @override
  String get addTimeFailed => 'Уақытты сақтау мүмкін болмады.';

  @override
  String get semesterAdd => 'Семестр қосу';

  @override
  String get semesterRemove => 'Семестрді жою';

  @override
  String semesterRemoveBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Онымен бірге $count курс, бағалары мен уақыты жойылады.',
      zero: 'Онда курс жоқ.',
    );
    return '$_temp0';
  }

  @override
  String get seasonSpring => 'Көктем';

  @override
  String get seasonSummer => 'Жаз';

  @override
  String get seasonFall => 'Күз';

  @override
  String get courseFinalGrade => 'Қорытынды баға';

  @override
  String get syllabusTitle => 'Силлабус';

  @override
  String get syllabusChoose => 'Силлабусты таңдау';

  @override
  String get syllabusNotice =>
      'Файл мәтінін NUmer-ден тыс ЖИ моделі оқиды. PDF немесе Word, 4 МБ-қа дейін.';

  @override
  String get syllabusFile => 'Файл таңдау';

  @override
  String get syllabusOtherFile => 'Басқа файл';

  @override
  String get syllabusWrongType => 'Тек PDF және Word файлдары';

  @override
  String get syllabusTooLarge => 'Файл 4 МБ-тан үлкен';

  @override
  String get syllabusLocked => 'Файл құпиясөзбен қорғалған';

  @override
  String get syllabusNoText => 'Файлда оқылатын мәтін жоқ';

  @override
  String get syllabusNothingFound => 'Тапсырмалар табылмады';

  @override
  String get syllabusLimit => 'Файл тым көп, кейінірек қайталаңыз';

  @override
  String get syllabusDailyLimit => 'Бүгінгі шек бітті, ертең қайталаңыз';

  @override
  String get syllabusCampusOnly => 'Тек университет аккаунттары үшін';

  @override
  String get syllabusUnavailable => 'Қазір қолжетімсіз';

  @override
  String get syllabusOffline => 'Байланыс жоқ';

  @override
  String get workTitle => 'Тапсырмалар';

  @override
  String get workItem => 'Тапсырма';

  @override
  String get workAdd => 'Тапсырма қосу';

  @override
  String get workByHand => 'Қолмен';

  @override
  String get workName => 'Атауы';

  @override
  String get workWeight => 'Салмағы, %';

  @override
  String get workScore => 'Балл';

  @override
  String get workMaximum => 'Ең көбі';

  @override
  String get workSaveFailed => 'Тапсырмаларды сақтау мүмкін болмады.';

  @override
  String workPercent(String weight) {
    return '$weight%';
  }

  @override
  String workFree(String weight) {
    return '$weight% қалды';
  }

  @override
  String workTotal(String weight) {
    return 'Барлығы $weight%';
  }

  @override
  String workMarked(String percent, String weight) {
    return '$percent%, $weight% бағаланды';
  }

  @override
  String get settingsAllOn => 'Барлығы';

  @override
  String get signOutTitle => 'Шығу керек пе?';

  @override
  String get signOutBody => 'Деректер аккаунтта қалады.';

  @override
  String get deleteAccountTitle => 'Аккаунт жойылсын ба?';

  @override
  String get deleteAccountBody =>
      'Сессиялар, курстар, бағалар, әдеттер, хабарландырулар мен брондар біржола жойылады. Сіздің тобыңыз басқа админге немесе қатысушыға өтеді.';

  @override
  String get deleteAccountHold => 'Жою үшін басып тұрыңыз';

  @override
  String get deleteAccountContinue => 'Жалғастыру';

  @override
  String get deleteAccountPassword => 'Құпиясөзді енгізіңіз';

  @override
  String settingsCountOn(int count) {
    return 'Қосулы: $count';
  }

  @override
  String get join => 'Қосылу';

  @override
  String get findGroupHint => 'Атауы немесе сілтеме';

  @override
  String habitDaysDone(int done, int total) {
    return '$total күннің $done';
  }

  @override
  String get generateAvatar => 'Жасау';

  @override
  String get moduleRoomsTitle => 'Аудиториялар';

  @override
  String get moduleRoomsSubtitle => 'Қазір сабақ жоқ аудиториялар';

  @override
  String get roomsNow => 'Қазір сабақ жоқ';

  @override
  String roomsQuietUntil(String time) {
    return '$time дейін сабақ жоқ';
  }

  @override
  String get roomsQuietLater => 'Енді сабақ жоқ';

  @override
  String roomsBusyUntil(String time) {
    return '$time дейін сабақ';
  }

  @override
  String roomsSpan(String from, String to) {
    return '$from бастап $to дейін';
  }

  @override
  String roomsSeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count орын',
    );
    return '$_temp0';
  }

  @override
  String roomsBlock(String name) {
    return '$name блогы';
  }

  @override
  String get roomsHalls => 'Залдар';

  @override
  String get roomsLibrary => 'Кітапхана';

  @override
  String get roomsLibraryOne => 'Бір адамға';

  @override
  String get roomsLibraryGroup => 'Топқа';

  @override
  String get roomsLibraryOnePlace => '5E блогы, 4-қабат';

  @override
  String get roomsLibraryGroupPlace => '5E блогы, 6 адамға дейін';

  @override
  String get roomsLibraryNote => 'Бос уақыт пен брондау кітапхана сайтында.';

  @override
  String roomsSource(String date) {
    return '$date кестесі бойынша. Аудитория брондалған болуы мүмкін.';
  }

  @override
  String roomsSourceOld(String date) {
    return 'Кесте $date күнгі, өзгерген болуы мүмкін. Аудитория брондалған болуы мүмкін.';
  }

  @override
  String roomsNoClassesUntil(String date) {
    return '$date дейін сабақ жоқ';
  }

  @override
  String get roomsExams =>
      'Емтихан жүріп жатыр, кестеден қай аудитория бос емес екені көрінбейді';

  @override
  String get roomsShowDay => 'Күні бойы';

  @override
  String get roomsShowNow => 'Қазір';

  @override
  String get roomsDayBefore => 'Алдыңғы күн';

  @override
  String get roomsDayAfter => 'Келесі күн';

  @override
  String get roomsLegend => 'Боялған уақытта сабақ жоқ.';

  @override
  String get roomsQuiet => 'Сабақ жоқ';

  @override
  String get roomsNoTimeLeft => 'Сабақсыз уақыт қалмады';

  @override
  String get roomsNotOnPortal =>
      'Бұл аудиторияны студенттер порталда брондай алмайды.';

  @override
  String get roomsOpenPortal => 'Порталды ашу';

  @override
  String get roomsOpenFailed => 'Сайтты ашу мүмкін болмады. Қайталап көріңіз.';

  @override
  String get roomsNotBookable => 'брондалмайды';

  @override
  String get roomsPortalOnly => 'Бос уақыты тек порталда көрінеді';

  @override
  String get showPassword => 'Құпиясөзді көрсету';

  @override
  String get hidePassword => 'Құпиясөзді жасыру';

  @override
  String get timerDoneTitle => 'Таймер аяқталды';

  @override
  String timerDoneBody(String course) {
    return '$course уақыты сақталды';
  }

  @override
  String get stopwatchDoneTitle => 'Секундомер тоқтады';

  @override
  String stopwatchDoneBody(String course) {
    return '$course: 3 сағаттық шекке жетті';
  }

  @override
  String get goalDayReached => 'Күндік мақсат орындалды';

  @override
  String get goalWeekReached => 'Апталық мақсат орындалды';

  @override
  String get timerRunning => 'Таймер жүріп тұр';

  @override
  String get sessionRunning => 'Сеанс жүріп тұр';

  @override
  String get sessionPaused => 'Кідіртілді';

  @override
  String get pomodoroBreakNow => 'Үзіліс уақыты';

  @override
  String get pomodoroLongBreakNow => 'Ұзын үзіліс уақыты';

  @override
  String get pomodoroWorkNow => 'Үзіліс аяқталды';

  @override
  String get pomodoroDone => 'Помодоро аяқталды';

  @override
  String get languageSystem => 'Жүйелік';

  @override
  String get notificationsBlocked => 'Телефон баптауларында өшірілген';

  @override
  String get moduleScheduleTitle => 'Кесте';

  @override
  String get moduleScheduleSubtitle => 'Сабақтарыңыз күн және апта бойынша';

  @override
  String get scheduleNoClasses => 'Сабақ жоқ';

  @override
  String get scheduleExams => 'Емтихандар';

  @override
  String get scheduleNoTerm => 'Кесте әлі жоқ';

  @override
  String get scheduleChooseTerm => 'Семестрді таңдаңыз';

  @override
  String get scheduleLoadError => 'Кесте жүктелмеді';

  @override
  String get scheduleAddPlan => 'Жаңа кесте';

  @override
  String scheduleDeletePlan(String name) {
    return '«$name» жойылсын ба?';
  }

  @override
  String scheduleLost(String codes) {
    return 'Кестеде жоқ: $codes';
  }

  @override
  String scheduleChooseAgain(String codes) {
    return 'Қайта таңдаңыз: $codes';
  }

  @override
  String scheduleChanged(String codes) {
    return 'Өзгерді: $codes';
  }

  @override
  String get scheduleChanges => 'Өзгерістер';

  @override
  String scheduleBefore(String hours) {
    return 'Бұрын: $hours';
  }

  @override
  String get scheduleNoTime => 'Уақыты белгісіз';

  @override
  String get scheduleOnline => 'Онлайн';

  @override
  String get classLecture => 'Дәріс';

  @override
  String get classLab => 'Зертхана';

  @override
  String get classSeminar => 'Семинар';

  @override
  String get classRecitation => 'Практика';

  @override
  String get classInternship => 'Тағылымдама';

  @override
  String get classIndependent => 'Өздік жұмыс';

  @override
  String get classTutorial => 'Туториал';

  @override
  String get classWorkshop => 'Воркшоп';

  @override
  String get classThesis => 'Диплом';

  @override
  String classSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count орын бар',
    );
    return '$_temp0';
  }

  @override
  String get classFull => 'Орын жоқ';

  @override
  String get classChange => 'Уақытын ауыстыру';

  @override
  String get courseSearch => 'Курс немесе оқытушы';

  @override
  String get courseSearchNothing => 'Ештеңе табылмады';

  @override
  String get courseRemove => 'Курсты алып тастау';

  @override
  String get courseRequirementsUnknown => 'Курс талаптары белгісіз';

  @override
  String get courseBefore => 'Алдымен';

  @override
  String get courseTogether => 'Онымен бірге';

  @override
  String get courseAnyOf => 'Біреуі';

  @override
  String courseGradeFrom(String grade) {
    return '$grade және жоғары';
  }

  @override
  String get courseInstead => 'Мынадан кейін болмайды';

  @override
  String get coursePriorities => 'Алдымен кім тіркеледі';

  @override
  String get courseGone => 'Кестеде енді жоқ';

  @override
  String scheduleOld(String date) {
    return 'Кесте $date күнгі, уақыт пен орындар өзгерген болуы мүмкін';
  }

  @override
  String get courseList => 'Курстар';

  @override
  String get buildTitle => 'Құрастыру';

  @override
  String get buildFewerDays => 'Күн аз';

  @override
  String get buildLaterStart => 'Кеш басталу';

  @override
  String get buildFewerGaps => 'Бос аралық аз';

  @override
  String buildWeekOf(int at, int count) {
    return '$count ішінен $at';
  }

  @override
  String get buildWeekBefore => 'Алдыңғы апта';

  @override
  String get buildWeekAfter => 'Келесі апта';

  @override
  String get buildNoWeek => 'Апта құралмайды';

  @override
  String buildNoWeekWith(String codes) {
    return '$codes сыймайды';
  }

  @override
  String buildFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сабақта орын жоқ',
    );
    return '$_temp0';
  }

  @override
  String get buildSectionBefore => 'Алдыңғы секция';

  @override
  String get buildSectionAfter => 'Келесі секция';

  @override
  String buildMoveHere(String time) {
    return '$time уақытына ауыстыру';
  }

  @override
  String get tourRingsTitle => 'Бүкіл күніңіз';

  @override
  String get tourRingsBody => 'Әдет, оқу мен жоспар бір қарағанда';

  @override
  String get tourHabitsTitle => 'Тоқтатпаңыз';

  @override
  String get tourHabitsBody => 'Орындағанда дөңгелекті басыңыз';

  @override
  String get tourStudyTitle => 'GPA өзі есептеледі';

  @override
  String get tourStudyBody => 'Таймерді қосып, бағаны енгізіңіз';

  @override
  String get tourGroupsTitle => 'Достарыңыздан озыңыз';

  @override
  String get tourGroupsBody => 'Оқыған әр сағат сізді көтереді';

  @override
  String get tourCampusTitle => 'Кампус қалтада';

  @override
  String get tourCampusBody => 'Іс-шара, маркет, пианино, сабақтар';

  @override
  String get tourPianoTitle => 'Пианиноны алыңыз';

  @override
  String get tourPianoBody => 'Бос сағатты таңдаңыз, сіздікі';

  @override
  String get tourRead => '20 бет оқу';

  @override
  String get tourWater => 'Су ішу';

  @override
  String get tourRun => 'Жүгіру';

  @override
  String get tourConcert => 'Акустикалық кеш';

  @override
  String get tourSquad => 'Оқу клубы';

  @override
  String get tourDaniyar => 'Данияр';

  @override
  String get tourMadi => 'Мәди';

  @override
  String get tourStudent => 'Аружан';

  @override
  String get tourAmina => 'Амина';

  @override
  String get tourWeekTitle => 'Жоспарлар және оқу уақыты';

  @override
  String get tourWeekBody =>
      'Алдағы жоспарларды және осы аптада қанша оқығаныңызды көріңіз';

  @override
  String get tourStreakTitle => 'Сіздің серияңыз';

  @override
  String get tourStreakBody => 'Күнде кіріңіз, сонда серия өседі';

  @override
  String get tourHabitDone => 'Бүгін бір әдет орындалды';

  @override
  String get tourStudyWithoutGpa => 'Курстар мен оқу уақыты бір жерде';

  @override
  String get tourEventsTitle => 'Іс-шара табыңыз';

  @override
  String get tourEventsBody => 'Күнді таңдап, қызық іс-шараны ашыңыз';

  @override
  String get tourMarketTitle => 'Кампуста сатып алыңыз және сатыңыз';

  @override
  String get tourMarketBody => 'Хабарландыруды сақтау үшін жүрекшені басыңыз';

  @override
  String get tourRoomsTitle => 'Бос аудиторияны табыңыз';

  @override
  String get tourRoomsBody =>
      'Қазір немесе кейін қай аудитория бос екенін көріңіз';

  @override
  String get tourScheduleTitle => 'Апта кестесін құрыңыз';

  @override
  String get tourScheduleBody =>
      'Сабақты жылжытыңыз, апталарды ауыстырыңыз, қанша керек болса, сонша кесте сақтаңыз';

  @override
  String get tourSettingsTitle => 'Өзіңізге ыңғайлаңыз';

  @override
  String get tourSettingsBody =>
      'Қолданба түстерін өзгерту үшін аватар арқылы баптауларды ашыңыз';

  @override
  String get tourGames => 'Үстел ойындары кеші';

  @override
  String get tourWinterRun => 'Қысқы жүгіру';

  @override
  String get tourAtrium => 'Бас атриум';

  @override
  String get tourLounge => 'Студенттер демалыс бөлмесі';

  @override
  String get tourCenter => 'Спорт орталығы';

  @override
  String get tourLamp => 'Үстел шамы';

  @override
  String get tourBike => 'Қала велосипеді';

  @override
  String get tourBook => 'Математикалық талдау оқулығы';

  @override
  String get tourKettle => 'Электр шәйнек';

  @override
  String get tourHeadphones => 'Құлаққап';

  @override
  String get tourFinish => 'Аяқтау';

  @override
  String get tourNext => 'Келесі';

  @override
  String get tourPrevious => 'Артқа';

  @override
  String get tourOriginalAccent => 'Бастапқы түс';

  @override
  String tourStep(int step, int total) {
    return '$total қадамның $step-қадамы';
  }
}
