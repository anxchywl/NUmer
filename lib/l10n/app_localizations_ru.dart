// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get account => 'Аккаунт';

  @override
  String get profile => 'Профиль';

  @override
  String get appearance => 'Внешний вид';

  @override
  String get system => 'Системная';

  @override
  String get light => 'Светлая';

  @override
  String get dark => 'Темная';

  @override
  String get language => 'Язык';

  @override
  String get english => 'Английский';

  @override
  String get russian => 'Русский';

  @override
  String get kazakh => 'Казахский';

  @override
  String get accentColor => 'Акцентный цвет';

  @override
  String get tabsTitle => 'Вкладки';

  @override
  String get tabsHidden => 'Скрытые';

  @override
  String get tabHide => 'Скрыть';

  @override
  String get tabShow => 'Показать';

  @override
  String get avatarAnimations => 'Анимация аватаров';

  @override
  String get iconInAccent => 'Иконка в цвет приложения';

  @override
  String get touchFeedbackTitle => 'Звуки и вибрация';

  @override
  String get touchSounds => 'Звуки';

  @override
  String get touchVibration => 'Вибрация';

  @override
  String get preview => 'Предпросмотр';

  @override
  String get customColor => 'Свой цвет';

  @override
  String get hue => 'Оттенок';

  @override
  String get saturation => 'Насыщенность';

  @override
  String get presets => 'Пресеты';

  @override
  String get defaultPreset => 'По умолчанию';

  @override
  String get rosePreset => 'Розовый';

  @override
  String get emeraldPreset => 'Изумрудный';

  @override
  String get indigoPreset => 'Индиго';

  @override
  String get coralPreset => 'Коралловый';

  @override
  String get tealPreset => 'Бирюзовый';

  @override
  String get lettersOnly => 'Буквы и пробелы';

  @override
  String get max16Symbols => 'Макс. 16 символов';

  @override
  String get deletePreset => 'Удалить пресет';

  @override
  String get weekStartsOn => 'Начало недели';

  @override
  String get displayProgressBar => 'Полоса прогресса';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get notificationsSessions => 'Учебные сессии';

  @override
  String get notificationsGroups => 'Напоминания от групп';

  @override
  String get notificationsCampus => 'Напоминания кампуса';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Нет';

  @override
  String get exportToCalendar => 'Экспорт в календарь';

  @override
  String get allCourses => 'Все курсы';

  @override
  String get courseFallback => 'Курс';

  @override
  String get export => 'Экспортировать';

  @override
  String exportFailedMessage(String error) {
    return 'Экспорт не удался: $error';
  }

  @override
  String sessionsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сессий найдено',
      few: '$count сессии найдено',
      one: '$count сессия найдена',
      zero: 'Сессий не найдено',
    );
    return '$_temp0';
  }

  @override
  String get fileSavedAt => 'Файл сохранён по пути:';

  @override
  String get unknownPath => 'Неизвестный путь';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountFinalTitle => 'Последнее подтверждение';

  @override
  String get deleteAccountPhrase => 'Я действительно хочу удалить аккаунт';

  @override
  String get deleteAccountPhraseHint => 'Введите фразу выше';

  @override
  String get deleteAccountPhraseMismatch => 'Фраза не совпадает';

  @override
  String get deleteAccountForever => 'Удалить навсегда';

  @override
  String get deletingAccount => 'Удаление аккаунта...';

  @override
  String get deleteAccountWrongPassword =>
      'Неверный пароль. Попробуйте ещё раз.';

  @override
  String get deleteAccountNetworkError => 'Нет соединения. Попробуйте ещё раз.';

  @override
  String get deleteAccountFailed =>
      'Не удалось удалить аккаунт. Попробуйте ещё раз.';

  @override
  String get accountDeleted => 'Аккаунт удалён';

  @override
  String get pleaseSignInToViewAccount =>
      'Пожалуйста, войдите, чтобы просмотреть ваш аккаунт.';

  @override
  String get signOut => 'Выйти';

  @override
  String get syncNow => 'Синхронизировать';

  @override
  String get home => 'Главная';

  @override
  String get statistics => 'Статистика';

  @override
  String get groups => 'Группы';

  @override
  String get addCourse => 'Добавить курс';

  @override
  String get addTime => 'Добавить время';

  @override
  String get courseName => 'Название курса';

  @override
  String get required => 'Обязательно';

  @override
  String get color => 'Цвет';

  @override
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String timeSavedMessage(String courseName) {
    return 'Время для \"$courseName\" сохранено';
  }

  @override
  String get aiAnalysisComingSoon => 'Анализ курса скоро появится.';

  @override
  String get courseAnalysis => 'Анализ курса';

  @override
  String get sixMonths => '6 месяцев';

  @override
  String get analysisUpdatesEveryPeriod =>
      'Анализ обновляется с началом каждого нового периода.';

  @override
  String get analysisAlreadyGenerated =>
      'Вы уже создали анализ для этого периода.';

  @override
  String get daily => 'День';

  @override
  String get weekly => 'Неделя';

  @override
  String get studyNothingYet => 'Пока ничего нет';

  @override
  String get chooseACourse => 'Выберите курс';

  @override
  String get start => 'Старт';

  @override
  String get stop => 'Стоп';

  @override
  String get reset => 'Сброс';

  @override
  String get ok => 'ОК';

  @override
  String anotherSessionRunning(String sessionType) {
    return 'Уже идёт $sessionType';
  }

  @override
  String anotherSessionRunningOn(String sessionType, String courseName) {
    return 'Уже идёт $sessionType: $courseName';
  }

  @override
  String get alreadyStudiedThisPeriod =>
      'Вы уже занимались в этот период времени.';

  @override
  String get enterTimeFirst => 'Сначала введите время';

  @override
  String get nothingToSave => 'Нечего сохранять';

  @override
  String get maxTimeCapped => 'Самая длинная сессия: 3 ч';

  @override
  String get studiedLabel => 'Изучено';

  @override
  String get timer => 'таймер';

  @override
  String get stopwatch => 'секундомер';

  @override
  String get pomodoro => 'помодоро';

  @override
  String get session => 'сеанс';

  @override
  String get editCourse => 'Редактировать курс';

  @override
  String get today => 'Сегодня';

  @override
  String get tomorrow => 'Завтра';

  @override
  String get upcomingTitle => 'Предстоящее';

  @override
  String get edit => 'Редактировать';

  @override
  String get timerTab => 'Таймер';

  @override
  String get stopwatchTab => 'Секундомер';

  @override
  String get pomodoroTab => 'Помодоро';

  @override
  String get sessionHours => 'часы';

  @override
  String get sessionMinutes => 'минуты';

  @override
  String get sessionSeconds => 'секунды';

  @override
  String sessionLeftOf(String duration) {
    return 'осталось из $duration';
  }

  @override
  String sessionSpent(String spent, String total) {
    return '$spent из $total';
  }

  @override
  String sessionClock(String name, String clock) {
    return '$name $clock';
  }

  @override
  String sessionClockLeft(String name, String clock) {
    return '$name, ещё $clock';
  }

  @override
  String get pomodoroReset => 'Сбросить';

  @override
  String get pomodoroResetDone => 'Помодоро сброшен';

  @override
  String get unknownCourse => 'Неизвестный курс';

  @override
  String get maxTime => 'До 3 ч';

  @override
  String completedPomodoros(int completed) {
    return 'Раундов пройдено: $completed из 4';
  }

  @override
  String get work => 'Работа';

  @override
  String get shortBreak => 'Короткий перерыв';

  @override
  String get longBreak => 'Длинный перерыв';

  @override
  String get paused => 'пауза';

  @override
  String get resume => 'Продолжить';

  @override
  String get pause => 'Пауза';

  @override
  String get skipBreak => 'Пропустить перерыв';

  @override
  String get exitAnyway => 'Выйти в любом случае';

  @override
  String get tip => 'Совет';

  @override
  String get nextDay => 'Следующий день';

  @override
  String get history => 'История';

  @override
  String get week => 'Неделя';

  @override
  String get month => 'Месяц';

  @override
  String get year => 'Год';

  @override
  String get previousWeek => 'Предыдущая неделя';

  @override
  String get previousMonth => 'Предыдущий месяц';

  @override
  String get previousYear => 'Предыдущий год';

  @override
  String get nextWeek => 'Следующая неделя';

  @override
  String get nextMonth => 'Следующий месяц';

  @override
  String get nextYear => 'Следующий год';

  @override
  String get hours => 'Часы';

  @override
  String get minutes => 'Минуты';

  @override
  String totalThisPeriod(String period) {
    return 'Всего за $period';
  }

  @override
  String get targetPerDay => 'В день';

  @override
  String semester(int weeks) {
    return 'Семестр, $weeks недель';
  }

  @override
  String get createGroup => 'Создать группу';

  @override
  String get createGroupTitle => 'Создать группу';

  @override
  String get createGroupFailed =>
      'Не удалось создать группу. Попробуйте ещё раз.';

  @override
  String get joinGroup => 'Присоединиться';

  @override
  String get groupName => 'Название группы';

  @override
  String get groupNameRequired => 'Введите название группы';

  @override
  String get description => 'Описание';

  @override
  String get privacy => 'Конфиденциальность';

  @override
  String get public => 'Публичная';

  @override
  String get private => 'Приватная';

  @override
  String get members => 'Участники';

  @override
  String get leaveGroup => 'Покинуть группу';

  @override
  String get deleteGroup => 'Удалить группу';

  @override
  String get groupSettings => 'Настройки группы';

  @override
  String groupRange(String start, String end) {
    return 'с $start по $end';
  }

  @override
  String groupPlace(int place) {
    return 'Место $place';
  }

  @override
  String get groupStudyingNow => 'сейчас занимается';

  @override
  String get groupCopyCode => 'Копировать';

  @override
  String get groupCodeCopied => 'Скопировано';

  @override
  String get groupNudgeTooSoon =>
      'Вы уже подтолкнули этого участника. Попробуйте позже.';

  @override
  String get noGroupsYet => 'Вы еще не состоите ни в одной группе';

  @override
  String get noSearchResults => 'Группы не найдены';

  @override
  String get publicGroupsEmpty => 'Публичных групп пока нет';

  @override
  String get groupsLoadError => 'Не удалось загрузить группы.';

  @override
  String get createOrJoinPrompt =>
      'Создайте новую группу или присоединитесь к существующей, чтобы сотрудничать с другими';

  @override
  String get signInPrompt => 'Войдите, чтобы исследовать группы.';

  @override
  String get findPublicGroupHint => 'Найти группу';

  @override
  String get joinedSuccessfully => 'Вы вступили в группу';

  @override
  String get joinLimitReached =>
      'В день можно вступить не более чем в 10 групп. Попробуйте завтра.';

  @override
  String get joinError => 'Не удалось вступить в группу. Попробуйте ещё раз.';

  @override
  String membersCount(int count) {
    return 'Участников: $count';
  }

  @override
  String get unableToLoadGroup => 'Не удалось загрузить данные группы';

  @override
  String get retry => 'Повторить';

  @override
  String get groupNotFound => 'Группа не найдена или была удалена.';

  @override
  String get signInToManage =>
      'Вам необходимо войти в систему, чтобы управлять этой группой.';

  @override
  String get noLongerMember => 'Вы больше не являетесь участником этой группы.';

  @override
  String get groupNameHint => 'Введите название группы';

  @override
  String get visibility => 'Видимость';

  @override
  String get descriptionHint => 'Опишите вашу группу в нескольких словах';

  @override
  String get saving => 'Сохранение...';

  @override
  String get saveChanges => 'Сохранить изменения';

  @override
  String get membersTitle => 'Участники';

  @override
  String get unableToLoadMembers => 'Не удалось загрузить список участников';

  @override
  String get noMembersYetLabel => 'Участников пока нет.';

  @override
  String get youAdmin => 'Вы (админ)';

  @override
  String get youMember => 'Вы';

  @override
  String get youOwner => 'Вы (владелец)';

  @override
  String get removeMemberTitle => 'Удалить участника?';

  @override
  String get removeMemberMessage =>
      'Удалить этого участника из группы? Он потеряет доступ немедленно.';

  @override
  String get removeMemberAction => 'Удалить';

  @override
  String get memberRemoved => 'Участник удален';

  @override
  String get groupUpdated => 'Группа обновлена';

  @override
  String get failedToUpdateGroup =>
      'Не удалось обновить группу. Попробуйте ещё раз.';

  @override
  String get failedToDeleteGroup =>
      'Не удалось удалить группу. Попробуйте ещё раз.';

  @override
  String get failedToLeaveGroup =>
      'Не удалось покинуть группу. Попробуйте ещё раз.';

  @override
  String get failedToRemoveMember =>
      'Не удалось удалить участника. Попробуйте ещё раз.';

  @override
  String get dailyGoal => 'В день';

  @override
  String get errorLoadingLeaderboard => 'Не удалось загрузить таблицу лидеров.';

  @override
  String get hideFromLeaderboard => 'Скрыть из таблицы лидеров';

  @override
  String get noDataAvailable => 'Нет данных за этот период';

  @override
  String get groupLeaderboard => 'Таблица лидеров';

  @override
  String get sunday => 'Воскресенье';

  @override
  String get monday => 'Понедельник';

  @override
  String get tuesday => 'Вторник';

  @override
  String get wednesday => 'Среда';

  @override
  String get thursday => 'Четверг';

  @override
  String get friday => 'Пятница';

  @override
  String get saturday => 'Суббота';

  @override
  String get may => 'Май';

  @override
  String get june => 'Июнь';

  @override
  String get august => 'Август';

  @override
  String get total => 'Всего';

  @override
  String get groupSummary => 'Сводка группы';

  @override
  String get average => 'Среднее';

  @override
  String get leader => 'Лидер';

  @override
  String get lowest => 'Минимум';

  @override
  String get vsAverage => 'от среднего';

  @override
  String get studyTimeComparison => 'Сравнение времени учебы';

  @override
  String get performanceVsGroup => 'Прогресс относительно группы';

  @override
  String get ofAverage => 'от среднего';

  @override
  String get studyTimeByDay => 'Время по дням';

  @override
  String get bestDay => 'Лучший день';

  @override
  String get avgDay => 'В среднем/день';

  @override
  String get member => 'Участник';

  @override
  String get todayDataTable => 'Сегодня';

  @override
  String get monthDataTable => 'Месяц';

  @override
  String get hour => 'час';

  @override
  String get minute => 'минута';

  @override
  String get second => 'секунда';

  @override
  String get via => 'через';

  @override
  String get startTime => 'Начало';

  @override
  String get endTime => 'Окончание';

  @override
  String get duration => 'Длительность';

  @override
  String get overThis => 'за';

  @override
  String get credits => 'Кредит';

  @override
  String get deleteSession => 'Удалить сеанс?';

  @override
  String get deleteSessionMessage =>
      'Это удалит сеанс из вашей истории и статистики.';

  @override
  String get sessionDeleted => 'Сеанс удален';

  @override
  String get leaveGroupTitle => 'Покинуть группу?';

  @override
  String get leave => 'Покинуть';

  @override
  String get deleteGroupTitle => 'Удалить группу?';

  @override
  String get deleteGroupMessage =>
      'Это навсегда удалит группу для всех участников.';

  @override
  String get manageGroup => 'Управление группой';

  @override
  String get admin => 'Админ';

  @override
  String get removeMember => 'Удалить участника';

  @override
  String get makeAdmin => 'Сделать админом';

  @override
  String get removeAdmin => 'Снять администратора';

  @override
  String get groupAdminsEdit => 'Админы могут менять группу';

  @override
  String get groupMembersInvite => 'Участники могут приглашать';

  @override
  String get groupNudges => 'Подталкивания';

  @override
  String get groupNudgesOff => 'В этой группе подталкивания выключены.';

  @override
  String get makeOwner => 'Сделать владельцем';

  @override
  String get makeOwnerTitle => 'Сделать владельцем?';

  @override
  String get makeOwnerMessage => 'Вы останетесь в группе админом.';

  @override
  String get ownerChanged => 'У группы новый владелец';

  @override
  String get failedToMakeOwner =>
      'Не удалось сменить владельца. Попробуйте ещё раз.';

  @override
  String get leaveOwnGroupMessage =>
      'Владельцем станет другой админ или участник.';

  @override
  String get owner => 'Владелец';

  @override
  String get memberPromoted => 'Участник назначен администратором';

  @override
  String get adminDemoted => 'Администратор понижен до участника';

  @override
  String get failedToPromote => 'Не удалось назначить администратором';

  @override
  String get failedToDemote => 'Не удалось понизить администратора';

  @override
  String timeAddedToCourse(String courseName) {
    return 'Время добавлено в $courseName';
  }

  @override
  String get currentDay => 'Сегодня';

  @override
  String get dayGoalLabel => 'За день';

  @override
  String get weekGoalLabel => 'За неделю';

  @override
  String get off => 'Выкл';

  @override
  String get customPhotosUnavailable =>
      'Пользовательские фото временно недоступны.';

  @override
  String get unableToPickImage => 'Не удалось выбрать изображение.';

  @override
  String get couldNotSaveProfile =>
      'Не удалось сохранить профиль. Пожалуйста, попробуйте снова.';

  @override
  String get nameHint => 'Имя';

  @override
  String get nameRequired => 'Имя обязательно';

  @override
  String get majorHint => 'Специальность';

  @override
  String get majorRequired => 'Специальность обязательна';

  @override
  String get contactHint => 'Телефон или Telegram';

  @override
  String get personalGoalHint => 'Личная цель';

  @override
  String get photoLibraryUnavailable => 'Библиотека фото недоступна';

  @override
  String get saved => 'Сохранено';

  @override
  String get done => 'Готово';

  @override
  String get leavePomodoroTitle => 'Выйти из Помодоро?';

  @override
  String get leavePomodoroMessage =>
      'Раунды начнутся заново. Время сохранится.';

  @override
  String get addCourseFirst => 'Сначала добавьте курс';

  @override
  String get signIn => 'Войти';

  @override
  String get register => 'Регистрация';

  @override
  String get loginSubtitle => 'Мы скучали';

  @override
  String get registerSubtitle => '<3';

  @override
  String get emailAddress => 'Эл. почта';

  @override
  String get password => 'Пароль';

  @override
  String get displayName => 'Отображаемое имя';

  @override
  String get createAccount => 'Создать аккаунт';

  @override
  String get authNameStep => 'Как вас зовут';

  @override
  String get authEmailStep => 'Ваша почта';

  @override
  String get authPasswordStep => 'Придумайте пароль';

  @override
  String get authNext => 'Далее';

  @override
  String get afterCreatingAccount =>
      'После создания аккаунта вам нужно будет подтвердить эл. почту, чтобы начать пользоваться приложением.';

  @override
  String get signedInSuccessfully => 'Вход выполнен успешно';

  @override
  String get enterEmail => 'Пожалуйста, введите адрес эл. почты.';

  @override
  String get invalidEmail => 'Пожалуйста, введите корректный адрес эл. почты.';

  @override
  String get enterPassword => 'Введите пароль.';

  @override
  String get displayNameLength => 'Имя должно быть не менее 2 символов.';

  @override
  String get passwordLength => 'Пароль должен быть не менее 8 символов.';

  @override
  String get passwordInvalidChars =>
      'Поддерживаются только A–Z, a–z, 0–9 и разрешенные символы.';

  @override
  String get displayNameInvalidChars =>
      'Отображаемое имя может содержать только буквы, цифры, дефис и апостроф.';

  @override
  String get min8Chars => 'Минимум 8 символов.';

  @override
  String get loadingProfile => 'Загрузка профиля';

  @override
  String get loggingOut => 'Выход из аккаунта...';

  @override
  String get forgotPassword => 'Забыли пароль?';

  @override
  String get resetPasswordTitle => 'Сброс пароля';

  @override
  String get resetPasswordSubtitle =>
      'Введите почту. Мы отправим 6-значный код.';

  @override
  String get backToSignIn => 'Назад к входу';

  @override
  String get invalidEmailFormat => 'Введите корректный email.';

  @override
  String get failedToPrepareData => 'Не удалось подготовить данные.';

  @override
  String get skip => 'Пропустить';

  @override
  String nudgeWaitMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'минут',
      few: 'минуты',
      one: 'минуту',
    );
    return 'Пожалуйста, подождите $minutes $_temp0 перед повторным подталкиванием.';
  }

  @override
  String nudgeWaitSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'секунд',
      few: 'секунды',
      one: 'секунду',
    );
    return 'Пожалуйста, подождите $seconds $_temp0 перед повторным подталкиванием.';
  }

  @override
  String get memberCannotReceiveNudges =>
      'Этот участник пока не может получать уведомления.';

  @override
  String get cannotNudgeSelf => 'Вы не можете подтолкнуть самого себя.';

  @override
  String get userProhibitedNudge => 'Этот пользователь отключил уведомления.';

  @override
  String get habitsNavLabel => 'Привычки';

  @override
  String get habitsAddHabit => 'Добавить привычку';

  @override
  String get habitRequirementMarkDone => 'Отметить выполненным';

  @override
  String get habitFrequencyEveryDay => 'Каждый день';

  @override
  String get habitLogSetTotal => 'Задать итог';

  @override
  String get habitLogAddMore => 'Добавить';

  @override
  String get habitUpdateProgress => 'Обновить прогресс';

  @override
  String habitProgressLabel(String date) {
    return 'Прогресс, $date';
  }

  @override
  String habitLogSettingTotal(String total) {
    return 'Устанавливаем итог $total';
  }

  @override
  String habitLogAdding(String value, String existing) {
    return 'Добавляем $value к $existing';
  }

  @override
  String get habitCreateTitle => 'Создать новую привычку';

  @override
  String get habitTrackingTitle => 'Как отмечать';

  @override
  String get habitExplainHabit => 'Опишите привычку';

  @override
  String get habitNameLabel => 'Название привычки';

  @override
  String get habitCategoryLabel => 'Категория';

  @override
  String get habitCategoryNew => 'Новая категория';

  @override
  String get habitCategoryNameLabel => 'Название категории';

  @override
  String get habitCategoryDeleteTitle => 'Удалить категорию';

  @override
  String habitCategoryDeleteMessage(String name) {
    return 'Удалить «$name»? Это действие нельзя отменить.';
  }

  @override
  String get habitCategoryCreateAction => 'Создать свою';

  @override
  String get habitBack => 'Назад';

  @override
  String get habitNext => 'Далее';

  @override
  String get habitYesNo => 'Сделано или нет';

  @override
  String get habitNumeric => 'Количество';

  @override
  String get habitTime => 'Время';

  @override
  String get habitComparatorAtLeast => 'Не менее';

  @override
  String get habitComparatorLessThan => 'Не больше';

  @override
  String get habitComparatorExactly => 'Ровно';

  @override
  String get habitValueLabel => 'Сколько';

  @override
  String get habitUnitLabel => 'Единица';

  @override
  String get habitUnitHint => 'Единица, например страницы';

  @override
  String get habitPerDay => 'в день';

  @override
  String get habitFrequencySpecificTitle => 'По дням';

  @override
  String get habitFrequencyDailyDescription =>
      'Выполняйте привычку каждый день без пропусков.';

  @override
  String get habitFrequencySpecificDescription =>
      'Выберите конкретные дни недели или даты.';

  @override
  String get habitFrequencyPeriodWeekLabel => 'Неделя';

  @override
  String get habitFrequencyPeriodMonthLabel => 'Месяц';

  @override
  String get habitFrequencyPeriodYearLabel => 'Год';

  @override
  String get habitFrequencyTimesPerPeriodTitle => 'За период';

  @override
  String get habitFrequencyTimesPerPeriodDescription =>
      'Укажите, сколько дней в неделю, месяц или год.';

  @override
  String get habitSchedulingTitle => 'Расписание';

  @override
  String get habitStartDateLabel => 'Дата начала';

  @override
  String get habitEndDateLabel => 'Дата окончания';

  @override
  String get habitNoEndDate => 'Без даты окончания';

  @override
  String get habitCreateAction => 'Создать привычку';

  @override
  String get habitAddDateAction => 'Добавить дату';

  @override
  String get habitFromTomorrow =>
      'Сегодня уже отмечено, поэтому изменения начнутся завтра';

  @override
  String get habitFrequencySectionTitle => 'Частота';

  @override
  String get habitSelectDatePlaceholder => 'Выбрать';

  @override
  String get habitEditTitle => 'Изменить';

  @override
  String get habitConnectCourse => 'Связать курс';

  @override
  String get habitArchivedLabel => 'В архиве';

  @override
  String get connectionsTabLabel => 'Люди';

  @override
  String get addPersonTitle => 'Добавить человека';

  @override
  String get editPersonTitle => 'Редактировать';

  @override
  String get personNameLabel => 'Имя';

  @override
  String get personNameHint => 'Введите полное имя';

  @override
  String get groupsLabel => 'Группы';

  @override
  String get tagsLabel => 'Теги';

  @override
  String get phoneLabel => 'Телефон';

  @override
  String get emailLabel => 'Email';

  @override
  String get notesLabel => 'Заметки';

  @override
  String get lastContactedLabel => 'Последний контакт';

  @override
  String get remindMeLabel => 'Напомнить написать';

  @override
  String get manageGroupsTitle => 'Управление группами';

  @override
  String get interactionLogTitle => 'Журнал взаимодействий';

  @override
  String get markContactedToday => 'Отметить контакт сегодня';

  @override
  String get noConnectionsPlaceholder => 'Пока нет людей';

  @override
  String get searchConnectionsHint => 'Поиск людей...';

  @override
  String get filterAll => 'Все';

  @override
  String get sortByRecent => 'Недавние';

  @override
  String get sortByName => 'Имя';

  @override
  String get sortByPriority => 'Приоритет';

  @override
  String get deleteContactTitle => 'Удалить контакт?';

  @override
  String deleteContactMessage(String name) {
    return 'Вы уверены, что хотите удалить \"$name\"?';
  }

  @override
  String get deleteConnectionGroupTitle => 'Удалить группу?';

  @override
  String deleteConnectionGroupMessage(String name) {
    return 'Это удалит \"$name\" из всех контактов. Это действие нельзя отменить.';
  }

  @override
  String get renameGroup => 'Переименовать';

  @override
  String get newGroup => 'Новая группа';

  @override
  String get editGroup => 'Редактировать группу';

  @override
  String get groupNameLabel => 'Название группы';

  @override
  String get noInteractionsYet => 'Взаимодействий пока нет';

  @override
  String get addInteractionHint => 'О чем вы говорили?';

  @override
  String get habitsCalendarTitle => 'Календарь';

  @override
  String get habitCategoryStudy => 'Учёба';

  @override
  String get habitCategorySports => 'Спорт';

  @override
  String get habitCategoryQuitBadHabit => 'Бросить плохую привычку';

  @override
  String get habitCategoryHome => 'Дом';

  @override
  String get habitCategoryHealth => 'Здоровье';

  @override
  String get habitCategoryWork => 'Работа';

  @override
  String get shareFile => 'Поделиться файлом';

  @override
  String get exportSuccess => 'Экспорт успешен';

  @override
  String get exportSuccessMessage => 'Ваш файл успешно сохранён';

  @override
  String get openFile => 'Открыть файл';

  @override
  String get close => 'Закрыть';

  @override
  String get interactionCalendarTitle => 'Календарь взаимодействий';

  @override
  String get signInToViewConnections => 'Войдите, чтобы видеть своих людей.';

  @override
  String get personNotFound => 'Человек не найден';

  @override
  String errorSaving(String error) {
    return 'Ошибка сохранения: $error';
  }

  @override
  String get add => 'Добавить';

  @override
  String get habitWeekNext => 'Следующая неделя';

  @override
  String get habitWeekLast => 'Прошлая неделя';

  @override
  String get habitCategoryTaken => 'Такая категория уже есть';

  @override
  String get habitNothingDue => 'Ничего';

  @override
  String get habitReorder => 'Изменить порядок привычек';

  @override
  String get habitRestore => 'Вернуть';

  @override
  String habitRestoreNamed(String name) {
    return 'Вернуть «$name»';
  }

  @override
  String habitDeleteNamed(String name) {
    return 'Удалить «$name»';
  }

  @override
  String habitDeleteNamedTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get habitDeleteBody => 'История тоже удалится.';

  @override
  String habitAddedFirstOn(String date) {
    return 'Добавлено, первый раз $date';
  }

  @override
  String get habitAddedNoDays => 'Добавлено, но дней впереди нет';

  @override
  String habitLimit(int count) {
    return 'Можно вести до $count привычек';
  }

  @override
  String habitAmountOf(String done, String target) {
    return '$done из $target';
  }

  @override
  String habitOfTarget(String target) {
    return 'из $target';
  }

  @override
  String get habitStateDone => 'Готово';

  @override
  String get habitStateNotDone => 'Не сделано';

  @override
  String get habitStateTodo => 'Ждёт';

  @override
  String get habitStateRest => 'Отдых';

  @override
  String get habitStateToday => 'сегодня';

  @override
  String habitDateRange(String start, String end) {
    return 'С $start по $end';
  }

  @override
  String habitTodayNamed(String day) {
    return 'Сегодня, $day';
  }

  @override
  String habitMarkNamed(String name) {
    return 'Отметить «$name»';
  }

  @override
  String habitUnmarkNamed(String name) {
    return 'Снять отметку с «$name»';
  }

  @override
  String habitLogNamed(String name) {
    return 'Записать «$name»';
  }

  @override
  String habitLessNamed(String amount) {
    return 'Убавить: $amount';
  }

  @override
  String habitMoreNamed(String amount) {
    return 'Прибавить: $amount';
  }

  @override
  String habitCycle(int work, int rest) {
    String _temp0 = intl.Intl.pluralLogic(
      work,
      locale: localeName,
      other: '$work дня через $rest',
      many: '$work дней через $rest',
      few: '$work дня через $rest',
      one: '$work день через $rest',
    );
    return '$_temp0';
  }

  @override
  String habitMonthDays(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$days числа каждого месяца',
      one: '$days числа каждого месяца',
    );
    return '$_temp0';
  }

  @override
  String habitMonthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня в месяц',
      many: '$count дней в месяц',
      few: '$count дня в месяц',
      one: '$count день в месяц',
    );
    return '$_temp0';
  }

  @override
  String habitYearDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count даты в году',
      many: '$count дат в году',
      few: '$count даты в году',
      one: '$count дата в году',
    );
    return '$_temp0';
  }

  @override
  String habitTimesAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раза в неделю',
      many: '$count раз в неделю',
      few: '$count раза в неделю',
      one: '$count раз в неделю',
    );
    return '$_temp0';
  }

  @override
  String habitTimesAMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раза в месяц',
      many: '$count раз в месяц',
      few: '$count раза в месяц',
      one: '$count раз в месяц',
    );
    return '$_temp0';
  }

  @override
  String habitTimesAYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раза в год',
      many: '$count раз в год',
      few: '$count раза в год',
      one: '$count раз в год',
    );
    return '$_temp0';
  }

  @override
  String get habitTimesPerWeek => 'раз в неделю';

  @override
  String get habitTimesPerMonth => 'раз в месяц';

  @override
  String get habitTimesPerYear => 'раз в год';

  @override
  String get habitAWeek => 'в неделю';

  @override
  String get habitAMonth => 'в месяц';

  @override
  String get habitAYear => 'в год';

  @override
  String get habitNoDays => 'Дни не выбраны';

  @override
  String habitSeconds(int count) {
    return '$count с';
  }

  @override
  String habitMoreUnit(String unit) {
    return 'Больше: $unit';
  }

  @override
  String habitFewerUnit(String unit) {
    return 'Меньше: $unit';
  }

  @override
  String habitDayOfMonth(int day) {
    return '$day число';
  }

  @override
  String habitRemoveDate(String date) {
    return 'Убрать $date';
  }

  @override
  String get habitRemoveEndDate => 'Убрать дату окончания';

  @override
  String get habitPreviousMonth => 'Предыдущий месяц';

  @override
  String get habitNextMonth => 'Следующий месяц';

  @override
  String habitColorNumber(int index) {
    return 'Цвет $index';
  }

  @override
  String habitIconNumber(int index) {
    return 'Значок $index';
  }

  @override
  String get copiedToClipboard => 'Скопировано в буфер обмена';

  @override
  String get sessionNotificationTitle => 'Напоминание о сессии';

  @override
  String sessionNotificationBody(String name) {
    return 'Пришло время для вашей сессии $name!';
  }

  @override
  String get memberFallbackName => 'Участник';

  @override
  String get sessionNotificationAction => 'Начать сессию';

  @override
  String get updateRequiredTitle => 'Обновите NUmer';

  @override
  String get updateRequiredBody =>
      'Эта версия больше не поддерживается. Установите последнюю версию, чтобы продолжить.';

  @override
  String get updateRequiredAction => 'Обновить';

  @override
  String get codeScreenTitle => 'Введите код';

  @override
  String codeScreenSubtitle(String email) {
    return 'Мы отправили 6-значный код на $email';
  }

  @override
  String get codeFieldLabel => '6-значный код';

  @override
  String get verifyCodeButton => 'Подтвердить';

  @override
  String get resendCode => 'Отправить снова';

  @override
  String resendCodeIn(int seconds) {
    return 'Отправить снова через $seconds с';
  }

  @override
  String get newCodeSent => 'Новый код отправлен.';

  @override
  String codeInvalid(int count) {
    return 'Неверный код. Осталось попыток: $count.';
  }

  @override
  String get codeInvalidOrExpired =>
      'Неверный или устаревший код. Запросите новый.';

  @override
  String get codeExpired => 'Код устарел. Запросите новый.';

  @override
  String get codeTooManyAttempts =>
      'Слишком много неверных попыток. Запросите новый код.';

  @override
  String codeRateLimited(int seconds) {
    return 'Слишком много запросов. Повторите через $seconds с.';
  }

  @override
  String get codeDeliveryFailed =>
      'Не удалось отправить письмо. Попробуйте ещё раз.';

  @override
  String get codeCheckFailed => 'Не удалось проверить код. Попробуйте ещё раз.';

  @override
  String get codeOffline => 'Нет соединения. Проверьте сеть и повторите.';

  @override
  String get emailVerifiedMessage => 'Почта подтверждена.';

  @override
  String get sendResetCode => 'Отправить код';

  @override
  String resetCodeSentGeneric(String email) {
    return 'Если аккаунт с адресом $email существует, код уже отправлен.';
  }

  @override
  String get newPasswordTitle => 'Задайте новый пароль';

  @override
  String get newPasswordLabel => 'Новый пароль';

  @override
  String get confirmPasswordLabel => 'Повторите пароль';

  @override
  String get passwordsDontMatch => 'Пароли не совпадают.';

  @override
  String get savePasswordButton => 'Сохранить пароль';

  @override
  String get passwordResetSuccess => 'Пароль изменён. Войдите с новым паролем.';

  @override
  String get passwordResetUnconfirmed =>
      'Войдите с новым паролем. Если не получится, сбросьте его ещё раз.';

  @override
  String get resetSessionExpired => 'Время сброса истекло. Начните заново.';

  @override
  String get resetStartOver => 'Начать заново';

  @override
  String get resetRequestFailed =>
      'Не удалось отправить запрос. Попробуйте ещё раз.';

  @override
  String get passwordSaveFailed =>
      'Не удалось сохранить пароль. Попробуйте ещё раз.';

  @override
  String get loadingHint => 'Загрузка';

  @override
  String get focusDone => 'Готово';

  @override
  String get emailInUseHint =>
      'Аккаунт с этой почтой уже есть. Войдите или сбросьте пароль.';

  @override
  String get authWrongCredentials =>
      'Неверная почта или пароль. Попробуйте ещё раз.';

  @override
  String get authAccountDisabled =>
      'Этот аккаунт отключён. Войдите в другой аккаунт.';

  @override
  String get authTooManyAttempts =>
      'Слишком много попыток. Подождите немного и попробуйте ещё раз.';

  @override
  String get authSignInFailed => 'Не удалось войти. Попробуйте ещё раз.';

  @override
  String get authAccountCreationFailed =>
      'Не удалось создать аккаунт. Попробуйте ещё раз.';

  @override
  String get authNotSignedIn =>
      'Вы вышли из аккаунта. Войдите и попробуйте ещё раз.';

  @override
  String get authEmailNotVerified =>
      'Почта ещё не подтверждена. Введите присланный код.';

  @override
  String get authVerificationCheckFailed =>
      'Не удалось проверить подтверждение. Попробуйте ещё раз.';

  @override
  String get authDataDownloadFailed =>
      'Не удалось загрузить ваши данные. Проверьте соединение и попробуйте ещё раз.';

  @override
  String get loadingProfileFailed => 'Не удалось загрузить профиль.';

  @override
  String get authSignedOutElsewhere =>
      'Вы вышли, потому что в аккаунт вошли на другом устройстве.';

  @override
  String get authSessionExpired => 'Срок входа истёк. Войдите снова.';

  @override
  String get notificationsAskTitle => 'Включить уведомления?';

  @override
  String get notificationsAskBody =>
      'NUmer покажет идущую учебную сессию, бронирования и события, а также напоминания от групп.';

  @override
  String get notificationsAskConfirm => 'Включить';

  @override
  String get completeProfileTitle => 'Заполните профиль';

  @override
  String get completeSetupButton => 'Завершить настройку';

  @override
  String get nudgeNotificationTitle => 'Напоминание';

  @override
  String get navStudy => 'Учёба';

  @override
  String get studyCoursesTitle => 'Курсы';

  @override
  String get studyNoSessions => 'Сессий пока нет';

  @override
  String courseDeleteTitle(String name) {
    return 'Удалить $name?';
  }

  @override
  String get courseDeleteBody =>
      'Вместе с ним удалятся оценки, сессии и время.';

  @override
  String get goalWeeklyTitle => 'Цель на неделю';

  @override
  String goalWeekSoFar(String time) {
    return '$time на этой неделе';
  }

  @override
  String get sessionDeleteAction => 'Удалить сессию';

  @override
  String statsUpNow(String period, String time) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'На $time больше, чем неделю назад',
      'month': 'На $time больше, чем месяц назад',
      'other': 'На $time больше, чем год назад',
    });
    return '$_temp0';
  }

  @override
  String statsDownNow(String period, String time) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'На $time меньше, чем неделю назад',
      'month': 'На $time меньше, чем месяц назад',
      'other': 'На $time меньше, чем год назад',
    });
    return '$_temp0';
  }

  @override
  String statsUpPast(String period, String time) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'На $time больше, чем неделей раньше',
      'month': 'На $time больше, чем месяцем раньше',
      'other': 'На $time больше, чем годом раньше',
    });
    return '$_temp0';
  }

  @override
  String statsDownPast(String period, String time) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'На $time меньше, чем неделей раньше',
      'month': 'На $time меньше, чем месяцем раньше',
      'other': 'На $time меньше, чем годом раньше',
    });
    return '$_temp0';
  }

  @override
  String statsSame(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Столько же, сколько неделей раньше',
      'month': 'Столько же, сколько месяцем раньше',
      'other': 'Столько же, сколько годом раньше',
    });
    return '$_temp0';
  }

  @override
  String get navCampus => 'Кампус';

  @override
  String get settingsTooltip => 'Настройки';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get contactSupport => 'Написать в поддержку';

  @override
  String get appVersion => 'Версия';

  @override
  String get clavisTabLabel => 'Пианино';

  @override
  String get campusSoon => 'Скоро';

  @override
  String get campusSearchHint => 'Поиск';

  @override
  String get campusNoMatch => 'Ничего не найдено.';

  @override
  String get campusClearSearch => 'Очистить';

  @override
  String get homeOffline =>
      'Нет соединения. Изменения сохранены на устройстве.';

  @override
  String homeDayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня подряд',
      many: 'дней подряд',
      few: 'дня подряд',
      one: 'день подряд',
    );
    return '$_temp0';
  }

  @override
  String get homeEdit => 'Изменить главную';

  @override
  String get homeAddWidget => 'Добавить виджет';

  @override
  String get homeNoWidgets => 'На главной нет виджетов.';

  @override
  String get homeOnHome => 'На главной';

  @override
  String get homeSizeSmall => 'Малый';

  @override
  String get homeSizeMedium => 'Средний';

  @override
  String get homeSizeLarge => 'Большой';

  @override
  String get homeWidgetRemove => 'Убрать';

  @override
  String get homeWidgetOptions => 'изменить размер или убрать';

  @override
  String get homeMoveEarlier => 'Переместить раньше';

  @override
  String get homeMoveLater => 'Переместить дальше';

  @override
  String homeWidgetPosition(String name, int index, int total) {
    return '$name, место $index из $total';
  }

  @override
  String homeWidgetAdded(String name) {
    return 'Добавлено: $name';
  }

  @override
  String homeWidgetRemoved(String name) {
    return 'Убрано: $name';
  }

  @override
  String homeRemoveTitle(String name) {
    return 'Убрать виджет «$name»?';
  }

  @override
  String get homeRemoveBody => 'Его можно снова добавить из галереи.';

  @override
  String get homeWidgetToday => 'Учёба сегодня';

  @override
  String get homeWidgetWeek => 'Неделя учёбы';

  @override
  String get homeWidgetGroup => 'Учебная группа';

  @override
  String get homeWidgetTodayInfo => 'Минуты за сегодня и ваша цель на день.';

  @override
  String get homeWidgetHabitsInfo => 'Отмечайте привычки и не пропускайте дни.';

  @override
  String get homeWidgetUpcomingInfo => 'Ближайшие брони и события кампуса.';

  @override
  String get homeWidgetWeekInfo => 'Сравните эту неделю с прошлой.';

  @override
  String get homeWidgetGroupInfo => 'Цель группы и кто впереди.';

  @override
  String get homeWidgetGpaInfo => 'GPA за семестр и ваша цель.';

  @override
  String get homeSyncFailed =>
      'Не удалось синхронизировать. Изменения сохранены на устройстве.';

  @override
  String get homeSyncParked =>
      'Часть изменений не синхронизировалась. Они сохранены на устройстве.';

  @override
  String homeOf(String total) {
    return 'из $total';
  }

  @override
  String homeCountOf(String done, String total) {
    return '$done из $total';
  }

  @override
  String get homeGoalReached => 'Цель достигнута';

  @override
  String get homeNoCourses => 'Курсов пока нет';

  @override
  String get homeNoStudyToday => 'Сегодня занятий ещё не было';

  @override
  String homeSessionNow(String course) {
    return '$course, сейчас';
  }

  @override
  String get homeHabitsDone => 'готово';

  @override
  String get homeHabitsWord => 'привычек';

  @override
  String homeHabitsToday(int done, int total) {
    return '$done из $total сегодня';
  }

  @override
  String homeHabitsLeft(int count) {
    return 'Осталось $count';
  }

  @override
  String get homeHabitsAllDone => 'Всё готово';

  @override
  String get homeHabitsEveryDone => 'Все привычки выполнены';

  @override
  String get homeHabitsNone => 'Привычек пока нет';

  @override
  String get homeHabitsPitch => 'Отмечайте небольшие дела каждый день';

  @override
  String get homeHabitsHint => 'Здесь появятся ваши привычки и серии.';

  @override
  String get homeHabitsNothingDue => 'На сегодня ничего нет';

  @override
  String homeHabitsWeekDone(int count) {
    return 'Всё готово в $count из последних 7 дней';
  }

  @override
  String homeHabitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String homeHabitWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count недели',
      many: '$count недель',
      few: '$count недели',
      one: '$count неделя',
    );
    return '$_temp0';
  }

  @override
  String homeHabitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяца',
      many: '$count месяцев',
      few: '$count месяца',
      one: '$count месяц',
    );
    return '$_temp0';
  }

  @override
  String homeHabitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count года',
      many: '$count лет',
      few: '$count года',
      one: '$count год',
    );
    return '$_temp0';
  }

  @override
  String get homeUpcomingNone => 'Ничего не запланировано';

  @override
  String get homeUpcomingNoneWeek => 'На этой неделе ничего не запланировано';

  @override
  String get homeUpcomingNoneElse => 'Больше ничего не запланировано';

  @override
  String get homeUpcomingBrowse => 'Смотреть события';

  @override
  String homeUpcomingMore(int count) {
    return 'Ещё $count';
  }

  @override
  String get homeUpcomingSoon => 'Скоро начнётся';

  @override
  String get homeUpcomingBooking => 'Бронь';

  @override
  String get homeUpcomingEvent => 'Событие';

  @override
  String get homeUpcomingCancelled => 'Отменено';

  @override
  String get homeWeekTitle => 'Эта неделя';

  @override
  String homeWeekUp(String time) {
    return 'На $time больше, чем неделю назад';
  }

  @override
  String homeWeekDown(String time) {
    return 'На $time меньше, чем неделю назад';
  }

  @override
  String get homeWeekSame => 'Как неделю назад';

  @override
  String get homeWeekStarts => 'Неделя начнётся здесь';

  @override
  String get homeWeekStudyOnce => 'Позанимайтесь, и здесь появятся дни';

  @override
  String get homeWeekDaysHere => 'Здесь появятся дни';

  @override
  String get homeWeekOnceStudied => 'Когда вы позанимаетесь';

  @override
  String get homeWeekTopCourse => 'Главный курс';

  @override
  String get homeExampleCourseA => 'Матанализ II';

  @override
  String get homeExampleCourseB => 'Общая физика I';

  @override
  String get homeExampleHabitRead => 'Читать 20 страниц';

  @override
  String get homeExampleHabitGym => 'Спортзал';

  @override
  String get homeExampleHabitWater => 'Пить воду';

  @override
  String get homeExampleHabitNotes => 'Повторить конспект';

  @override
  String get homeExampleEvent => 'Ярмарка вакансий';

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String durationHours(int hours) {
    return '$hours ч';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get newsTitle => 'Новости';

  @override
  String get newsPinned => 'Закреплено';

  @override
  String get newsEmpty => 'Новостей пока нет.';

  @override
  String get newsRefresh => 'Обновить';

  @override
  String get newsLoadError => 'Не удалось загрузить новости.';

  @override
  String newsUpdatedMinutes(int minutes) {
    return 'Обновлено $minutes мин назад';
  }

  @override
  String newsUpdatedHours(int hours) {
    return 'Обновлено $hours ч назад';
  }

  @override
  String get newsSourceNumer => 'NUmer';

  @override
  String get newsKindEvent => 'Событие';

  @override
  String get newsOpenLink => 'Открыть ссылку';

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
      other: '$value кредита',
      many: '$value кредитов',
      few: '$value кредита',
      one: '$value кредит',
    );
    return '$_temp0';
  }

  @override
  String get homeGpaEmpty => 'Оценок пока нет';

  @override
  String get homeGpaNone => 'GPA пока нет';

  @override
  String get homeGroupTitle => 'Учебная группа';

  @override
  String get homeGroupEmpty => 'Группы пока нет';

  @override
  String get homeGroupEmptyHint => 'Вступите, чтобы видеть общую неделю';

  @override
  String get homeGroupUnavailable => 'Не удалось загрузить группу';

  @override
  String get homeGroupNewWeek => 'Новая неделя';

  @override
  String get homeGroupNobodyYet => 'Пока никто не занимался';

  @override
  String get homeGroupThisWeek => 'за неделю';

  @override
  String homeGroupAhead(String time, String name) {
    return '$name позади на $time';
  }

  @override
  String homeGroupBehind(String time, String name) {
    return '$name впереди на $time';
  }

  @override
  String homeGroupLevel(String name) {
    return '$name: столько же';
  }

  @override
  String get homeGroupAlone => 'Пока только вы';

  @override
  String homeGroupRankSuffix(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {'other': '-е'});
    return '$_temp0';
  }

  @override
  String homeGroupHoursShort(int hours, String minutes) {
    return '$hours ч $minutes';
  }

  @override
  String homeGroupQuiet(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return '0 мин, пауза $_temp0';
  }

  @override
  String homeNudge(String name) {
    return 'Подтолкнуть: $name';
  }

  @override
  String homeNudged(String name) {
    return 'Уже подтолкнули: $name';
  }

  @override
  String get homeNudgeFailed => 'Не удалось подтолкнуть.';

  @override
  String get homeNudgeDailyLimit => 'На сегодня подталкивания закончились.';

  @override
  String get homeMarketCaughtUp => 'Всё просмотрено';

  @override
  String get homeWidgetMarketInfo => 'Листайте то, что продают другие.';

  @override
  String get homeMarketNew => 'Новое для вас';

  @override
  String homeMarketPassed(int count) {
    return 'Не интересно $count';
  }

  @override
  String homeMarketSaved(int count) {
    return 'Сохранено $count';
  }

  @override
  String get homeMarketSave => 'Сохранить';

  @override
  String get homeMarketPass => 'Не интересно';

  @override
  String get homeMarketFree => 'Бесплатно';

  @override
  String get homeMarketSwap => 'Обмен';

  @override
  String get homeMarketOffline => 'Нет соединения';

  @override
  String get homeExampleOffers => 'Лампа,Учебник,Велозамок,Стул';

  @override
  String get homeExampleSemester => 'Осень 2026';

  @override
  String get homeExampleGrades => 'Анализ,Физика,Код,История,Алгебра,Химия';

  @override
  String get homeExampleGroup => 'Учебный клуб';

  @override
  String get homeExampleNames => 'Аружан,Данияр,Мади,Зарина';

  @override
  String get moduleClavisTitle => 'Комната с пианино';

  @override
  String get moduleClavisSubtitle => 'Бронирование комнаты для занятий';

  @override
  String get clavisOpeningBody =>
      'Запись на следующую неделю откроется через 5 минут.';

  @override
  String clavisReminderBodyTomorrow(String time) {
    return 'Бронь комнаты с пианино завтра в $time.';
  }

  @override
  String clavisReminderBody(String time) {
    return 'Бронь комнаты с пианино начинается в $time.';
  }

  @override
  String get moduleEventsTitle => 'События';

  @override
  String get moduleEventsSubtitle => 'События в кампусе';

  @override
  String get moduleMutoTitle => 'Маркетплейс';

  @override
  String get moduleMutoSubtitle => 'Покупка и продажа между студентами';

  @override
  String get moduleMenu => 'Ещё';

  @override
  String eventsReminderBody(String title, String time) {
    return '$title начинается в $time.';
  }

  @override
  String eventsReminderBodyTomorrow(String title, String time) {
    return '$title начинается завтра в $time.';
  }

  @override
  String get communityRulesTitle => 'Правила сообщества';

  @override
  String get communityRule1 => 'Продавайте только то, что принадлежит вам.';

  @override
  String get communityRule2 =>
      'Нельзя продавать оружие, наркотики, алкоголь, табак, лекарства, подделки и всё, что запрещено в Казахстане.';

  @override
  String get communityRule3 =>
      'Описывайте вещи честно и используйте свои фото.';

  @override
  String get communityRule4 =>
      'Будьте уважительны. Без ненависти, травли и контента для взрослых.';

  @override
  String get communityRule5 =>
      'Встречайтесь в людных местах кампуса и проверяйте вещь до оплаты.';

  @override
  String get communityRulesFooter =>
      'Мы удаляем объявления, нарушающие правила, и можем приостановить аккаунт. Чтобы пожаловаться на объявление, нажмите на продавца.';

  @override
  String get communityRulesAccept => 'Принять';

  @override
  String get mutoAddContacts => 'Добавить контакты';

  @override
  String get mutoContactCalls => 'Звонки';

  @override
  String get mutoContactEmail => 'Почта';

  @override
  String get mutoBlockedSellers => 'Заблокированные продавцы';

  @override
  String get mutoContactsLoadFailed => 'Не удалось загрузить контакты.';

  @override
  String get mutoContactsSaveFailed =>
      'Не удалось сохранить. Попробуйте ещё раз.';

  @override
  String get termsTitle => 'Условия использования';

  @override
  String get termsIntro =>
      'В NUmer недопустим оскорбительный и неприемлемый контент.';

  @override
  String get termsRuleContent =>
      'Не публикуйте оскорбления, разжигание ненависти, травлю, сексуальный, жестокий или незаконный контент.';

  @override
  String get termsRuleMarketplace =>
      'В Маркетплейсе можно пожаловаться на объявление и заблокировать продавца.';

  @override
  String termsRuleGroups(String email) {
    return 'Чтобы пожаловаться на группу, напишите на $email.';
  }

  @override
  String get termsRuleEnforcement =>
      'Контент, нарушающий правила, удаляется, а аккаунт могут приостановить.';

  @override
  String get termsAgreement =>
      'Нажимая «Принять», вы соглашаетесь с условиями использования и политикой конфиденциальности.';

  @override
  String get termsReadFull => 'Полный текст условий';

  @override
  String get termsAccept => 'Принять';

  @override
  String get termsAcceptFailed =>
      'Не удалось сохранить ответ. Попробуйте ещё раз.';

  @override
  String get courseCredits => 'Кредиты';

  @override
  String get creditsFewer => 'Меньше кредитов';

  @override
  String get creditsMore => 'Больше кредитов';

  @override
  String get durationUnderMinute => '< 1 мин';

  @override
  String courseColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Красный',
      'orange': 'Оранжевый',
      'yellow': 'Жёлтый',
      'green': 'Зелёный',
      'blue': 'Синий',
      'indigo': 'Индиго',
      'violet': 'Фиолетовый',
      'lime': 'Лаймовый',
      'teal': 'Бирюзовый',
      'cyan': 'Голубой',
      'brown': 'Коричневый',
      'magenta': 'Пурпурный',
      'pink': 'Розовый',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String sessionSpan(String start, String end) {
    return 'с $start до $end';
  }

  @override
  String get inviteFriends => 'Пригласить друзей';

  @override
  String get inviteShare => 'Поделиться ссылкой';

  @override
  String get inviteWorksFor => 'Ссылка действует';

  @override
  String inviteDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get inviteAlways => 'Всегда';

  @override
  String inviteUntil(String time) {
    return 'До $time';
  }

  @override
  String get inviteNoEnd => 'Пока вы её не замените';

  @override
  String get inviteReplace => 'Заменить ссылку';

  @override
  String get inviteReplaceTitle => 'Заменить ссылку?';

  @override
  String get inviteReplaceBody =>
      'Старая ссылка и код перестанут работать. Участники останутся.';

  @override
  String get inviteReplaceVerb => 'Заменить';

  @override
  String get inviteLoadFailed => 'Не удалось загрузить ссылку.';

  @override
  String get inviteChangeFailed =>
      'Не удалось изменить ссылку. Попробуйте ещё раз.';

  @override
  String get inviteGone => 'Эта ссылка больше не работает';

  @override
  String get inviteGoneNote => 'Попросите у друга новую.';

  @override
  String get inviteTooMany => 'Слишком много попыток за день';

  @override
  String get inviteTooManyNote => 'Откройте ссылку завтра.';

  @override
  String get inviteOpenFailed => 'Не удалось открыть приглашение';

  @override
  String get inviteOpenFailedNote => 'Проверьте сеть и попробуйте ещё раз.';

  @override
  String get inviteOpenGroup => 'Открыть группу';

  @override
  String get inviteAlreadyIn => 'Вы уже в этой группе';

  @override
  String get inviteShows =>
      'Участники увидят ваш профиль, курсы и время учёбы.';

  @override
  String get inviteSignIn => 'Войдите, чтобы открыть приглашение';

  @override
  String get publicGroup => 'Публичная группа';

  @override
  String get privateGroup => 'Приватная группа';

  @override
  String get removeMemberInvite => 'Ссылка-приглашение будет заменена.';

  @override
  String get leavePublicGroupMessage => 'Вернуться можно в любой момент.';

  @override
  String get leavePrivateGroupMessage =>
      'Чтобы вернуться, понадобится приглашение.';

  @override
  String get groupDeleted => 'Группа удалена';

  @override
  String get courseCompleted => 'Завершён';

  @override
  String courseCompletedWith(String percent) {
    return 'Завершён, $percent%';
  }

  @override
  String get courseInProgress => 'В процессе';

  @override
  String get courseNoGrade => 'Нет оценки';

  @override
  String get courseGrade => 'Оценка';

  @override
  String get courseChangeGrade => 'Изменить';

  @override
  String get courseRemoveGrade => 'Убрать оценку';

  @override
  String get courseCreditsFirst => 'Сначала укажите кредиты';

  @override
  String get gradesSaveFailed => 'Не удалось сохранить оценку.';

  @override
  String get gradesStillSyncing =>
      'Синхронизация ещё идёт, попробуйте чуть позже.';

  @override
  String get addTimeDate => 'Дата';

  @override
  String semesterFall(String year) {
    return 'Осень $year';
  }

  @override
  String semesterSpring(String year) {
    return 'Весна $year';
  }

  @override
  String semesterSummer(String year) {
    return 'Лето $year';
  }

  @override
  String get addTimeFailed => 'Не удалось сохранить время.';

  @override
  String get semesterAdd => 'Добавить семестр';

  @override
  String get semesterRemove => 'Удалить семестр';

  @override
  String semesterRemoveBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вместе с ним удалятся $count курса с оценками и временем.',
      many: 'Вместе с ним удалятся $count курсов с оценками и временем.',
      few: 'Вместе с ним удалятся $count курса с оценками и временем.',
      one: 'Вместе с ним удалится $count курс с оценками и временем.',
      zero: 'В нём нет курсов.',
    );
    return '$_temp0';
  }

  @override
  String get seasonSpring => 'Весна';

  @override
  String get seasonSummer => 'Лето';

  @override
  String get seasonFall => 'Осень';

  @override
  String get courseFinalGrade => 'Итоговая оценка';

  @override
  String get syllabusTitle => 'Силлабус';

  @override
  String get syllabusChoose => 'Выбрать силлабус';

  @override
  String get syllabusNotice =>
      'Текст файла прочитает модель ИИ вне NUmer. PDF или Word, до 4 МБ.';

  @override
  String get syllabusFile => 'Выбрать файл';

  @override
  String get syllabusOtherFile => 'Другой файл';

  @override
  String get syllabusWrongType => 'Только файлы PDF и Word';

  @override
  String get syllabusTooLarge => 'Файл больше 4 МБ';

  @override
  String get syllabusLocked => 'Файл защищён паролем';

  @override
  String get syllabusNoText => 'В файле нет читаемого текста';

  @override
  String get syllabusNothingFound => 'Задания не найдены';

  @override
  String get syllabusLimit => 'Слишком много файлов, попробуйте позже';

  @override
  String get syllabusDailyLimit =>
      'Лимит на сегодня исчерпан, попробуйте завтра';

  @override
  String get syllabusCampusOnly => 'Только для университетских аккаунтов';

  @override
  String get syllabusUnavailable => 'Сейчас недоступно';

  @override
  String get syllabusOffline => 'Нет соединения';

  @override
  String get workTitle => 'Задания';

  @override
  String get workItem => 'Задание';

  @override
  String get workAdd => 'Добавить задание';

  @override
  String get workByHand => 'Вручную';

  @override
  String get workName => 'Название';

  @override
  String get workWeight => 'Вес, %';

  @override
  String get workScore => 'Балл';

  @override
  String get workMaximum => 'Максимум';

  @override
  String get workSaveFailed => 'Не удалось сохранить задания.';

  @override
  String workPercent(String weight) {
    return '$weight%';
  }

  @override
  String workFree(String weight) {
    return 'Осталось $weight%';
  }

  @override
  String workTotal(String weight) {
    return 'Всего $weight%';
  }

  @override
  String workMarked(String percent, String weight) {
    return '$percent%, оценено $weight%';
  }

  @override
  String get settingsAllOn => 'Все';

  @override
  String get signOutTitle => 'Выйти?';

  @override
  String get signOutBody => 'Данные останутся в аккаунте.';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountBody =>
      'Сессии, курсы, оценки, привычки, объявления и брони удалятся навсегда. Ваша группа перейдёт другому админу или участнику.';

  @override
  String get deleteAccountHold => 'Удерживайте для удаления';

  @override
  String get deleteAccountContinue => 'Продолжить';

  @override
  String get deleteAccountPassword => 'Введите пароль';

  @override
  String settingsCountOn(int count) {
    return 'Включено: $count';
  }

  @override
  String get join => 'Вступить';

  @override
  String get findGroupHint => 'Название или ссылка';

  @override
  String habitDaysDone(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done из $total дня',
      many: '$done из $total дней',
      few: '$done из $total дней',
      one: '$done из $total дня',
    );
    return '$_temp0';
  }

  @override
  String get generateAvatar => 'Создать';

  @override
  String get moduleRoomsTitle => 'Аудитории';

  @override
  String get moduleRoomsSubtitle => 'Где сейчас нет пар';

  @override
  String get roomsNow => 'Сейчас нет пар';

  @override
  String roomsQuietUntil(String time) {
    return 'Нет пар до $time';
  }

  @override
  String get roomsQuietLater => 'Пар больше нет';

  @override
  String roomsBusyUntil(String time) {
    return 'Пара до $time';
  }

  @override
  String roomsSpan(String from, String to) {
    return 'с $from до $to';
  }

  @override
  String roomsSeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count мест',
      few: '$count места',
      one: '$count место',
    );
    return '$_temp0';
  }

  @override
  String roomsBlock(String name) {
    return 'Блок $name';
  }

  @override
  String get roomsHalls => 'Залы';

  @override
  String get roomsLibrary => 'Библиотека';

  @override
  String get roomsLibraryOne => 'Для одного';

  @override
  String get roomsLibraryGroup => 'Для группы';

  @override
  String get roomsLibraryOnePlace => 'Блок 5E, 4 этаж';

  @override
  String get roomsLibraryGroupPlace => 'Блок 5E, до 6 человек';

  @override
  String get roomsLibraryNote => 'Свободное время и бронь на сайте библиотеки.';

  @override
  String roomsSource(String date) {
    return 'По расписанию на $date. Аудиторию могли забронировать.';
  }

  @override
  String roomsSourceOld(String date) {
    return 'Расписание от $date, оно могло измениться. Аудиторию могли забронировать.';
  }

  @override
  String roomsNoClassesUntil(String date) {
    return 'Занятий нет до $date';
  }

  @override
  String get roomsExams =>
      'Идут экзамены, по расписанию не видно, какие аудитории заняты';

  @override
  String get roomsShowDay => 'Весь день';

  @override
  String get roomsShowNow => 'Сейчас';

  @override
  String get roomsDayBefore => 'Предыдущий день';

  @override
  String get roomsDayAfter => 'Следующий день';

  @override
  String get roomsLegend => 'Закрашено время без пар.';

  @override
  String get roomsQuiet => 'Нет пар';

  @override
  String get roomsNoTimeLeft => 'Времени без пар не осталось';

  @override
  String get roomsNotOnPortal =>
      'Студенты не могут забронировать эту аудиторию на портале.';

  @override
  String get roomsOpenPortal => 'Открыть портал';

  @override
  String get roomsOpenFailed => 'Не удалось открыть сайт. Попробуйте ещё раз.';

  @override
  String get roomsNotBookable => 'без брони';

  @override
  String get roomsPortalOnly => 'Занятость видна только на портале';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get timerDoneTitle => 'Таймер завершён';

  @override
  String timerDoneBody(String course) {
    return 'Время для $course сохранено';
  }

  @override
  String get stopwatchDoneTitle => 'Секундомер остановлен';

  @override
  String stopwatchDoneBody(String course) {
    return '$course: достигнут предел в 3 часа';
  }

  @override
  String get goalDayReached => 'Цель дня достигнута';

  @override
  String get goalWeekReached => 'Цель недели достигнута';

  @override
  String get timerRunning => 'Таймер идёт';

  @override
  String get sessionRunning => 'Сеанс идёт';

  @override
  String get sessionPaused => 'Пауза';

  @override
  String get pomodoroBreakNow => 'Пора сделать перерыв';

  @override
  String get pomodoroLongBreakNow => 'Пора сделать длинный перерыв';

  @override
  String get pomodoroWorkNow => 'Перерыв окончен';

  @override
  String get pomodoroDone => 'Помодоро завершён';

  @override
  String get languageSystem => 'Системный';

  @override
  String get notificationsBlocked => 'Выключены в настройках телефона';

  @override
  String get moduleScheduleTitle => 'Расписание';

  @override
  String get moduleScheduleSubtitle => 'Ваши пары по дням и неделям';

  @override
  String get scheduleNoClasses => 'Нет пар';

  @override
  String get scheduleExams => 'Экзамены';

  @override
  String get scheduleNoTerm => 'Расписания пока нет';

  @override
  String get scheduleChooseTerm => 'Выберите семестр';

  @override
  String get scheduleLoadError => 'Не удалось загрузить расписание';

  @override
  String get scheduleAddPlan => 'Новое расписание';

  @override
  String scheduleDeletePlan(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String scheduleLost(String codes) {
    return 'Нет в расписании: $codes';
  }

  @override
  String scheduleChooseAgain(String codes) {
    return 'Выберите заново: $codes';
  }

  @override
  String scheduleChanged(String codes) {
    return 'Изменилось: $codes';
  }

  @override
  String get scheduleChanges => 'Изменения';

  @override
  String scheduleBefore(String hours) {
    return 'Раньше: $hours';
  }

  @override
  String get scheduleNoTime => 'Без времени';

  @override
  String get scheduleOnline => 'Онлайн';

  @override
  String get classLecture => 'Лекция';

  @override
  String get classLab => 'Лаба';

  @override
  String get classSeminar => 'Семинар';

  @override
  String get classRecitation => 'Практика';

  @override
  String get classInternship => 'Стажировка';

  @override
  String get classIndependent => 'Самостоятельно';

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
      other: '$count мест',
      few: '$count места',
      one: '$count место',
    );
    return '$_temp0';
  }

  @override
  String get classFull => 'Мест нет';

  @override
  String get classChange => 'Сменить время';

  @override
  String get courseSearch => 'Курс или преподаватель';

  @override
  String get courseSearchNothing => 'Ничего не найдено';

  @override
  String get courseRemove => 'Убрать курс';

  @override
  String get courseRequirementsUnknown => 'Требования к курсу неизвестны';

  @override
  String get courseBefore => 'До него';

  @override
  String get courseTogether => 'Вместе с ним';

  @override
  String get courseAnyOf => 'Один из них';

  @override
  String courseGradeFrom(String grade) {
    return 'от $grade';
  }

  @override
  String get courseInstead => 'Нельзя после';

  @override
  String get coursePriorities => 'Кто записывается первым';

  @override
  String get courseGone => 'Больше нет в расписании';

  @override
  String scheduleOld(String date) {
    return 'Расписание от $date, время и места могли измениться';
  }

  @override
  String get courseList => 'Курсы';

  @override
  String get buildTitle => 'Сборка';

  @override
  String get buildFewerDays => 'Меньше дней';

  @override
  String get buildLaterStart => 'Позже начало';

  @override
  String get buildFewerGaps => 'Меньше окон';

  @override
  String buildWeekOf(int at, int count) {
    return '$at из $count';
  }

  @override
  String get buildWeekBefore => 'Предыдущая неделя';

  @override
  String get buildWeekAfter => 'Следующая неделя';

  @override
  String get buildNoWeek => 'Неделя не складывается';

  @override
  String buildNoWeekWith(String codes) {
    return 'Не складывается с $codes';
  }

  @override
  String buildFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пар без мест',
      few: '$count пары без мест',
      one: '$count пара без мест',
    );
    return '$_temp0';
  }

  @override
  String get buildSectionBefore => 'Предыдущая секция';

  @override
  String get buildSectionAfter => 'Следующая секция';

  @override
  String buildMoveHere(String time) {
    return 'Перенести на $time';
  }

  @override
  String get tourRingsTitle => 'Весь ваш день';

  @override
  String get tourRingsBody => 'Привычки, учёба и планы с одного взгляда';

  @override
  String get tourHabitsTitle => 'Не бросайте';

  @override
  String get tourHabitsBody => 'Нажмите на кружок, когда всё сделано';

  @override
  String get tourStudyTitle => 'GPA посчитается сам';

  @override
  String get tourStudyBody => 'Включайте таймер и ставьте оценки';

  @override
  String get tourGroupsTitle => 'Обгоните друзей';

  @override
  String get tourGroupsBody => 'Каждый час учёбы поднимает вас выше';

  @override
  String get tourCampusTitle => 'Кампус под рукой';

  @override
  String get tourCampusBody => 'События, маркет, пианино и ваши пары';

  @override
  String get tourPianoTitle => 'Займите пианино';

  @override
  String get tourPianoBody => 'Выберите свободный час, и он ваш';

  @override
  String get tourRead => 'Читать 20 страниц';

  @override
  String get tourWater => 'Пить воду';

  @override
  String get tourRun => 'Пробежка';

  @override
  String get tourConcert => 'Акустический вечер';

  @override
  String get tourSquad => 'Учебный клуб';

  @override
  String get tourDaniyar => 'Данияр';

  @override
  String get tourMadi => 'Мади';

  @override
  String get tourStudent => 'Аружан';

  @override
  String get tourAmina => 'Амина';

  @override
  String get tourWeekTitle => 'Планы и время учёбы';

  @override
  String get tourWeekBody =>
      'Посмотрите, что впереди и сколько вы учились за неделю';

  @override
  String get tourStreakTitle => 'Ваша серия';

  @override
  String get tourStreakBody => 'Заходите каждый день, и серия вырастет';

  @override
  String get tourHabitDone => 'Одна привычка на сегодня выполнена';

  @override
  String get tourStudyWithoutGpa => 'Курсы и время учёбы в одном месте';

  @override
  String get tourEventsTitle => 'Найдите событие';

  @override
  String get tourEventsBody => 'Выберите день и откройте интересное событие';

  @override
  String get tourMarketTitle => 'Покупайте и продавайте в кампусе';

  @override
  String get tourMarketBody =>
      'Нажмите на сердечко, чтобы сохранить объявление';

  @override
  String get tourRoomsTitle => 'Найдите свободную аудиторию';

  @override
  String get tourRoomsBody =>
      'Посмотрите, какие аудитории свободны сейчас или позже';

  @override
  String get tourScheduleTitle => 'Соберите свою неделю';

  @override
  String get tourScheduleBody =>
      'Переносите пары, листайте недели и храните сколько угодно расписаний';

  @override
  String get tourSettingsTitle => 'Настройте под себя';

  @override
  String get tourSettingsBody =>
      'Откройте настройки через аватар, чтобы изменить цвета';

  @override
  String get tourGames => 'Вечер настольных игр';

  @override
  String get tourWinterRun => 'Зимний забег';

  @override
  String get tourAtrium => 'Главный атриум';

  @override
  String get tourLounge => 'Студенческая гостиная';

  @override
  String get tourCenter => 'Спортивный центр';

  @override
  String get tourLamp => 'Настольная лампа';

  @override
  String get tourBike => 'Городской велосипед';

  @override
  String get tourBook => 'Учебник по матанализу';

  @override
  String get tourKettle => 'Электрический чайник';

  @override
  String get tourHeadphones => 'Наушники';

  @override
  String get tourFinish => 'Закончить';

  @override
  String get tourNext => 'Далее';

  @override
  String get tourPrevious => 'Назад';

  @override
  String get tourOriginalAccent => 'Исходный цвет';

  @override
  String tourStep(int step, int total) {
    return 'Шаг $step из $total';
  }
}
