// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get habitTypeLockedHint =>
      'Тип привычки нельзя изменить после создания';

  @override
  String get settingsTitle => 'Аккаунт и настройки';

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
  String get buttonPreview => 'Кнопка';

  @override
  String get accentColorDescription => 'Настройте ваш основной цвет';

  @override
  String get preview => 'Предпросмотр';

  @override
  String get textExample => 'Пример текста';

  @override
  String get customColor => 'Свой цвет';

  @override
  String get hue => 'Оттенок';

  @override
  String get saturation => 'Насыщенность';

  @override
  String get lightness => 'Яркость';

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
  String get createPreset => 'Создать пресет';

  @override
  String get presetName => 'Название пресета';

  @override
  String get lettersOnly => 'Буквы и пробелы';

  @override
  String get max16Symbols => 'Макс. 16 символов';

  @override
  String get deletePreset => 'Удалить пресет';

  @override
  String get presetLimitReached => 'Достигнут лимит пресетов (22)';

  @override
  String get weekStartsOn => 'Начало недели';

  @override
  String get displayTotalStudyTime => 'Время учёбы по курсам';

  @override
  String get displayProgressBar => 'Полоса прогресса';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get notificationsSessions => 'Учебные сессии';

  @override
  String get notificationsSessionsHint => 'Управление сессией во время записи';

  @override
  String get notificationsGroups => 'Напоминания от групп';

  @override
  String get notificationsGroupsHint =>
      'Участники могут напомнить вам об учёбе';

  @override
  String get notificationsCampus => 'Напоминания кампуса';

  @override
  String get notificationsCampusHint => 'Брони и события из ваших подписок';

  @override
  String get quickNotes => 'Быстрые заметки';

  @override
  String get eisenhowerMatrix => 'Матрица Эйзенхауэра';

  @override
  String get quickNotesDescription => 'Предлагать заметку после каждой сессии';

  @override
  String get eisenhowerMatrixDescription => 'Привычки по срочности и важности';

  @override
  String get eisenhowerQuadrant1 => 'Срочно и важно';

  @override
  String get eisenhowerQuadrant2 => 'Не срочно, но важно';

  @override
  String get eisenhowerQuadrant3 => 'Срочно, но не важно';

  @override
  String get eisenhowerQuadrant4 => 'Не срочно и не важно';

  @override
  String get eisenhowerHint => 'Перетащите привычки в матрицу для организации';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Нет';

  @override
  String get data => 'Данные';

  @override
  String get exportToCalendar => 'Экспорт в календарь';

  @override
  String exportWillStartIn(int seconds) {
    return 'Экспорт начнется через $seconds сек.';
  }

  @override
  String get exportToCalendarSubtitle => 'Сессии как события в календаре';

  @override
  String get allCourses => 'Все курсы';

  @override
  String get courseFallback => 'Курс';

  @override
  String get export => 'Экспортировать';

  @override
  String get exporting => 'Экспорт...';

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
  String habitReportDownloadCountdown(int seconds) {
    return 'Генерация отчета начнется через $seconds сек.';
  }

  @override
  String get fileSavedSuccessfully => 'Файл успешно создан';

  @override
  String get fileSavedAt => 'Файл сохранён по пути:';

  @override
  String get unknownPath => 'Неизвестный путь';

  @override
  String get nextSteps => 'Следующие шаги:';

  @override
  String get exportCalendarNextStepsBody =>
      '• Откройте этот файл и импортируйте его в приложение календаря,\n• ИЛИ откройте настройки приложения календаря и импортируйте файл вручную.';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountSubtitle => 'Навсегда удалить аккаунт и все данные';

  @override
  String get deleteAccountHoldConfirmDetail =>
      'Чтобы продолжить, удерживайте «Удалить» 5 секунд.';

  @override
  String get studyTimePeriod => 'Период';

  @override
  String get deleteAccountPermanent =>
      'Это действие необратимо, отменить его нельзя.';

  @override
  String get deleteAccountRemovesIntro => 'Вместе с аккаунтом будут удалены:';

  @override
  String get deleteAccountRemovesStudy =>
      'Учебные сессии, курсы и прогресс привычек';

  @override
  String get deleteAccountRemovesGroups =>
      'Участие в группе и созданные вами группы';

  @override
  String get deleteAccountRemovesProfile => 'Профиль и настройки';

  @override
  String get deleteAccountRemovesModules =>
      'Объявления в Маркетплейсе, брони комнаты с пианино и заявки в Событиях';

  @override
  String get deleteAccountFinalTitle => 'Последнее подтверждение';

  @override
  String get deleteAccountTypePrompt => 'Чтобы подтвердить удаление, введите:';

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
  String get deleteAccountPasswordTitle =>
      'Введите пароль, чтобы удалить аккаунт';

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
  String get syncing => 'Синхронизация';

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
  String get experienceLevel => 'Уровень опыта';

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
  String get noCoursesAvailable => 'Нет доступных курсов.';

  @override
  String get selectCourse => 'Выберите курс';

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
  String get noCoursesYet => 'Курсов пока нет';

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
  String get friendJoinPrompt =>
      'Ваш друг может присоединиться, введя название вашей группы в строку поиска.';

  @override
  String get enterTimeFirst => 'Сначала введите время';

  @override
  String get nothingToSave => 'Нечего сохранять';

  @override
  String get maxTimeCapped => 'Самая длинная сессия: 3 ч';

  @override
  String get studiedLabel => 'Изучено';

  @override
  String get goalsUpdated => 'Цели обновлены';

  @override
  String get studiedToday => 'Изучено сегодня';

  @override
  String get studiedThisWeek => 'Изучено на этой неделе';

  @override
  String get studiedThisMonth => 'Изучено в этом месяце';

  @override
  String get studiedThisYear => 'Изучено в этом году';

  @override
  String get studiedOverall => 'Изучено всего';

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
  String get longBreakShorter => 'Сократить длинный перерыв';

  @override
  String get longBreakLonger => 'Увеличить длинный перерыв';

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
  String get expLevel1 => 'Полный новичок';

  @override
  String get expLevel2 => 'Знаю основы';

  @override
  String get expLevel3 => 'Уверенно владею предметом';

  @override
  String get expLevel4 => 'Продвинутый уровень знаний';

  @override
  String get expLevel5 => 'Широкий опыт';

  @override
  String get expLevelDefault => 'Уверенно';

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
  String get joinGroup => 'Присоедиться';

  @override
  String get groupName => 'Название группы';

  @override
  String get description => 'Описание';

  @override
  String get privacy => 'Конфиденциальность';

  @override
  String get public => 'Публичная';

  @override
  String get private => 'Приватная';

  @override
  String get accessCode => 'Код доступа';

  @override
  String get members => 'Участники';

  @override
  String get leaveGroup => 'Покинуть группу';

  @override
  String get deleteGroup => 'Удалить группу';

  @override
  String get groupSettings => 'Настройки группы';

  @override
  String get noGroupsYet => 'Вы еще не состоите ни в одной группе';

  @override
  String get noSearchResults => 'Группы не найдены.';

  @override
  String get groupsEmpty => 'Вы пока не состоите в группе.';

  @override
  String get publicGroupsEmpty => 'Публичных групп пока нет.';

  @override
  String get groupsLoadError => 'Не удалось загрузить группы.';

  @override
  String get createOrJoinPrompt =>
      'Создайте новую группу или присоединитесь к существующей, чтобы сотрудничать с другими';

  @override
  String get signInPrompt => 'Войдите, чтобы исследовать группы.';

  @override
  String errorLoadingMemberships(String error) {
    return 'Ошибка загрузки членства: $error';
  }

  @override
  String get findPublicGroupHint => 'Найти группу...';

  @override
  String get searchResults => 'Результаты поиска';

  @override
  String get joinedSuccessfully => 'Вы успешно вступили в группу';

  @override
  String get joinedPrivateSuccessfully =>
      'Вы успешно вступили в закрытую группу';

  @override
  String joinGroupDialogTitle(String groupName) {
    return 'Вступить в $groupName';
  }

  @override
  String get joinGroupDialogMessage =>
      'Введите код доступа для входа в эту закрытую группу.';

  @override
  String get joinCodeHint => 'например, ABC123';

  @override
  String get publicGroups => 'Публичные группы';

  @override
  String get joinLimitReached =>
      'В день можно вступить не более чем в 10 групп. Попробуйте завтра.';

  @override
  String get joinTooManyAttempts =>
      'Слишком много попыток вступить в эту группу. Попробуйте позже.';

  @override
  String groupComplaint(String email) {
    return 'Пожаловаться на группу: $email';
  }

  @override
  String joinError(String error) {
    return 'Не удалось вступить в группу: $error';
  }

  @override
  String get noDescription => 'Описание отсутствует.';

  @override
  String membersCount(int count) {
    return 'Участников: $count';
  }

  @override
  String get yourGroup => 'Ваша группа';

  @override
  String get administrator => 'Админ';

  @override
  String get memberLabel => 'Участник';

  @override
  String get unableToLoadGroup => 'Не удалось загрузить данные группы';

  @override
  String get checkConnection => 'Пожалуйста, проверьте интернет-соединение';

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
  String get codeRequired => 'Код обязателен';

  @override
  String get codeJoinPrompt => 'Этот код нужен новым участникам для входа.';

  @override
  String get onlyAdminVisibility =>
      'Только администраторы могут менять настройки.';

  @override
  String get saving => 'Сохранение...';

  @override
  String get saveChanges => 'Сохранить изменения';

  @override
  String get membersTitle => 'Участники';

  @override
  String get unableToLoadMembers => 'Не удалось загрузить список участников';

  @override
  String get checkConnectionTryAgain =>
      'Пожалуйста, проверьте соединение и попробуйте снова';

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
  String get memberRemoved => 'Участник удален';

  @override
  String get groupUpdated => 'Группа обновлена';

  @override
  String failedToUpdateGroup(String error) {
    return 'Ошибка обновления группы: $error';
  }

  @override
  String failedToDeleteGroup(String error) {
    return 'Ошибка удаления группы: $error';
  }

  @override
  String failedToLeaveGroup(String error) {
    return 'Ошибка выхода из группы: $error';
  }

  @override
  String failedToRemoveMember(String error) {
    return 'Ошибка удаления участника: $error';
  }

  @override
  String get groupCodeLabel => 'Код группы';

  @override
  String get dailyGoal => 'В день';

  @override
  String get hUnit => 'ч';

  @override
  String get mUnit => 'м';

  @override
  String get sUnit => 'с';

  @override
  String errorLoadingLeaderboard(String error) {
    return 'Ошибка загрузки таблицы лидеров: $error';
  }

  @override
  String get courseHiddenFromLeaderboard => 'Курс скрыт из таблицы лидеров';

  @override
  String get courseVisibleInLeaderboard => 'Курс виден в таблице лидеров';

  @override
  String get hideFromLeaderboard => 'Скрыть из таблицы лидеров';

  @override
  String get unhideFromLeaderboard => 'Показать в таблице лидеров';

  @override
  String get noDataAvailable => 'Нет данных за этот период';

  @override
  String get groupLeaderboard => 'Таблица лидеров';

  @override
  String rankLabel(int rank) {
    return '#$rank';
  }

  @override
  String failedToLoadUserData(String error) {
    return 'Ошибка загрузки данных пользователя: $error';
  }

  @override
  String get sun => 'Вс';

  @override
  String get mon => 'Пн';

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
  String get reflection => 'Заметка';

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
  String get leaveGroupMessage => 'Вы уверены, что хотите покинуть эту группу?';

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
  String get makeAdmin => 'Сделать администратором';

  @override
  String get removeAdmin => 'Снять администратора';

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
  String get demoteTooltip => 'Понизить до участника';

  @override
  String get makeAdminTooltip => 'Сделать администратором';

  @override
  String get cannotEnterFutureTime => 'Вы не можете вводить время в будущем.';

  @override
  String get startTimeLaterThanEndTime =>
      'Время начала не может быть позже времени окончания.';

  @override
  String timeAddedToCourse(String courseName) {
    return 'Время добавлено в $courseName';
  }

  @override
  String get currentDay => 'Сегодня';

  @override
  String get thisWeekShort => 'Эта неделя';

  @override
  String get thisMonthShort => 'Этот месяц';

  @override
  String get thisYearShort => 'Этот год';

  @override
  String get overall => 'Всё время';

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
  String get yourName => 'Ваше имя';

  @override
  String get addPersonalGoal => 'Добавьте личную цель';

  @override
  String get nameLabel => 'Имя';

  @override
  String get nameRequired => 'Имя обязательно';

  @override
  String get majorLabel => 'Специальность';

  @override
  String get majorRequired => 'Специальность обязательна';

  @override
  String get contactLabel => 'Как с вами связаться';

  @override
  String get contactHint => 'напр., телефон или ник в tg';

  @override
  String get personalGoalLabel => 'Личная цель';

  @override
  String get personalGoalHint => 'напр., Стать лучше';

  @override
  String get chooseAvatar => 'Выберите аватар';

  @override
  String get photoLibraryUnavailable => 'Библиотека фото недоступна';

  @override
  String get iconColor => 'Цвет иконки';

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
  String get timeFormatHint => 'ЧЧ:ММ:СС';

  @override
  String get addCourseFirst => 'Сначала добавьте курс';

  @override
  String invalidTimeFormat(String format) {
    return 'Введите время как $format';
  }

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
      'Отображаемое имя может содержать только буквы и цифры.';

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
  String get sessionNotesHint => 'Добавьте заметки к этой сессии';

  @override
  String get notesSaved => 'Заметки сохранены';

  @override
  String get failedToPrepareData => 'Не удалось подготовить данные.';

  @override
  String sessionFinished(String duration) {
    return 'Занятие завершено: $duration';
  }

  @override
  String get whatDidYouWorkOn => 'Над чем вы работали?';

  @override
  String failedToSaveReflection(String error) {
    return 'Не удалось сохранить заметку: $error';
  }

  @override
  String get skip => 'Пропустить';

  @override
  String get noStreakYet => 'Серии пока нет';

  @override
  String homeTourTip(int step, int total) {
    return 'Подсказка $step из $total';
  }

  @override
  String get homeTourStreakTitle => 'Ваша серия';

  @override
  String get homeTourStreakBody =>
      'Каждый день учёбы добавляет один. Первая сессия начнёт серию.';

  @override
  String get homeTourWidgetsTitle => 'Ваши виджеты';

  @override
  String get homeTourWidgetsBody =>
      'Каждый виджет показывает часть вашего дня. Нажмите, чтобы открыть.';

  @override
  String get homeTourHoldTitle => 'Настройте главную';

  @override
  String get homeTourHoldBody =>
      'Удерживайте этот виджет, затем перетащите его на новое место.';

  @override
  String get homeTourMoveTitle => 'Теперь переместите';

  @override
  String get homeTourMoveBody =>
      'Перетащите виджет на новое место и отпустите.';

  @override
  String get homeTourAddTitle => 'Добавьте виджет';

  @override
  String get homeTourAddBody =>
      'Нажмите + и выберите виджет в галерее. Главную можно изменить в любой момент.';

  @override
  String get homeTourKeepHolding => 'Удерживайте, пока кольцо не заполнится.';

  @override
  String get homeTourNotMoved =>
      'Виджет на том же месте. Перетащите его на другой виджет.';

  @override
  String get homeTourMoveForMe => 'Переместить этот виджет за меня';

  @override
  String get homeTourClosed =>
      'Подсказки закрыты. Кнопка «Изменить главную» находится под виджетами.';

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
  String get nudgeSent => 'Уведомление отправлено.';

  @override
  String failedToSendNudge(String error) {
    return 'Не удалось отправить уведомление: $error';
  }

  @override
  String get cannotNudgeSelf => 'Вы не можете подтолкнуть самого себя.';

  @override
  String get userProhibitedNudge => 'Этот пользователь отключил уведомления.';

  @override
  String get leaderboardHintMessage =>
      '• Вы можете нажать на любого пользователя в таблице лидеров, чтобы просмотреть его время обучения.\n• Нажмите на иконку руки рядом с аватаркой участника, чтобы подтолкнуть его.';

  @override
  String get habitsNavLabel => 'Привычки';

  @override
  String get habitStatistics => 'Статистика привычек';

  @override
  String get habitsTabProgress => 'Прогресс';

  @override
  String get habitsTabList => 'Мои привычки';

  @override
  String get habitsPleaseSignIn => 'Пожалуйста, войдите';

  @override
  String get habitsEmptyToday => 'На сегодня ничего не запланировано.';

  @override
  String get habitsEmptyDay => 'На этот день ничего не запланировано.';

  @override
  String habitsListError(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get habitsEmptyListTitle => 'Пока нет привычек.';

  @override
  String get habitsAddHabit => 'Добавить привычку';

  @override
  String get habitsEmptyListCta => 'Создать первую';

  @override
  String get habitRequirementMarkDone => 'Отметить выполненным';

  @override
  String habitRequirementToday(String current, String target, String unit) {
    return '$current / $target $unit сегодня';
  }

  @override
  String habitRequirementTodayNoUnit(String current, String target) {
    return '$current / $target сегодня';
  }

  @override
  String get habitFrequencyEveryDay => 'Каждый день';

  @override
  String get habitFrequencySpecificMonth => 'Определенные дни месяца';

  @override
  String get habitFrequencySpecificDates => 'Конкретные даты';

  @override
  String habitFrequencyDaysLabel(String days) {
    return 'Дни: $days';
  }

  @override
  String habitFrequencyInterval(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'дней',
      many: 'дней',
      few: 'дня',
      one: 'день',
    );
    return 'Каждые $days $_temp0';
  }

  @override
  String habitFrequencyTimesPerPeriod(int count, String period) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раз в $period',
      many: '$count раз в $period',
      few: '$count раза в $period',
      one: '$count раз в $period',
    );
    return '$_temp0';
  }

  @override
  String get habitPeriodWeek => 'Неделя';

  @override
  String get habitPeriodMonth => 'Месяц';

  @override
  String get habitPeriodYear => 'Год';

  @override
  String get habitDailyOverview => 'Ежедневный обзор';

  @override
  String get habitNoHabitsThisDay => 'В этот день привычек не выполнено.';

  @override
  String get habitMinutesShort => 'мин';

  @override
  String get habitLogSetTotal => 'Задать итог';

  @override
  String get habitLogAddMore => 'Добавить';

  @override
  String get habitUpdateProgress => 'Обновить прогресс';

  @override
  String get habitLogSetValueTitle => 'Установить значение';

  @override
  String get habitClearTime => 'Сбросить время';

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
  String habitGoalLabel(String goal) {
    return 'Цель: $goal';
  }

  @override
  String get habitCreateTitle => 'Создать новую привычку';

  @override
  String get habitTrackingTitle => 'Тип отслеживания';

  @override
  String get habitExplainHabit => 'Опишите привычку';

  @override
  String get habitNameLabel => 'Название привычки';

  @override
  String get habitNameHint => '';

  @override
  String get habitCategoryLabel => 'Категория';

  @override
  String get habitCategoryNew => 'Новая категория';

  @override
  String get habitCategoryNameLabel => 'Название категории';

  @override
  String get habitCategoryNameHint => 'например, чтение';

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
  String get habitYesNo => 'Да / Нет';

  @override
  String get habitNumeric => 'Числовой';

  @override
  String get habitTime => 'Время';

  @override
  String get habitTrackingYesNoDescription =>
      'Отмечайте, выполнена привычка или нет.';

  @override
  String get habitTrackingNumericDescription =>
      'Задайте конкретное число на каждый день.';

  @override
  String get habitTrackingTimeDescription =>
      'Задайте длительность как ежедневную цель.';

  @override
  String get habitComparatorAtLeast => 'Не менее';

  @override
  String get habitComparatorLessThan => 'Меньше чем';

  @override
  String get habitComparatorExactly => 'Ровно';

  @override
  String get habitComparatorAny => 'Любое значение';

  @override
  String get habitValueLabel => 'Значение';

  @override
  String get habitUnitLabel => 'Единица';

  @override
  String get habitUnitHint => 'Единица, например страницы';

  @override
  String get habitPerDay => 'в день';

  @override
  String get habitTimeLabel => 'часы : минуты : секунды';

  @override
  String get habitTimePlaceholder => '00:00:00';

  @override
  String get habitFrequencyPrompt => 'Выберите, как часто повторять привычку';

  @override
  String get habitFrequencySpecificTitle => 'Определенные дни';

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
  String get habitFrequencyTimesPerPeriodTitle => 'Дней за период';

  @override
  String get habitFrequencyTimesPerPeriodDescription =>
      'Укажите, сколько дней в неделю, месяц или год.';

  @override
  String get habitTimesPerLabel => 'раз(а) в';

  @override
  String get habitFrequencyWorkRestTitle => 'Работа / Отдых';

  @override
  String get habitFrequencyWorkRestDescription =>
      'Задайте повторяющийся цикл. Работа: дни, когда вы выполняете привычку. Отдых: дни без неё.';

  @override
  String get habitWorkLabel => 'Работа';

  @override
  String get habitRestLabel => 'Отдых';

  @override
  String get habitChooseTimeRangeTitle => 'Выберите период начала';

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
  String get habitForever => 'Бессрочно';

  @override
  String get habitAddDateAction => 'Добавить дату';

  @override
  String get habitScheduleTitle => 'Расписание';

  @override
  String get habitFrequencySectionTitle => 'Частота';

  @override
  String get habitSelectDatePlaceholder => 'Выбрать';

  @override
  String get habitDeleteTitle => 'Удалить привычку?';

  @override
  String get habitDeleteMessage => 'Это действие нельзя отменить.';

  @override
  String get habitEditTitle => 'Изменить';

  @override
  String get habitGeneralSection => 'Основное';

  @override
  String get habitAdvancedSection => 'Дополнительно';

  @override
  String get habitConnectCourse => 'Связать курс';

  @override
  String get habitCourseSyncHint =>
      'Прогресс синхронизируется, когда вы занимаетесь по этим курсам.';

  @override
  String get habitCourseNumericWarning =>
      'Переключитесь на Да/Нет или Время, чтобы подключить курсы.';

  @override
  String get habitReminderDisabledTitle => 'Напоминания';

  @override
  String get habitReminderDisabledSubtitle => 'Скоро';

  @override
  String get habitArchiveTitle => 'Архивировать привычку';

  @override
  String get habitArchivedLabel => 'В архиве';

  @override
  String get habitResetProgressTitle => 'Сбросить прогресс';

  @override
  String get habitResetProgressSubtitle => 'Удаляет всю историю';

  @override
  String get habitResetProgressConfirmTitle => 'Сбросить прогресс привычки?';

  @override
  String get habitResetProgressConfirmMessage =>
      'Вся история выполнения этой привычки удалится.';

  @override
  String get habitUnarchived => 'Привычка разархивирована';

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
  String get habitUnarchiveAction => 'Разархивировать';

  @override
  String get archivedHabitsTitle => 'Архивированные';

  @override
  String get archivedHabitsEmpty => 'Нет архивированных привычек';

  @override
  String get habitsCalendarTitle => 'Календарь';

  @override
  String get habitTimeHourShort => 'Ч';

  @override
  String get habitTimeMinuteShort => 'М';

  @override
  String get habitTimeSecondShort => 'С';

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
  String get habitResetProgressMessage =>
      'Вся история этой привычки будет удалена. Это действие нельзя отменить.';

  @override
  String get habitResetProgressAction => 'Сбросить';

  @override
  String get habitFrequencyRepeatsTitle => 'Повторы';

  @override
  String habitFrequencyEveryXDays(int count) {
    return 'Каждые $count дн.';
  }

  @override
  String get habitDragToCategorize => 'Перетащите для распределения';

  @override
  String get habitStatsEmptyState =>
      'Привычек не найдено. Добавьте привычку, чтобы начать отслеживать прогресс. Это круто, поверьте!';

  @override
  String get habitStatsCompletionRate => 'Процент выполнения';

  @override
  String get habitStatsCompleted => 'Выполнено';

  @override
  String get habitStatsMissed => 'Пропущено';

  @override
  String get habitReportDownload => 'Скачать отчет';

  @override
  String get habitReportTitle => 'Скачать отчет';

  @override
  String get habitReportDownloadAction => 'Скачать';

  @override
  String get shareFile => 'Поделиться файлом';

  @override
  String habitReportSaved(String path) {
    return 'Сохранено: $path';
  }

  @override
  String habitReportFileName(String month, int year) {
    return 'привычки_${month}_$year';
  }

  @override
  String habitReportFailed(String error) {
    return 'Ошибка экспорта: $error';
  }

  @override
  String get csvDay => 'День';

  @override
  String get csvTotalCompleted => 'Итого выполнено';

  @override
  String get csvTarget => 'Цель';

  @override
  String get csvRate => 'Процент';

  @override
  String get exportFormat => 'Формат экспорта';

  @override
  String get exportFormatCSV => 'CSV';

  @override
  String get exportFormatExcel => 'Excel';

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
  String get habitWeeksAgo => 'недель назад';

  @override
  String get habitWeekCurrent => 'Эта неделя';

  @override
  String get habitCategoryTaken => 'Такая категория уже есть';

  @override
  String get habitUndo => 'Отменить';

  @override
  String get habitNothingDue => 'На этот день ничего нет';

  @override
  String get habitReorder => 'Изменить порядок привычек';

  @override
  String get habitArchive => 'В архив';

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
  String get habitDeleteBody =>
      'История тоже удалится. В архиве она сохранится.';

  @override
  String get habitDeleteArchivedBody => 'История тоже удалится.';

  @override
  String habitWasArchived(String name) {
    return '«$name» в архиве';
  }

  @override
  String habitWasRestored(String name) {
    return 'Привычка «$name» возвращена';
  }

  @override
  String habitWasDeleted(String name) {
    return 'Привычка «$name» удалена';
  }

  @override
  String habitWasReset(String name) {
    return 'Прогресс «$name» сброшен';
  }

  @override
  String habitAdded(String name) {
    return 'Привычка «$name» добавлена';
  }

  @override
  String habitAddedFirstOn(String date) {
    return 'Добавлено, первый раз $date';
  }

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
  String get habitStreak => 'Серия';

  @override
  String get habitBest => 'Рекорд';

  @override
  String get habitKept => 'Выполнено';

  @override
  String get habitKeptNew => 'Новая';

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
  String get habitTimesPerPeriod => 'Сколько раз за период';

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
  String habitDayShare(String day, int done, int total) {
    return '$day, сделано $done из $total';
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
  String get joinCodeTooShort => 'Используйте не меньше 8 символов.';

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
  String get studySeeAll => 'Показать все';

  @override
  String get studyNoSessions => 'Сессий пока нет';

  @override
  String courseStudied(String label, String time) {
    return '$label: $time';
  }

  @override
  String get courseNotStudiedToday => 'Сегодня не занимались';

  @override
  String courseWeekProgress(String done, String goal) {
    return '$done из $goal за неделю';
  }

  @override
  String courseDayProgress(String done, String goal) {
    return '$done из $goal сегодня';
  }

  @override
  String courseGoalOf(String goal) {
    return 'из $goal';
  }

  @override
  String get courseSetGoal => 'Задать цель на неделю';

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
  String get sessionNoteTitle => 'Заметка';

  @override
  String get sessionTitle => 'Сессия';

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
  String statsFirst(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Ваша первая неделя',
      'month': 'Ваш первый месяц',
      'other': 'Ваш первый год',
    });
    return '$_temp0';
  }

  @override
  String get statsAverageDay => 'В среднем за день';

  @override
  String get statsBestNone => 'Пока нет';

  @override
  String get statsCalendar => 'Дни учёбы';

  @override
  String get navCampus => 'Кампус';

  @override
  String get settingsTooltip => 'Настройки';

  @override
  String get aboutTitle => 'О приложении';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get contactSupport => 'Написать в поддержку';

  @override
  String get appVersion => 'Версия';

  @override
  String get linkOpenFailed => 'Не удалось открыть ссылку.';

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
  String get homeStudiedToday => 'Сегодня учились';

  @override
  String get homeNotStudiedToday => 'Сегодня ещё нет';

  @override
  String get homeStartStreak => 'Начните серию сегодня';

  @override
  String homeStudiedDays(int days) {
    return 'Занятия в $days из последних 7 дней';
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
  String get homeWidgetNewsInfo => 'Последние новости кампуса.';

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
  String get homeUpcomingHint =>
      'Здесь появятся брони и напоминания о событиях';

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
  String get moduleGradusSubtitle => 'Оценки и GPA по семестрам';

  @override
  String get gradesTitle => 'Оценки';

  @override
  String get gradesAdd => 'Добавить';

  @override
  String get gradesAddTitle => 'Новая оценка';

  @override
  String get gradesEditTitle => 'Изменить оценку';

  @override
  String get gradesDelete => 'Удалить оценку';

  @override
  String gradesDeleted(String name) {
    return 'Удалено: $name';
  }

  @override
  String get gradesUndo => 'Вернуть';

  @override
  String get gradesSaveFailed => 'Не удалось сохранить оценку.';

  @override
  String get gradesStillSyncing =>
      'Синхронизация ещё идёт, попробуйте чуть позже.';

  @override
  String get gradesNeedCredits =>
      'Чтобы вести оценки, укажите кредиты курса, не больше 24';

  @override
  String gradesEmpty(String credits) {
    return 'Оценок пока нет, $credits';
  }

  @override
  String gradesNoneGraded(String credits) {
    return 'Пока ничего не оценено, $credits';
  }

  @override
  String gradesPoints(String points, String credits) {
    return '$points балла, $credits';
  }

  @override
  String get gradesFinalLetter => 'Итоговая буква';

  @override
  String get gradesSetLetter => 'Указать итоговую букву';

  @override
  String get gradesRemoveLetter => 'Убрать букву';

  @override
  String gradesWeightOf(String weight) {
    return '$weight% оценки';
  }

  @override
  String gradesScoreOf(String score, String maximum) {
    return '$score из $maximum';
  }

  @override
  String get gradesNotYet => 'Пока нет';

  @override
  String gradesNeedOn(String percent, String work, String letter, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$percent% за «$work» сохранят $letter',
      one: '$percent% за «$work» сохранит $letter',
    );
    return '$_temp0';
  }

  @override
  String gradesNeedLeft(String percent, String letter, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$percent% за остальное сохранят $letter',
      one: '$percent% за остальное сохранит $letter',
    );
    return '$_temp0';
  }

  @override
  String gradesPassOn(String percent, String work, String letter, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$percent% за «$work» дадут $letter',
      one: '$percent% за «$work» даст $letter',
    );
    return '$_temp0';
  }

  @override
  String gradesPassLeft(String percent, String letter, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$percent% за остальное дадут $letter',
      one: '$percent% за остальное даст $letter',
    );
    return '$_temp0';
  }

  @override
  String gradesSafe(String letter) {
    return '$letter уже не потерять';
  }

  @override
  String get gradesNothingLeft => 'Всё уже оценено';

  @override
  String get gradesOutOfReach => 'Сдать курс уже не получится';

  @override
  String get gradesNameHint => 'Название, например Мидтерм 1';

  @override
  String get gradesName => 'Название';

  @override
  String get gradesScore => 'Баллы';

  @override
  String get gradesOutOf => 'Максимум';

  @override
  String get gradesWeight => 'Вес, %';

  @override
  String get gradesHintLater => 'Оставьте баллы пустыми, пока нет оценки';

  @override
  String get gradesHintFull => 'Вместе веса дают 100%';

  @override
  String gradesHintAfter(String weight) {
    return 'После этого останется $weight% оценки';
  }

  @override
  String gradesHintOver(String weight) {
    return 'Осталось только $weight% оценки';
  }

  @override
  String get gradesHintTaken => 'Все 100% оценки уже заняты';

  @override
  String gradesHintScore(String maximum) {
    return 'Баллы больше $maximum';
  }

  @override
  String get gradesHintZero => 'Вес и максимум должны быть больше 0';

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
  String get gpaAllSemesters => 'Все семестры';

  @override
  String get gpaCurrentSemester => 'Текущий семестр';

  @override
  String get gpaEditSemesters => 'Изменить семестры';

  @override
  String gpaSemesterFigures(String gpa, String credits) {
    return '$gpa за $credits';
  }

  @override
  String get gpaNoGrade => 'Нет оценки';

  @override
  String get gpaTargetNotSet => 'Не задана';

  @override
  String get gpaTargetClear => 'Убрать цель';

  @override
  String get gpaTargetHint => 'GPA не выше 4,00';

  @override
  String get gpaTargetRaise => 'Повысить на 0,01';

  @override
  String get gpaTargetLower => 'Понизить на 0,01';

  @override
  String homeGpaAboveTarget(String gap) {
    return 'На $gap выше цели';
  }

  @override
  String homeGpaBelowTarget(String gap) {
    return 'На $gap ниже цели';
  }

  @override
  String get homeGpaOnTarget => 'Ровно по цели';

  @override
  String get homeGpaTarget => 'Цель';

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
  String homeNewsNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count новой',
      many: '$count новых',
      few: '$count новые',
      one: '$count новая',
    );
    return '$_temp0';
  }

  @override
  String homeNewsMarkRead(String title) {
    return 'Отметить прочитанным: $title';
  }

  @override
  String get homeNewsSeeAll => 'Все новости';

  @override
  String get homeNewsCaughtUp => 'Всё прочитано';

  @override
  String homeNewsPosted(String day) {
    return 'Опубликовано $day';
  }

  @override
  String homeNewsPinnedPosted(String day) {
    return 'Закреплено, $day';
  }

  @override
  String get homeNewsToday => 'сегодня';

  @override
  String get homeNewsYesterday => 'вчера';

  @override
  String get homeExampleSemester => 'Осень 2026';

  @override
  String get homeExampleGrades => 'Анализ,Физика,Код,История,Алгебра,Химия';

  @override
  String get homeExampleGroup => 'Учебный клуб';

  @override
  String get homeExampleNames => 'Аружан,Данияр,Мади,Зарина';

  @override
  String get homeExampleNewsTitle => 'Расписание экзаменов готово';

  @override
  String get homeExampleNewsBody => 'Проверьте даты и аудитории экзаменов';

  @override
  String get moduleClavisTitle => 'Комната с пианино';

  @override
  String get moduleClavisSubtitle => 'Бронирование комнаты для занятий';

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
  String get eventsLinkTelegram => 'Привязать Telegram';

  @override
  String get eventsTelegramLinked => 'Telegram привязан.';

  @override
  String get eventsTelegramNotLinked => 'Telegram пока не привязан.';

  @override
  String get eventsTelegramFailed =>
      'Не удалось открыть Telegram. Попробуйте снова.';

  @override
  String eventsReminderBody(String title, String time) {
    return '$title начинается в $time.';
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
      'Мы удаляем объявления, нарушающие правила, и можем приостановить аккаунт. Пожаловаться можно из меню объявления.';

  @override
  String get communityRulesAccept => 'Принять';

  @override
  String get mutoCommunityRules => 'Правила сообщества';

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
      'Нажимая «Принять», вы соглашаетесь с условиями использования.';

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
  String get gradesSetCredits => 'Указать кредиты';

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
}
