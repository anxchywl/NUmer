// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AppLocalizationsKk extends AppLocalizations {
  AppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get habitTypeLockedHint =>
      'Әдет түрін жасалғаннан кейін өзгерту мүмкін емес';

  @override
  String get settingsTitle => 'Есептік жазба және баптаулар';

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
  String get buttonPreview => 'Түйме';

  @override
  String get accentColorDescription => 'Негізгі түсіңізді реттеңіз';

  @override
  String get preview => 'Алдын ала қарау';

  @override
  String get textExample => 'Мәтін үлгісі';

  @override
  String get customColor => 'Өз түсіңіз';

  @override
  String get hue => 'Түс реңі';

  @override
  String get saturation => 'Қанықтылық';

  @override
  String get lightness => 'Жарықтық';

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
  String get createPreset => 'Пресет құру';

  @override
  String get presetName => 'Пресет атауы';

  @override
  String get lettersOnly => 'Әріптер мен бос орындар';

  @override
  String get max16Symbols => 'Макс. 16 таңба';

  @override
  String get deletePreset => 'Пресетті жою';

  @override
  String get presetLimitReached => 'Пресеттер саны шегіне жетті (22)';

  @override
  String get weekStartsOn => 'Апта басталуы';

  @override
  String get displayTotalStudyTime => 'Курс бойынша оқу уақыты';

  @override
  String get displayProgressBar => 'Прогресс жолағы';

  @override
  String get notificationsTitle => 'Хабарландырулар';

  @override
  String get notificationsSessions => 'Оқу сессиялары';

  @override
  String get notificationsSessionsHint => 'Жазу кезінде сессияны басқару';

  @override
  String get notificationsGroups => 'Топтардан еске салулар';

  @override
  String get notificationsGroupsHint => 'Мүшелер сізге оқуды еске сала алады';

  @override
  String get notificationsCampus => 'Кампус еске салулары';

  @override
  String get notificationsCampusHint => 'Брондаулар мен таңдаған іс-шаралар';

  @override
  String get quickNotes => 'Жылдам жазбалар';

  @override
  String get eisenhowerMatrix => 'Эйзенхауэр матрицасы';

  @override
  String get quickNotesDescription => 'Әр сессиядан кейін жазба ұсыну';

  @override
  String get eisenhowerMatrixDescription =>
      'Шұғылдық пен маңыздылыққа қарай бөлу';

  @override
  String get eisenhowerQuadrant1 => 'Шұғыл және маңызды';

  @override
  String get eisenhowerQuadrant2 => 'Шұғыл емес, бірақ маңызды';

  @override
  String get eisenhowerQuadrant3 => 'Шұғыл, бірақ маңызды емес';

  @override
  String get eisenhowerQuadrant4 => 'Шұғыл емес және маңызды емес';

  @override
  String get eisenhowerHint => 'Әдеттерді ұйымдастыру үшін матрицаға сүйреңіз';

  @override
  String get yes => 'Иә';

  @override
  String get no => 'Жоқ';

  @override
  String get data => 'Деректер';

  @override
  String get exportToCalendar => 'Күнтізбеге экспорттау';

  @override
  String exportWillStartIn(int seconds) {
    return 'Экспорт $seconds секундтан кейін басталады';
  }

  @override
  String get exportToCalendarSubtitle => 'Сессияларды күнтізбеге сақтау';

  @override
  String get allCourses => 'Барлық курстар';

  @override
  String get courseFallback => 'Курс';

  @override
  String get export => 'Экспорттау';

  @override
  String get exporting => 'Экспортталуда...';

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
  String habitReportDownloadCountdown(int seconds) {
    return 'Есепті дайындау $seconds секундтан кейін басталады';
  }

  @override
  String get fileSavedSuccessfully => 'Файл сәтті жасалды';

  @override
  String get fileSavedAt => 'Файл келесі жерде сақталды:';

  @override
  String get unknownPath => 'Белгісіз жол';

  @override
  String get nextSteps => 'Келесі қадамдар:';

  @override
  String get exportCalendarNextStepsBody =>
      '• Осы файлды ашып, оны күнтізбе қолданбаңызға импорттаңыз,\n• НЕМЕСЕ күнтізбе қолданбасының баптауларын ашып, файлды қолмен импорттаңыз.';

  @override
  String get deleteAccount => 'Есептік жазбаны жою';

  @override
  String get deleteAccountSubtitle => 'Барлық деректер біржола жойылады';

  @override
  String get deleteAccountHoldConfirmDetail =>
      'Жалғастыру үшін «Жою» түймесін 5 секунд басып тұрыңыз.';

  @override
  String get studyTimePeriod => 'Кезең';

  @override
  String get deleteAccountPermanent =>
      'Бұл әрекет біржола орындалады, оны кері қайтару мүмкін емес.';

  @override
  String get deleteAccountRemovesIntro => 'Есептік жазбамен бірге жойылады:';

  @override
  String get deleteAccountRemovesStudy =>
      'Оқу сессиялары, курстар және әдеттер прогресі';

  @override
  String get deleteAccountRemovesGroups =>
      'Топтағы мүшелігіңіз және өзіңіз құрған топтар';

  @override
  String get deleteAccountRemovesProfile => 'Профиль мен баптаулар';

  @override
  String get deleteAccountRemovesModules =>
      'Маркетплейстегі хабарландырулар, фортепиано бөлмесінің брондары және Іс-шаралардағы өтінімдер';

  @override
  String get deleteAccountFinalTitle => 'Соңғы растау';

  @override
  String get deleteAccountTypePrompt => 'Жоюды растау үшін теріңіз:';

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
  String get deleteAccountPasswordTitle =>
      'Аккаунтты жою үшін құпиясөзді енгізіңіз';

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
  String get syncing => 'Синхрондалуда';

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
  String get experienceLevel => 'Тәжірибе деңгейі';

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
  String get noCoursesAvailable => 'Курстар жоқ.';

  @override
  String get selectCourse => 'Курсты таңдаңыз';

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
  String get noCoursesYet => 'Әзірге курс жоқ';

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
  String get friendJoinPrompt =>
      'Досыңыз іздеу жолағына тобыңыздың атын теру арқылы қосыла алады.';

  @override
  String get enterTimeFirst => 'Алдымен уақытты енгізіңіз';

  @override
  String get nothingToSave => 'Сақтайтын ештеңе жоқ';

  @override
  String get maxTimeCapped => 'Ең ұзақ сессия: 3 сағ';

  @override
  String get studiedLabel => 'Оқылды';

  @override
  String get goalsUpdated => 'Мақсаттар жаңартылды';

  @override
  String get studiedToday => 'Бүгін оқылды';

  @override
  String get studiedThisWeek => 'Осы аптада оқылды';

  @override
  String get studiedThisMonth => 'Осы айда оқылды';

  @override
  String get studiedThisYear => 'Осы жылы оқылды';

  @override
  String get studiedOverall => 'Жалпы оқылды';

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
  String get longBreakShorter => 'Ұзын үзілісті қысқарту';

  @override
  String get longBreakLonger => 'Ұзын үзілісті ұзарту';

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
  String get expLevel1 => 'Мүлде бастаушы';

  @override
  String get expLevel2 => 'Негіздерін білемін';

  @override
  String get expLevel3 => 'Пәнді сенімді білемін';

  @override
  String get expLevel4 => 'Жоғары деңгейдегі білім';

  @override
  String get expLevel5 => 'Кең тәжірибе';

  @override
  String get expLevelDefault => 'Сенімді';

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
  String get joinGroup => 'Топқа қосылу';

  @override
  String get groupName => 'Топ атауы';

  @override
  String get description => 'Сипаттама';

  @override
  String get privacy => 'Құпиялылық';

  @override
  String get public => 'Ашық';

  @override
  String get private => 'Жабық';

  @override
  String get accessCode => 'Қолжеткізу коды';

  @override
  String get members => 'Қатысушылар';

  @override
  String get leaveGroup => 'Топтан шығу';

  @override
  String get deleteGroup => 'Топты жою';

  @override
  String get groupSettings => 'Топ баптаулары';

  @override
  String get noGroupsYet => 'Сіз әлі бірде-бір топқа кірмедіңіз';

  @override
  String get noSearchResults => 'Топтар табылмады.';

  @override
  String get groupsEmpty => 'Сіз әзірге ешбір топта емессіз.';

  @override
  String get publicGroupsEmpty => 'Әзірге ашық топ жоқ.';

  @override
  String get groupsLoadError => 'Топтарды жүктеу мүмкін болмады.';

  @override
  String get createOrJoinPrompt =>
      'Жаңа топ құрыңыз немесе бар топқа қосылып, басқалармен бірлесе жұмыс істеңіз';

  @override
  String get signInPrompt => 'Топтарды көру үшін кіріңіз.';

  @override
  String errorLoadingMemberships(String error) {
    return 'Мүшелік жүктелмеді: $error';
  }

  @override
  String get findPublicGroupHint => 'Топты табу...';

  @override
  String get searchResults => 'Іздеу нәтижелері';

  @override
  String get joinedSuccessfully => 'Топқа сәтті қосылдыңыз';

  @override
  String get joinedPrivateSuccessfully => 'Жабық топқа сәтті қосылдыңыз';

  @override
  String joinGroupDialogTitle(String groupName) {
    return '$groupName тобына қосылу';
  }

  @override
  String get joinGroupDialogMessage =>
      'Осы жабық топқа кіру үшін қосылу кодын енгізіңіз.';

  @override
  String get joinCodeHint => 'мысалы, ABC123';

  @override
  String get publicGroups => 'Ашық топтар';

  @override
  String get joinLimitReached =>
      'Күніне 10 топқа дейін қосылуға болады. Ертең қайталап көріңіз.';

  @override
  String get joinTooManyAttempts =>
      'Бұл топқа қосылу әрекеттері тым көп. Кейінірек қайталаңыз.';

  @override
  String groupComplaint(String email) {
    return 'Топқа шағымдану: $email';
  }

  @override
  String joinError(String error) {
    return 'Топқа қосылу мүмкін болмады: $error';
  }

  @override
  String get noDescription => 'Сипаттама жоқ.';

  @override
  String membersCount(int count) {
    return '$count қатысушы';
  }

  @override
  String get yourGroup => 'Сіздің тобыңыз';

  @override
  String get administrator => 'Админ';

  @override
  String get memberLabel => 'Қатысушы';

  @override
  String get unableToLoadGroup => 'Топ деректерін жүктеу мүмкін болмады';

  @override
  String get checkConnection => 'Интернет байланысын тексеріңіз';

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
  String get codeRequired => 'Код міндетті';

  @override
  String get codeJoinPrompt => 'Бұл код жаңа мүшелердің қосылуы үшін қажет.';

  @override
  String get onlyAdminVisibility =>
      'Тек әкімшілер параметрлерін өзгерте алады.';

  @override
  String get saving => 'Сақталуда...';

  @override
  String get saveChanges => 'Өзгерістерді сақтау';

  @override
  String get membersTitle => 'Қатысушылар';

  @override
  String get unableToLoadMembers => 'Қатысушылар тізімін жүктеу мүмкін болмады';

  @override
  String get checkConnectionTryAgain => 'Байланысты тексеріп, қайта көріңіз';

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
  String get memberRemoved => 'Қатысушы жойылды';

  @override
  String get groupUpdated => 'Топ жаңартылды';

  @override
  String failedToUpdateGroup(String error) {
    return 'Топты жаңарту мүмкін болмады: $error';
  }

  @override
  String failedToDeleteGroup(String error) {
    return 'Топты жою мүмкін болмады: $error';
  }

  @override
  String failedToLeaveGroup(String error) {
    return 'Топтан шығу мүмкін болмады: $error';
  }

  @override
  String failedToRemoveMember(String error) {
    return 'Қатысушыны жою мүмкін болмады: $error';
  }

  @override
  String get groupCodeLabel => 'Топ коды';

  @override
  String get dailyGoal => 'Күндік';

  @override
  String get hUnit => 'сағ';

  @override
  String get mUnit => 'мин';

  @override
  String get sUnit => 'с';

  @override
  String errorLoadingLeaderboard(String error) {
    return 'Көшбасшылар тақтасын жүктеу қатесі: $error';
  }

  @override
  String get courseHiddenFromLeaderboard =>
      'Курс көшбасшылар тақтасынан жасырылды';

  @override
  String get courseVisibleInLeaderboard =>
      'Курс көшбасшылар тақтасында көрінеді';

  @override
  String get hideFromLeaderboard => 'Көшбасшылар тақтасынан жасыру';

  @override
  String get unhideFromLeaderboard => 'Көшбасшылар тақтасында көрсету';

  @override
  String get noDataAvailable => 'Бұл кезеңге дерек жоқ';

  @override
  String get groupLeaderboard => 'Көшбасшылар тақтасы';

  @override
  String rankLabel(int rank) {
    return '#$rank';
  }

  @override
  String failedToLoadUserData(String error) {
    return 'Пайдаланушы деректерін жүктеу қатесі: $error';
  }

  @override
  String get sun => 'Жс';

  @override
  String get mon => 'Дс';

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
  String get reflection => 'Ескертпе';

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
  String get leaveGroupMessage => 'Бұл топтан шығуды қалайсыз ба?';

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
  String get demoteTooltip => 'Қатысушы деңгейіне түсіру';

  @override
  String get makeAdminTooltip => 'Әкімші ету';

  @override
  String get cannotEnterFutureTime => 'Болашақ уақытты енгізе алмайсыз.';

  @override
  String get startTimeLaterThanEndTime =>
      'Басталу уақыты аяқталу уақытынан кеш болмауы керек.';

  @override
  String timeAddedToCourse(String courseName) {
    return 'Уақыт $courseName курсына қосылды';
  }

  @override
  String get currentDay => 'Бүгін';

  @override
  String get thisWeekShort => 'Осы апта';

  @override
  String get thisMonthShort => 'Осы ай';

  @override
  String get thisYearShort => 'Осы жыл';

  @override
  String get overall => 'Барлық уақыт';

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
  String get yourName => 'Атыңыз';

  @override
  String get addPersonalGoal => 'Жеке мақсат қосу';

  @override
  String get nameLabel => 'Аты';

  @override
  String get nameRequired => 'Аты міндетті';

  @override
  String get majorLabel => 'Мамандығы';

  @override
  String get majorRequired => 'Мамандық міндетті';

  @override
  String get contactLabel => 'Қалай байланысуға болады';

  @override
  String get contactHint => 'мысалы, телефон не tg никі';

  @override
  String get personalGoalLabel => 'Жеке мақсат';

  @override
  String get personalGoalHint => 'мысалы, Жақсырақ болу';

  @override
  String get chooseAvatar => 'Аватарды таңдаңыз';

  @override
  String get photoLibraryUnavailable => 'Фотокітапхана қолжетімсіз';

  @override
  String get iconColor => 'Белгіше түсі';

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
  String get timeFormatHint => 'HH:MM:SS';

  @override
  String get addCourseFirst => 'Алдымен курс қосыңыз';

  @override
  String invalidTimeFormat(String format) {
    return 'Уақытты $format түрінде енгізіңіз';
  }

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
      'Көрсетілетін ат тек әріптер мен сандардан тұруы мүмкін.';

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
  String get sessionNotesHint => 'Осы сессияға жазба қосыңыз';

  @override
  String get notesSaved => 'Жазбалар сақталды';

  @override
  String get failedToPrepareData => 'Деректерді дайындау мүмкін болмады.';

  @override
  String sessionFinished(String duration) {
    return 'Сабақ аяқталды: $duration';
  }

  @override
  String get whatDidYouWorkOn => 'Сіз немен айналыстыңыз?';

  @override
  String failedToSaveReflection(String error) {
    return 'Жазбаны сақтау мүмкін болмады: $error';
  }

  @override
  String get skip => 'Өткізіп жіберу';

  @override
  String get noStreakYet => 'Серия жоқ';

  @override
  String homeTourTip(int step, int total) {
    return '$total кеңестің $step-кеңесі';
  }

  @override
  String get homeTourStreakTitle => 'Сіздің серияңыз';

  @override
  String get homeTourStreakBody =>
      'Оқыған әр күн серияға қосылады. Ол алғашқы сессиядан басталады.';

  @override
  String get homeTourWidgetsTitle => 'Сіздің виджеттеріңіз';

  @override
  String get homeTourWidgetsBody =>
      'Әр виджет күніңіздің бір бөлігін көрсетеді. Ашу үшін түртіңіз.';

  @override
  String get homeTourHoldTitle => 'Бастыны өзіңізге бейімдеңіз';

  @override
  String get homeTourHoldBody =>
      'Осы виджетті басып тұрып, жаңа орынға сүйреңіз.';

  @override
  String get homeTourMoveTitle => 'Енді жылжытыңыз';

  @override
  String get homeTourMoveBody => 'Виджетті жаңа орынға сүйреп, жіберіңіз.';

  @override
  String get homeTourAddTitle => 'Виджет қосыңыз';

  @override
  String get homeTourAddBody =>
      '+ түймесін түртіп, галереядан таңдаңыз. Бастыны кез келген уақытта өзгертуге болады.';

  @override
  String get homeTourKeepHolding => 'Сақина толғанша басып тұрыңыз.';

  @override
  String get homeTourNotMoved =>
      'Виджет орнында қалды. Оны басқа виджеттің үстіне сүйреңіз.';

  @override
  String get homeTourMoveForMe => 'Бұл виджетті мен үшін жылжыту';

  @override
  String get homeTourClosed =>
      'Кеңестер жабылды. «Бастыны өзгерту» түймесі виджеттердің астында.';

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
  String get nudgeSent => 'Түртпе жіберілді.';

  @override
  String failedToSendNudge(String error) {
    return 'Түртпе жіберу сәтсіз аяқталды: $error';
  }

  @override
  String get cannotNudgeSelf => 'Өзіңізді түртпелей алмайсыз.';

  @override
  String get userProhibitedNudge =>
      'Бұл пайдаланушы түртпелерді өшіріп тастаған.';

  @override
  String get leaderboardHintMessage =>
      '• Оқу уақытын көру үшін көшбасшылар тақтасындағы кез келген пайдаланушыны басуға болады.\n• Мүшені түрту үшін оның аватарының жанындағы қол белгішесін басыңыз.';

  @override
  String get habitsNavLabel => 'Әдеттер';

  @override
  String get habitStatistics => 'Әдеттер статистикасы';

  @override
  String get habitsTabProgress => 'Прогресс';

  @override
  String get habitsTabList => 'Менің әдеттерім';

  @override
  String get habitsPleaseSignIn => 'Кіру қажет';

  @override
  String get habitsEmptyToday => 'Бүгінге жоспарланған әдет жоқ.';

  @override
  String get habitsEmptyDay => 'Бұл күнге жоспарланған әдет жоқ.';

  @override
  String habitsListError(String error) {
    return 'Қате: $error';
  }

  @override
  String get habitsEmptyListTitle => 'Әзірге әдеттер жоқ.';

  @override
  String get habitsAddHabit => 'Әдет қосу';

  @override
  String get habitsEmptyListCta => 'Алғашқысын құру';

  @override
  String get habitRequirementMarkDone => 'Орындалды деп белгілеу';

  @override
  String habitRequirementToday(String current, String target, String unit) {
    return '$current / $target $unit бүгін';
  }

  @override
  String habitRequirementTodayNoUnit(String current, String target) {
    return '$current / $target бүгін';
  }

  @override
  String get habitFrequencyEveryDay => 'Күн сайын';

  @override
  String get habitFrequencySpecificMonth => 'Айдың нақты күндері';

  @override
  String get habitFrequencySpecificDates => 'Белгілі күндер';

  @override
  String habitFrequencyDaysLabel(String days) {
    return 'Күндер: $days';
  }

  @override
  String habitFrequencyInterval(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'күн',
      one: 'күн',
    );
    return 'Әр $days $_temp0';
  }

  @override
  String habitFrequencyTimesPerPeriod(int count, String period) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рет $period ішінде',
      one: '$count рет $period ішінде',
    );
    return '$_temp0';
  }

  @override
  String get habitPeriodWeek => 'Апта';

  @override
  String get habitPeriodMonth => 'Ай';

  @override
  String get habitPeriodYear => 'Жыл';

  @override
  String get habitDailyOverview => 'Күндік шолу';

  @override
  String get habitNoHabitsThisDay => 'Бұл күні әдеттер орындалмады.';

  @override
  String get habitMinutesShort => 'мин';

  @override
  String get habitLogSetTotal => 'Барлығын орнату';

  @override
  String get habitLogAddMore => 'Қосу';

  @override
  String get habitUpdateProgress => 'Прогресті жаңарту';

  @override
  String get habitLogSetValueTitle => 'Мәнін орнату';

  @override
  String get habitClearTime => 'Уақытты тазарту';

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
  String habitGoalLabel(String goal) {
    return 'Мақсат: $goal';
  }

  @override
  String get habitCreateTitle => 'Жаңа әдет құру';

  @override
  String get habitTrackingTitle => 'Бақылау түрі';

  @override
  String get habitExplainHabit => 'Әдетті сипаттаңыз';

  @override
  String get habitNameLabel => 'Әдет атауы';

  @override
  String get habitNameHint => '';

  @override
  String get habitCategoryLabel => 'Санат';

  @override
  String get habitCategoryNew => 'Жаңа санат';

  @override
  String get habitCategoryNameLabel => 'Санат атауы';

  @override
  String get habitCategoryNameHint => 'мысалы, оқу';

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
  String get habitYesNo => 'Иә / Жоқ';

  @override
  String get habitNumeric => 'Сандық';

  @override
  String get habitTime => 'Уақыт';

  @override
  String get habitTrackingYesNoDescription =>
      'Әдеттің орындалғанын белгілеңіз.';

  @override
  String get habitTrackingNumericDescription =>
      'Күн сайынғы нақты санды қойыңыз.';

  @override
  String get habitTrackingTimeDescription =>
      'Күндік мақсат ретінде уақыт мөлшерін қойыңыз.';

  @override
  String get habitComparatorAtLeast => 'Кемінде';

  @override
  String get habitComparatorLessThan => 'Аз';

  @override
  String get habitComparatorExactly => 'Дәл';

  @override
  String get habitComparatorAny => 'Кез келген мән';

  @override
  String get habitValueLabel => 'Мән';

  @override
  String get habitUnitLabel => 'Бірлік';

  @override
  String get habitUnitHint => 'Бірлік, мысалы бет';

  @override
  String get habitPerDay => 'күніне';

  @override
  String get habitTimeLabel => 'сағат : минут : секунд';

  @override
  String get habitTimePlaceholder => '00:00:00';

  @override
  String get habitFrequencyPrompt =>
      'Әдет қаншалықты жиі қайталанатынын таңдаңыз';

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
  String get habitFrequencyTimesPerPeriodTitle => 'Периодтағы күндер';

  @override
  String get habitFrequencyTimesPerPeriodDescription =>
      'Апта, ай немесе жыл ішінде қанша күн орындау керегін қойыңыз.';

  @override
  String get habitTimesPerLabel => 'рет';

  @override
  String get habitFrequencyWorkRestTitle => 'Жұмыс / Демалыс';

  @override
  String get habitFrequencyWorkRestDescription =>
      'Қайталанатын цикл қойыңыз. Жұмыс: әдет орындалатын күндер. Демалыс: бос күндер.';

  @override
  String get habitWorkLabel => 'Жұмыс';

  @override
  String get habitRestLabel => 'Демалыс';

  @override
  String get habitChooseTimeRangeTitle => 'Бастау мерзімін таңдаңыз';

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
  String get habitForever => 'Шектеусіз';

  @override
  String get habitAddDateAction => 'Күн қосу';

  @override
  String get habitScheduleTitle => 'Кесте';

  @override
  String get habitFrequencySectionTitle => 'Жиілік';

  @override
  String get habitSelectDatePlaceholder => 'Таңдау';

  @override
  String get habitDeleteTitle => 'Әдетті жою керек пе?';

  @override
  String get habitDeleteMessage => 'Бұл әрекетті қайтару мүмкін емес.';

  @override
  String get habitEditTitle => 'Әдетті өңдеу';

  @override
  String get habitGeneralSection => 'Негізгі';

  @override
  String get habitAdvancedSection => 'Қосымша';

  @override
  String get habitConnectCourse => 'Курсты байланыстыру';

  @override
  String get habitCourseSyncHint =>
      'Осы курстарға оқығанда прогресс синхрондалады.';

  @override
  String get habitCourseNumericWarning =>
      'Курстарды қосу үшін Иә/Жоқ немесе Уақыт түрін таңдаңыз.';

  @override
  String get habitReminderDisabledTitle => 'Еске салу';

  @override
  String get habitReminderDisabledSubtitle => 'Жақында';

  @override
  String get habitArchiveTitle => 'Әдетті архивтеу';

  @override
  String get habitArchivedLabel => 'Архивте';

  @override
  String get habitResetProgressTitle => 'Қалпына келтіру';

  @override
  String get habitResetProgressSubtitle => 'Барлық тарих өшіріледі';

  @override
  String get habitResetProgressConfirmTitle => 'Әдет прогресін өшіру керек пе?';

  @override
  String get habitResetProgressConfirmMessage =>
      'Бұл әдеттің бүкіл орындалу тарихы жойылады.';

  @override
  String get habitUnarchived => 'Әдет архивтен шығарылды';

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
  String get habitUnarchiveAction => 'Архивтен шығару';

  @override
  String get archivedHabitsTitle => 'Архивтегі әдеттер';

  @override
  String get archivedHabitsEmpty => 'Архивте әдет жоқ';

  @override
  String get habitsCalendarTitle => 'Календарь';

  @override
  String get habitTimeHourShort => 'Сағ';

  @override
  String get habitTimeMinuteShort => 'Мин';

  @override
  String get habitTimeSecondShort => 'Сек';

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
  String get habitResetProgressMessage =>
      'Бұл әдеттің барлық тарихы өшіріледі. Қайтару мүмкін емес.';

  @override
  String get habitResetProgressAction => 'Тазарту';

  @override
  String get habitFrequencyRepeatsTitle => 'Қайталау';

  @override
  String habitFrequencyEveryXDays(int count) {
    return 'Әр $count күн';
  }

  @override
  String get habitDragToCategorize => 'Санатқа бөлу үшін сүйреңіз';

  @override
  String get habitStatsEmptyState =>
      'Әдеттер табылмады. Прогрессті қадағалау үшін әдет қосыңыз. Бұл өте керемет, сеніңіз!';

  @override
  String get habitStatsCompletionRate => 'Орындалу пайызы';

  @override
  String get habitStatsCompleted => 'Орындалды';

  @override
  String get habitStatsMissed => 'Жіберіп алдыңыз';

  @override
  String get habitReportDownload => 'Есепті жүктеп алу';

  @override
  String get habitReportTitle => 'Есепті жүктеп алу';

  @override
  String get habitReportDownloadAction => 'Жүктеп алу';

  @override
  String get shareFile => 'Файлды бөлісу';

  @override
  String habitReportSaved(String path) {
    return 'Сақталды: $path';
  }

  @override
  String habitReportFileName(String month, int year) {
    return 'әдеттер_${month}_$year';
  }

  @override
  String habitReportFailed(String error) {
    return 'Экспорттау қатесі: $error';
  }

  @override
  String get csvDay => 'Күн';

  @override
  String get csvTotalCompleted => 'Барлығы орындалды';

  @override
  String get csvTarget => 'Мақсат';

  @override
  String get csvRate => 'Пайыз';

  @override
  String get exportFormat => 'Экспорт форматы';

  @override
  String get exportFormatCSV => 'CSV';

  @override
  String get exportFormatExcel => 'Excel';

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
  String get habitWeeksAgo => 'апта бұрын';

  @override
  String get habitWeekCurrent => 'Осы апта';

  @override
  String get habitCategoryTaken => 'Мұндай санат бар';

  @override
  String get habitUndo => 'Қайтару';

  @override
  String get habitNothingDue => 'Бұл күнге ештеңе жоқ';

  @override
  String get habitReorder => 'Әдеттердің ретін өзгерту';

  @override
  String get habitArchive => 'Мұрағаттау';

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
  String get habitDeleteBody => 'Тарихы да жойылады. Мұрағатта ол сақталады.';

  @override
  String get habitDeleteArchivedBody => 'Тарихы да жойылады.';

  @override
  String habitWasArchived(String name) {
    return '«$name» мұрағатта';
  }

  @override
  String habitWasRestored(String name) {
    return '«$name» қайтарылды';
  }

  @override
  String habitWasDeleted(String name) {
    return '«$name» жойылды';
  }

  @override
  String habitWasReset(String name) {
    return '«$name» тарихы тазартылды';
  }

  @override
  String habitAdded(String name) {
    return '«$name» қосылды';
  }

  @override
  String habitAddedFirstOn(String date) {
    return 'Қосылды, алғашқы күні $date';
  }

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
  String get habitStreak => 'Серия';

  @override
  String get habitBest => 'Рекорд';

  @override
  String get habitKept => 'Орындалуы';

  @override
  String get habitKeptNew => 'Жаңа';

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
  String get habitTimesPerPeriod => 'Кезең ішінде неше рет';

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
  String habitDayShare(String day, int done, int total) {
    return '$day, $total ішінен $done орындалды';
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
  String get joinCodeTooShort => 'Кемінде 8 таңба қолданыңыз.';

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
  String get studySeeAll => 'Барлығын көру';

  @override
  String get studyNoSessions => 'Әзірге сессия жоқ';

  @override
  String courseStudied(String label, String time) {
    return '$label: $time';
  }

  @override
  String get courseNotStudiedToday => 'Бүгін оқылмады';

  @override
  String courseWeekProgress(String done, String goal) {
    return 'Осы апта: $done / $goal';
  }

  @override
  String courseDayProgress(String done, String goal) {
    return 'Бүгін: $done / $goal';
  }

  @override
  String courseGoalOf(String goal) {
    return '/ $goal';
  }

  @override
  String get courseSetGoal => 'Апталық мақсат қою';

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
  String get sessionNoteTitle => 'Жазба';

  @override
  String get sessionTitle => 'Сессия';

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
  String statsFirst(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Алғашқы аптаңыз',
      'month': 'Алғашқы айыңыз',
      'other': 'Алғашқы жылыңыз',
    });
    return '$_temp0';
  }

  @override
  String get statsAverageDay => 'Күніне орташа';

  @override
  String get statsBestNone => 'Әзірге жоқ';

  @override
  String get statsCalendar => 'Оқу күндері';

  @override
  String get navCampus => 'Кампус';

  @override
  String get settingsTooltip => 'Баптаулар';

  @override
  String get aboutTitle => 'Қолданба туралы';

  @override
  String get privacyPolicy => 'Құпиялық саясаты';

  @override
  String get contactSupport => 'Қолдау қызметіне жазу';

  @override
  String get appVersion => 'Нұсқа';

  @override
  String get linkOpenFailed => 'Сілтемені ашу мүмкін болмады.';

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
  String get homeStudiedToday => 'Бүгін оқыдыңыз';

  @override
  String get homeNotStudiedToday => 'Бүгін әлі жоқ';

  @override
  String get homeStartStreak => 'Серияны бүгін бастаңыз';

  @override
  String homeStudiedDays(int days) {
    return 'Соңғы 7 күннің $days күнінде оқылды';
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
  String get homeWidgetNewsInfo => 'Кампустың соңғы жаңалықтары.';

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
  String get homeUpcomingHint =>
      'Брондар мен іс-шара ескертулері осында көрінеді';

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
  String get moduleGradusSubtitle => 'Семестр бойынша бағалар мен GPA';

  @override
  String get gradesTitle => 'Бағалар';

  @override
  String get gradesAdd => 'Баға қосу';

  @override
  String get gradesAddTitle => 'Жаңа баға';

  @override
  String get gradesEditTitle => 'Бағаны өзгерту';

  @override
  String get gradesDelete => 'Бағаны жою';

  @override
  String gradesDeleted(String name) {
    return 'Жойылды: $name';
  }

  @override
  String get gradesUndo => 'Қайтару';

  @override
  String get gradesSaveFailed => 'Бағаны сақтау мүмкін болмады.';

  @override
  String get gradesStillSyncing =>
      'Синхрондау әлі жүріп жатыр, сәлден кейін қайталап көріңіз.';

  @override
  String get gradesNeedCredits =>
      'Баға жүргізу үшін курстың кредитін көрсетіңіз, ең көбі 24';

  @override
  String gradesEmpty(String credits) {
    return 'Әзірге баға жоқ, $credits';
  }

  @override
  String gradesNoneGraded(String credits) {
    return 'Әзірге ештеңе бағаланбаған, $credits';
  }

  @override
  String gradesPoints(String points, String credits) {
    return '$points балл, $credits';
  }

  @override
  String get gradesFinalLetter => 'Қорытынды әріп';

  @override
  String get gradesSetLetter => 'Қорытынды әріпті таңдау';

  @override
  String get gradesRemoveLetter => 'Әріпті алып тастау';

  @override
  String gradesWeightOf(String weight) {
    return 'Бағаның $weight%-ы';
  }

  @override
  String gradesScoreOf(String score, String maximum) {
    return '$maximum ішінен $score';
  }

  @override
  String get gradesNotYet => 'Әзірге жоқ';

  @override
  String gradesNeedOn(String percent, String work, String letter, num count) {
    return '«$work» үшін $percent% алсаңыз, $letter сақталады';
  }

  @override
  String gradesNeedLeft(String percent, String letter, num count) {
    return 'Қалғанынан $percent% алсаңыз, $letter сақталады';
  }

  @override
  String gradesPassOn(String percent, String work, String letter, num count) {
    return '«$work» үшін $percent% алсаңыз, $letter шығады';
  }

  @override
  String gradesPassLeft(String percent, String letter, num count) {
    return 'Қалғанынан $percent% алсаңыз, $letter шығады';
  }

  @override
  String gradesSafe(String letter) {
    return '$letter енді төмендемейді';
  }

  @override
  String get gradesNothingLeft => 'Бәрі бағаланған';

  @override
  String get gradesOutOfReach => 'Курстан өту енді мүмкін емес';

  @override
  String get gradesNameHint => 'Атауы, мысалы Мидтерм 1';

  @override
  String get gradesName => 'Атауы';

  @override
  String get gradesScore => 'Балл';

  @override
  String get gradesOutOf => 'Ең көбі';

  @override
  String get gradesWeight => 'Салмағы, %';

  @override
  String get gradesHintLater => 'Баға қойылғанша баллды бос қалдырыңыз';

  @override
  String get gradesHintFull => 'Салмақтардың қосындысы 100%';

  @override
  String gradesHintAfter(String weight) {
    return 'Осыдан кейін бағаның $weight%-ы қалады';
  }

  @override
  String gradesHintOver(String weight) {
    return 'Бағаның тек $weight%-ы қалды';
  }

  @override
  String get gradesHintTaken => 'Бағаның 100%-ы түгел бөлінген';

  @override
  String gradesHintScore(String maximum) {
    return 'Балл $maximum мәнінен жоғары';
  }

  @override
  String get gradesHintZero =>
      'Салмақ пен ең көп балл 0-ден жоғары болуы керек';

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
  String get gpaAllSemesters => 'Барлық семестр';

  @override
  String get gpaCurrentSemester => 'Ағымдағы семестр';

  @override
  String get gpaEditSemesters => 'Семестрлерді өзгерту';

  @override
  String gpaSemesterFigures(String gpa, String credits) {
    return '$credits, GPA $gpa';
  }

  @override
  String get gpaNoGrade => 'Баға жоқ';

  @override
  String get gpaTargetNotSet => 'Қойылмаған';

  @override
  String get gpaTargetClear => 'Мақсатты алып тастау';

  @override
  String get gpaTargetHint => 'GPA 4,00-ден аспайды';

  @override
  String get gpaTargetRaise => '0,01-ге көтеру';

  @override
  String get gpaTargetLower => '0,01-ге төмендету';

  @override
  String homeGpaAboveTarget(String gap) {
    return 'Мақсаттан жоғары: $gap';
  }

  @override
  String homeGpaBelowTarget(String gap) {
    return 'Мақсаттан төмен: $gap';
  }

  @override
  String get homeGpaOnTarget => 'Мақсатқа тең';

  @override
  String get homeGpaTarget => 'Мақсат';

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
  String homeNewsNew(int count) {
    return '$count жаңа';
  }

  @override
  String homeNewsMarkRead(String title) {
    return 'Оқылды деп белгілеу: $title';
  }

  @override
  String get homeNewsSeeAll => 'Барлығын көру';

  @override
  String get homeNewsCaughtUp => 'Бәрі оқылды';

  @override
  String homeNewsPosted(String day) {
    return 'Жарияланды: $day';
  }

  @override
  String homeNewsPinnedPosted(String day) {
    return 'Бекітілген, $day';
  }

  @override
  String get homeNewsToday => 'бүгін';

  @override
  String get homeNewsYesterday => 'кеше';

  @override
  String get homeExampleSemester => '2026 күз';

  @override
  String get homeExampleGrades => 'Анализ,Физика,Код,Тарих,Алгебра,Химия';

  @override
  String get homeExampleGroup => 'Оқу клубы';

  @override
  String get homeExampleNames => 'Аружан,Данияр,Мәди,Зарина';

  @override
  String get homeExampleNewsTitle => 'Емтихан кестесі шықты';

  @override
  String get homeExampleNewsBody =>
      'Емтихан күндері мен аудиторияларын қараңыз';

  @override
  String get moduleClavisTitle => 'Фортепиано бөлмесі';

  @override
  String get moduleClavisSubtitle => 'Жаттығу бөлмесін брондау';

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
  String get eventsLinkTelegram => 'Telegram-ды байланыстыру';

  @override
  String get eventsTelegramLinked => 'Telegram байланыстырылды.';

  @override
  String get eventsTelegramNotLinked => 'Telegram әлі байланыстырылмаған.';

  @override
  String get eventsTelegramFailed => 'Telegram ашылмады. Қайталап көріңіз.';

  @override
  String eventsReminderBody(String title, String time) {
    return '$title сағат $time-да басталады.';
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
      'Ережені бұзған хабарландыруларды өшіреміз және аккаунтты тоқтата аламыз. Хабарландыру мәзірінен шағымдануға болады.';

  @override
  String get communityRulesAccept => 'Қабылдау';

  @override
  String get mutoCommunityRules => 'Қауымдастық ережелері';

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
      '«Қабылдау» түймесін басу арқылы пайдалану шарттарына келісесіз.';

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
  String get gradesSetCredits => 'Кредит көрсету';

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
}
