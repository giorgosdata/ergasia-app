// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'Главная';

  @override
  String get jobs => 'Вакансии';

  @override
  String get chat => 'Чат';

  @override
  String get profile => 'Профиль';

  @override
  String get settings => 'Настройки';

  @override
  String get language => 'Язык';

  @override
  String get dash => '—';

  @override
  String get open => 'Открыто';

  @override
  String get newJobs => 'Новые вакансии';

  @override
  String get seeAll => 'Смотреть все';

  @override
  String get newGeneric => 'Новый';

  @override
  String newJobSnack(String title) {
    return 'Новая вакансия: $title';
  }

  @override
  String jobsNoAccess(String error) {
    return 'У меня нет доступа к вакансиям (правила): $error';
  }

  @override
  String get noTitle => '(Без названия)';

  @override
  String get filterCountry => 'Страна происхождения';

  @override
  String get filterJob => 'Работа';

  @override
  String get allFem => 'Все';

  @override
  String get allNeut => 'Все';

  @override
  String get clearFilters => 'Очистить';

  @override
  String usersCount(int count) {
    return '$count пользователей';
  }

  @override
  String get noUsersFoundWithFilters =>
      'Пользователи с этими фильтрами не найдены.';

  @override
  String get userGeneric => 'Пользователь';

  @override
  String get jobTypeHiring => '📢 Найм';

  @override
  String get jobTypeJobSeeking => '🔍 Поиск работы';

  @override
  String get statusPrivate => '🔒 Приватно';

  @override
  String get statusHiring => '📢 Найм';

  @override
  String get statusOpenToWork => '🔍 Открыт к работе';

  @override
  String get statusOpenToOpportunities => '🤝 Открыт к предложениям';

  @override
  String get statusNewInMarket => '🧭 Новичок на рынке труда';

  @override
  String get ctaSendMessage => 'Отправить сообщение';

  @override
  String get ctaHiring => 'Найм';

  @override
  String get ctaLookingForJob => 'Ищу работу';

  @override
  String get ctaNewInMarket => 'Новичок на рынке';

  @override
  String get ctaOpenToOpportunities => 'Открыт к возможностям';

  @override
  String get timeJustNow => 'только что';

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes мин назад';
  }

  @override
  String timeHoursAgo(int hours) {
    return '$hours часов назад';
  }

  @override
  String timeDaysAgo(int days) {
    return '$days дней назад';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return '$weeks недель назад';
  }

  @override
  String get notLoggedIn => 'Не авторизован';

  @override
  String profileCompletion(int percent) {
    return '$percent% заполнено';
  }

  @override
  String get email => 'Email';

  @override
  String get nickname => 'Псевдоним';

  @override
  String get age => 'Возраст';

  @override
  String get country => 'Страна происхождения';

  @override
  String get work => 'Работа';

  @override
  String get changeAvatar => 'Изменить аватар';

  @override
  String get editProfile => 'Редактировать профиль';

  @override
  String get logout => 'Выйти';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get helpSupport => 'Помощь / Поддержка';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountSubtitle => 'Это действие необратимо.';

  @override
  String get deleteAccountConfirm =>
      'Вы уверены, что хотите удалить свой аккаунт? Это нельзя отменить.';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String get accountDeleted => 'Аккаунт удалён.';

  @override
  String get deleteNeedsRecentLogin =>
      'По соображениям безопасности, пожалуйста, войдите снова и попробуйте ещё раз.';

  @override
  String get error => 'Ошибка';

  @override
  String get supportTitle => 'Поддержка';

  @override
  String get supportBody =>
      'Если вам нужна помощь, вы можете связаться с нами или прочитать руководство здесь.';

  @override
  String get supportDeleteHintTitle => 'Проблемы с удалением аккаунта?';

  @override
  String get supportDeleteHintBody =>
      'Если вы видите сообщение о необходимости недавнего входа, выйдите, войдите снова, а затем попробуйте удалить аккаунт.';

  @override
  String get supportPrivacyTitle => 'Конфиденциальность и данные';

  @override
  String get supportPrivacyBody =>
      'Ваши данные хранятся в безопасности. Вы можете удалить свой аккаунт в Настройках.';

  @override
  String get tapToCopy => 'нажмите для копирования';

  @override
  String get copiedToClipboard => 'Скопировано в буфер обмена';

  @override
  String get mapTitle => 'Карта';

  @override
  String get refresh => 'Обновить';

  @override
  String get distance => 'Расстояние';

  @override
  String get me => 'Вы';

  @override
  String mapHeaderSubtitle(int count, String km) {
    return '$count пользователей рядом • до $kmкм';
  }

  @override
  String mapRadiusHint(int km, int maxKm) {
    return 'Показывает пользователей до $km км (макс $maxKm км)';
  }

  @override
  String get statusPrivateShort => '🔒 Приватно';

  @override
  String get statusOpenShort => '🌍 Открыто';

  @override
  String get statusAvailableShort => '🔍 Доступен';

  @override
  String get statusNewShort => '🧭 Новый';

  @override
  String get statusHiringShort => '📢 Найм';

  @override
  String get tapForProfileHint =>
      'Нажмите для профиля • Метка имеет смещение для конфиденциальности ✅';

  @override
  String languageLabel(String lang) {
    return 'Язык: $lang';
  }

  @override
  String get saveUpper => 'СОХРАНИТЬ';

  @override
  String get save => 'Сохранить';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Редактировать';

  @override
  String get maxShort => 'МАКС';

  @override
  String get enterNickname => 'Введите псевдоним';

  @override
  String get nicknameTooShort => 'Не менее 2 символов';

  @override
  String get enterAge => 'Введите возраст';

  @override
  String get ageMustBeNumber => 'Возраст должен быть числом';

  @override
  String get ageMustBe18 => 'Вам должно быть 18 лет или больше';

  @override
  String get ageInvalid => 'Введите допустимый возраст';

  @override
  String get errNicknameRequired => 'Введите псевдоним';

  @override
  String get errNicknameMin2 => 'Не менее 2 символов';

  @override
  String get errAgeRequired => 'Введите возраст';

  @override
  String get errAgeMustBeNumber => 'Возраст должен быть числом';

  @override
  String get errAge18plus => 'Вам должно быть 18 лет или больше';

  @override
  String get errAgeInvalid => 'Введите допустимый возраст';

  @override
  String get selectJob => 'Выберите работу';

  @override
  String get selectCountry => 'Выберите страну';

  @override
  String get selectGender => 'Выберите пол';

  @override
  String get selectLanguages => 'Выберите языки';

  @override
  String get errPickJob => 'Выберите работу';

  @override
  String get errPickCountry => 'Выберите страну';

  @override
  String get errPickResidence => 'Выберите страну проживания';

  @override
  String get errPickGender => 'Выберите пол';

  @override
  String get errPickLanguages => 'Выберите хотя бы один язык';

  @override
  String get errPickWorkCountry => 'Выберите страну работы';

  @override
  String get errWorkCityRequired => 'Введите город работы';

  @override
  String get errCompanyRequired => 'Введите название компании';

  @override
  String get editProfileTitle => 'Редактировать профиль';

  @override
  String get otherDots => 'Другое…';

  @override
  String get customJob => 'Пользовательская работа';

  @override
  String get customJobHint => 'Напишите вашу работу';

  @override
  String get customJobRequired => 'Напишите вашу работу';

  @override
  String get customCountry => 'Пользовательская страна';

  @override
  String get customCountryHint => 'Напишите вашу страну';

  @override
  String get customCountryRequired => 'Напишите вашу страну';

  @override
  String get statusPickOne => 'Статус (выберите 1)';

  @override
  String get statusNone => '— Нет';

  @override
  String get statusPrivateSubtitle => 'Ваш статус скрыт от других';

  @override
  String get searchNicknameOrEmail => 'Искать псевдоним или email…';

  @override
  String get gender => 'Пол';

  @override
  String get genderMale => 'Мужской';

  @override
  String get genderFemale => 'Женский';

  @override
  String get genderOther => 'Другой';

  @override
  String get languages => 'Языки';

  @override
  String get spokenLanguages => 'Разговорные языки';

  @override
  String get workSection => 'Работа';

  @override
  String get worksNow => 'В настоящее время работает';

  @override
  String get companyHint => 'напр. Google, IKEA…';

  @override
  String get workCountryOptional => 'Страна работы';

  @override
  String get selectWorkCountry => 'Выберите страну работы';

  @override
  String get workCityOptional => 'Город / район работы';

  @override
  String get pastJobsTitle => 'Прошлые работы (макс 3)';

  @override
  String get pastJobsEmpty => 'Пока нет прошлых работ.';

  @override
  String pastJobsAddCount(int count) {
    return 'Добавить ($count/3)';
  }

  @override
  String get pastJobAddTitle => 'Добавить прошлую работу';

  @override
  String get pastJobEditTitle => 'Редактировать прошлую работу';

  @override
  String get pastJobFieldTitle => 'Должность';

  @override
  String get pastJobHintTitle => 'напр. Бариста';

  @override
  String get pastJobFieldSector => 'Сектор';

  @override
  String get pastJobHintSector => 'напр. Гостеприимство';

  @override
  String get pastJobFieldCountry => 'Страна';

  @override
  String get pastJobFieldCity => 'Город';

  @override
  String get pastJobHintCity => 'напр. Афины';

  @override
  String get company => 'Компания';

  @override
  String languagesPickerTitle(int count, int max) {
    return 'Языки ($count/$max)';
  }

  @override
  String get noChatsYet => 'У вас пока нет сообщений.';

  @override
  String get chatDeleteTitle => 'Удалить чат';

  @override
  String get chatDeleteBody => 'Хотите удалить только для себя или для всех?';

  @override
  String get chatDeleteOnlyMe => 'Только для меня';

  @override
  String get chatDeleteForAll => 'Для всех';

  @override
  String get confirmTitle => 'Вы уверены?';

  @override
  String get chatDeleteForAllConfirmBody =>
      'Это удалит чат для всех (навсегда).';

  @override
  String get jobMarketplace => 'Биржа труда';

  @override
  String jobMarketplaceCount(int count) {
    return '$count объявлений • Биржа труда';
  }

  @override
  String get jobsFilterAll => 'Все';

  @override
  String get jobsFilterHiring => '📢 Найм';

  @override
  String get jobsFilterJobSeek => '🔍 Поиск работы';

  @override
  String get jobsCategoryAll => 'Все';

  @override
  String get jobCategoryJobs => '💼 Работа';

  @override
  String get jobCategoryCollaboration => '🤝 Сотрудничество';

  @override
  String get jobCategoryTasks => '✅ Задачи';

  @override
  String get jobCategoryMiniJobs => '⚡ Мини-работы';

  @override
  String get jobsEmpty => 'Объявлений пока нет.';

  @override
  String get jobDeleteTitle => 'Удалить объявление?';

  @override
  String get jobDeleteBody => 'Вы уверены, что хотите его удалить?';

  @override
  String jobsByAuthor(String name) {
    return 'От: $name';
  }

  @override
  String get jobsMineBadge => 'Ваше';

  @override
  String get selectCountryOptional => 'Выберите страну (необязательно)';

  @override
  String get workCityAreaOptional => 'Город/район работы (необязательно)';

  @override
  String get notifyJobPosts => 'Уведомления о вакансиях';

  @override
  String get howItWorksBtn => 'Как это работает';

  @override
  String get termsOfService => 'Условия использования';

  @override
  String get completeProfileTitle => 'Заполните профиль';

  @override
  String get completeProfileSubtitle =>
      'Заполните обязательные поля, чтобы появиться в сообществе.';

  @override
  String get other => 'Другое…';

  @override
  String get searchCountry => 'Поиск страны…';

  @override
  String get pickCountry => 'Выберите страну';

  @override
  String get searchJob => 'Поиск работы…';

  @override
  String get pickJob => 'Выберите работу';

  @override
  String get job => 'Работа';

  @override
  String get loginTitle => 'Вход';

  @override
  String get password => 'Пароль';

  @override
  String get loginButton => 'Войти';

  @override
  String get googleSignIn => 'Продолжить с Google';

  @override
  String get captchaWrong => 'Неверный ответ';

  @override
  String get captchaRefresh => 'Новый вопрос';

  @override
  String get noAccount => 'Нет аккаунта?';

  @override
  String get registerBtn => 'Регистрация';

  @override
  String get registerTitle => 'Создать аккаунт';

  @override
  String get infoDemo => 'Инфо / Демо';

  @override
  String get welcomeTitle => 'Добро пожаловать!';

  @override
  String get demoChatTitle => 'Пример чата';

  @override
  String get continueBtn => 'Продолжить';

  @override
  String get closeBtn => 'Закрыть';

  @override
  String get jobsBannerTitle => 'Ищешь работу?';

  @override
  String get jobsBannerSubtitle => 'Смотри вакансии сейчас →';

  @override
  String get jobsBannerButton => 'Вакансии';

  @override
  String get lastSeenOffline => 'не в сети';

  @override
  String get lastSeenJustNow => 'был(а): только что';

  @override
  String lastSeenMinutes(int minutes) => 'был(а): $minutes мин назад';

  @override
  String lastSeenHours(int hours) => 'был(а): $hours ч назад';

  @override
  String lastSeenDays(int days) => 'был(а): $days дн назад';

  @override
  String get chatTyping => 'печатает…';

  @override
  String get chatToday => 'Сегодня';

  @override
  String get chatYesterday => 'Вчера';
  @override
  String get filterResidence => 'Страна проживания';

  @override
  String get workModeLabel => 'Режим работы';

  @override
  String get workModeRemote => 'Удалённо';

  @override
  String get workModeHybrid => 'Гибрид';

  @override
  String get workModeOnsite => 'На месте';

  @override
  String get jobTimerTitle => 'Job Ad Timer';

  @override
  String get jobTimerDisabled => 'Timer disabled';

  @override
  String get jobTimerRefresh => 'Обновляется через';


  @override
  String get msgActionsTitle => 'Сообщение';

  @override
  String get msgActionsSubtitle => 'Что хочешь сделать?';

  @override
  String get msgDeleteForMe => 'Удалить для меня';

  @override
  String get msgDeleteForAll => 'Удалить для всех';

  @override
  String get msgDeleteForAllTitle => 'Удалить для всех?';

  @override
  String get msgDeleteForAllBody => 'Это навсегда удалит сообщение для всех.';

  @override
  String get msgReportMessage => 'Пожаловаться на сообщение';

  @override
  String get reportUserAction => 'Пожаловаться на пользователя';

  @override
  String get reportTitle => 'Жалоба';

  @override
  String get reportReasonLabel => 'Причина';

  @override
  String get reportDetailsLabel => 'Подробности (необязательно)';

  @override
  String get reportSend => 'Отправить';

  @override
  String get reportSent => 'Жалоба отправлена.';

  @override
  String get errAlreadyReported => 'Вы уже отправили жалобу.';

  @override
  String get errReportLimit => 'Вы достигли лимита жалоб на сегодня (3).';

  @override
  String get errPermissionDenied => 'Это действие не разрешено.';

  @override
  String get errGeneric => 'Что-то пошло не так. Пожалуйста, попробуйте ещё раз.';

  @override
  String get chatMessageHint => 'Написать сообщение...';

  @override
  String get reportReasonSpam => 'Спам/Мошенничество';

  @override
  String get reportReasonHarassment => 'Домогательство';

  @override
  String get reportReasonHate => 'Язык ненависти/Расизм';

  @override
  String get reportReasonSexual => 'Сексуальный контент';

  @override
  String get reportReasonThreat => 'Угрозы/Насилие';

  @override
  String get reportReasonFake => 'Фейковый профиль';

  @override
  String get reportReasonOther => 'Другое';


  @override
  String get memberSince => 'Участник с';

  @override
  String get fullName => 'Имя пользователя';

  @override
  String get businessOwnerBannerTitle => '👑 Владелец бизнеса';

  @override
  String get businessOwnerBannerSubtitle => 'Ваш профиль отмечен как владелец бизнеса.';

  @override
  String get filters => 'Filters';

  @override
  String get apply => 'Apply';
  @override
  String get onlineStatus => 'Online';

  @override
  String get offlineStatus => 'Offline';

  @override
  String get lastSeenLabel => 'Last seen';

  @override
  String get locationShort => 'Loc';

  @override
  String get viewPost => '📋 View post';


  @override
  String get newMessage => 'New message';

  @override
  String get userNotFound => 'User not found.';

  @override
  String get jobPost => 'Job Post';

  @override
  String get jobPostNoLongerExists => 'This job post no longer exists.';

  @override
  String get translate => 'Translate';

  @override
  String get translating => 'Translating…';

  @override
  String get original => 'Original';

  @override
  String get alreadyInAppLanguage => 'Text is already in the app language.';

  @override
  String get jobAuthorNotFound => 'Could not find the post creator.';

  @override
  String get ownPost => 'This is your own post.';

  @override
  String get usageInstructions => 'Usage Instructions';

  @override
  String get iconsGuide => 'Icons guide';

  @override
  String get errEmailRequired => 'Enter email';

  @override
  String get errEmailInvalid => 'Invalid email';

  @override
  String get errPasswordRequired => 'Enter password';

  @override
  String get errPasswordMin6 => 'At least 6 characters';

  @override
  String errFieldRequired(String label) => 'Fill in: \$label';

  @override
  String get helpUsersListTitle => 'User list';

  @override
  String get helpUsersListBody =>
      'You can see all registered users. Tap on a user to see their full profile.';

  @override
  String get helpFiltersTitle => 'Search filters';

  @override
  String get helpFiltersBody =>
      'Use the filters (country / job) at the top of the list to quickly find what you\'re looking for.';

  @override
  String get helpNewBadgeTitle => 'NEW badge';

  @override
  String get helpNewBadgeBody =>
      'The red "NEW" appears next to the contact button when the user has an active hiring post.';

  @override
  String get helpTimerTitle => 'Post timer';

  @override
  String get helpTimerBody =>
      'A 1-hour countdown timer appears below the contact button for Hiring posts — shows how long until the next renewal.';

  @override
  String get helpSendMsgTitle => 'Send message';

  @override
  String get helpSendMsgBody =>
      'Tap the button next to any user to send them a message. A red dot on the Chat tab means you have unread messages.';

  @override
  String get helpJobPostsTitle => 'Job posts';

  @override
  String get helpJobPostsBody =>
      'From the Job Posts tab you can see all active posts or publish your own. A red dot on the tab means a new post.';

  @override
  String get helpMapTitle => 'Map';

  @override
  String get helpMapBody =>
      'From the Map tab you can see nearby users geographically.';

  @override
  String get helpProfileTitle => 'Profile & Settings';

  @override
  String get helpProfileBody =>
      'From the Profile tab you can edit your info, publish a post (Hiring / Job Seeking), enable or disable the timer, and change your settings.';
}
