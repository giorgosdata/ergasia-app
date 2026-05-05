// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'Начало';

  @override
  String get jobs => 'Работа';

  @override
  String get chat => 'Чат';

  @override
  String get profile => 'Профил';

  @override
  String get settings => 'Настройки';

  @override
  String get language => 'Език';

  @override
  String get dash => '—';

  @override
  String get open => 'Отворено';

  @override
  String get newJobs => 'Нови обяви за работа';

  @override
  String get seeAll => 'Виж всички';

  @override
  String get newGeneric => 'Ново';

  @override
  String newJobSnack(String title) {
    return 'Нова обява за работа: $title';
  }

  @override
  String jobsNoAccess(String error) {
    return 'Нямам достъп до обявите за работа (правила): $error';
  }

  @override
  String get noTitle => '(Без заглавие)';

  @override
  String get filterCountry => 'Страна на произход';

  @override
  String get filterJob => 'Работа';

  @override
  String get allFem => 'Всички';

  @override
  String get allNeut => 'Всички';

  @override
  String get clearFilters => 'Изчисти';

  @override
  String usersCount(int count) {
    return '$count потребители';
  }

  @override
  String get noUsersFoundWithFilters =>
      'Няма намерени потребители с тези филтри.';

  @override
  String get userGeneric => 'Потребител';

  @override
  String get jobTypeHiring => '📢 Наемане';

  @override
  String get jobTypeJobSeeking => '🔍 Търсене на работа';

  @override
  String get statusPrivate => '🔒 Поверително';

  @override
  String get statusHiring => '📢 Наемане';

  @override
  String get statusOpenToWork => '🔍 Отворен за работа';

  @override
  String get statusOpenToOpportunities => '🤝 Отворен за предложения';

  @override
  String get statusNewInMarket => '🧭 Нов на пазара на труда';

  @override
  String get ctaSendMessage => 'Изпрати съобщение';

  @override
  String get ctaHiring => 'Наемане';

  @override
  String get ctaLookingForJob => 'Търся работа';

  @override
  String get ctaNewInMarket => 'Нов на пазара';

  @override
  String get ctaOpenToOpportunities => 'Отворен за възможности';

  @override
  String get timeJustNow => 'току-що';

  @override
  String timeMinutesAgo(int minutes) {
    return 'преди $minutes мин.';
  }

  @override
  String timeHoursAgo(int hours) {
    return 'преди $hours часа';
  }

  @override
  String timeDaysAgo(int days) {
    return 'преди $days дни';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return 'преди $weeks седмици';
  }

  @override
  String get notLoggedIn => 'Не е влязъл в профила';

  @override
  String profileCompletion(int percent) {
    return '$percent% завършен';
  }

  @override
  String get email => 'Имейл';

  @override
  String get nickname => 'Прякор';

  @override
  String get age => 'Възраст';

  @override
  String get country => 'Страна на произход';

  @override
  String get work => 'Работа';

  @override
  String get changeAvatar => 'Смяна на аватар';

  @override
  String get editProfile => 'Редактиране на профила';

  @override
  String get logout => 'Изход';

  @override
  String get privacyPolicy => 'Политика за поверителност';

  @override
  String get helpSupport => 'Помощ / Поддръжка';

  @override
  String get deleteAccount => 'Изтриване на акаунт';

  @override
  String get deleteAccountSubtitle => 'Това действие е постоянно.';

  @override
  String get deleteAccountConfirm =>
      'Сигурни ли сте, че искате да изтриете акаунта си? Това не може да бъде отменено.';

  @override
  String get cancel => 'Отказ';

  @override
  String get delete => 'Изтрий';

  @override
  String get accountDeleted => 'Акаунтът е изтрит.';

  @override
  String get deleteNeedsRecentLogin =>
      'По причини за сигурност, моля влезте отново и опитайте пак.';

  @override
  String get error => 'Грешка';

  @override
  String get supportTitle => 'Поддръжка';

  @override
  String get supportBody =>
      'Ако имате нужда от помощ, можете да се свържете с нас или да прочетете ръководството тук.';

  @override
  String get supportDeleteHintTitle => 'Проблеми с изтриването на акаунта?';

  @override
  String get supportDeleteHintBody =>
      'Ако видите съобщение за необходимост от скорошно влизане, излезте, влезте отново и след това опитайте да изтриете акаунта.';

  @override
  String get supportPrivacyTitle => 'Поверителност и данни';

  @override
  String get supportPrivacyBody =>
      'Данните ви се съхраняват сигурно. Можете да изтриете акаунта си от Настройки.';

  @override
  String get tapToCopy => 'докоснете за копиране';

  @override
  String get copiedToClipboard => 'Копирано в клипборда';

  @override
  String get mapTitle => 'Карта';

  @override
  String get refresh => 'Опресни';

  @override
  String get distance => 'Разстояние';

  @override
  String get me => 'Вие';

  @override
  String mapHeaderSubtitle(int count, String km) {
    return '$count потребители наблизо • до $kmкм';
  }

  @override
  String mapRadiusHint(int km, int maxKm) {
    return 'Показва потребители до $km км (макс $maxKm км)';
  }

  @override
  String get statusPrivateShort => '🔒 Поверително';

  @override
  String get statusOpenShort => '🌍 Отворено';

  @override
  String get statusAvailableShort => '🔍 Наличен';

  @override
  String get statusNewShort => '🧭 Нов';

  @override
  String get statusHiringShort => '📢 Наемане';

  @override
  String get tapForProfileHint =>
      'Докоснете за профил • Щифтът има поверително отклонение ✅';

  @override
  String languageLabel(String lang) {
    return 'Език: $lang';
  }

  @override
  String get saveUpper => 'ЗАПАЗИ';

  @override
  String get save => 'Запази';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Редактирай';

  @override
  String get maxShort => 'МАКС';

  @override
  String get enterNickname => 'Въведете прякор';

  @override
  String get nicknameTooShort => 'Поне 2 символа';

  @override
  String get enterAge => 'Въведете възраст';

  @override
  String get ageMustBeNumber => 'Възрастта трябва да е число';

  @override
  String get ageMustBe18 => 'Трябва да сте на 18 години или повече';

  @override
  String get ageInvalid => 'Въведете валидна възраст';

  @override
  String get errNicknameRequired => 'Въведете прякор';

  @override
  String get errNicknameMin2 => 'Поне 2 символа';

  @override
  String get errAgeRequired => 'Въведете възраст';

  @override
  String get errAgeMustBeNumber => 'Възрастта трябва да е число';

  @override
  String get errAge18plus => 'Трябва да сте на 18 години или повече';

  @override
  String get errAgeInvalid => 'Въведете валидна възраст';

  @override
  String get selectJob => 'Изберете работа';

  @override
  String get selectCountry => 'Изберете държава';

  @override
  String get selectGender => 'Изберете пол';

  @override
  String get selectLanguages => 'Изберете езици';

  @override
  String get errPickJob => 'Изберете работа';

  @override
  String get errPickCountry => 'Изберете държава';

  @override
  String get errPickResidence => 'Изберете държава на пребиваване';

  @override
  String get errPickGender => 'Изберете пол';

  @override
  String get errPickLanguages => 'Изберете поне един език';

  @override
  String get errPickWorkCountry => 'Изберете държава на работа';

  @override
  String get errWorkCityRequired => 'Въведете град на работа';

  @override
  String get errCompanyRequired => 'Въведете名е на компанията';

  @override
  String get editProfileTitle => 'Редактиране на профила';

  @override
  String get otherDots => 'Друго…';

  @override
  String get customJob => 'Персонализирана работа';

  @override
  String get customJobHint => 'Напишете вашата работа';

  @override
  String get customJobRequired => 'Напишете вашата работа';

  @override
  String get customCountry => 'Персонализирана държава';

  @override
  String get customCountryHint => 'Напишете вашата държава';

  @override
  String get customCountryRequired => 'Напишете вашата държава';

  @override
  String get statusPickOne => 'Статус (изберете 1)';

  @override
  String get statusNone => '— Няма';

  @override
  String get statusPrivateSubtitle => 'Статусът ви е скрит от другите';

  @override
  String get searchNicknameOrEmail => 'Търсене по прякор или имейл…';

  @override
  String get gender => 'Пол';

  @override
  String get genderMale => 'Мъж';

  @override
  String get genderFemale => 'Жена';

  @override
  String get genderOther => 'Друго';

  @override
  String get languages => 'Езици';

  @override
  String get spokenLanguages => 'Говорими езици';

  @override
  String get workSection => 'Работа';

  @override
  String get worksNow => 'Работи в момента';

  @override
  String get companyHint => 'напр. Google, IKEA…';

  @override
  String get workCountryOptional => 'Държава на работа';

  @override
  String get selectWorkCountry => 'Изберете държава на работа';

  @override
  String get workCityOptional => 'Град / район на работа';

  @override
  String get pastJobsTitle => 'Минали работи (макс 3)';

  @override
  String get pastJobsEmpty => 'Все още няма минали работи.';

  @override
  String pastJobsAddCount(int count) {
    return 'Добави ($count/3)';
  }

  @override
  String get pastJobAddTitle => 'Добави минала работа';

  @override
  String get pastJobEditTitle => 'Редактирай миналата работа';

  @override
  String get pastJobFieldTitle => 'Длъжност';

  @override
  String get pastJobHintTitle => 'напр. Бариста';

  @override
  String get pastJobFieldSector => 'Сектор';

  @override
  String get pastJobHintSector => 'напр. Хотелиерство';

  @override
  String get pastJobFieldCountry => 'Държава';

  @override
  String get pastJobFieldCity => 'Град';

  @override
  String get pastJobHintCity => 'напр. Атина';

  @override
  String get company => 'Компания';

  @override
  String languagesPickerTitle(int count, int max) {
    return 'Езици ($count/$max)';
  }

  @override
  String get noChatsYet => 'Все още нямате съобщения.';

  @override
  String get chatDeleteTitle => 'Изтриване на чат';

  @override
  String get chatDeleteBody =>
      'Искате ли да го изтриете само за вас или за всички?';

  @override
  String get chatDeleteOnlyMe => 'Само за мен';

  @override
  String get chatDeleteForAll => 'За всички';

  @override
  String get confirmTitle => 'Сигурни ли сте?';

  @override
  String get chatDeleteForAllConfirmBody =>
      'Това ще изтрие чата за всички (постоянно).';

  @override
  String get jobMarketplace => 'Пазар на труда';

  @override
  String jobMarketplaceCount(int count) {
    return '$count публикации • Пазар на труда';
  }

  @override
  String get jobsFilterAll => 'Всички';

  @override
  String get jobsFilterHiring => '📢 Наемане';

  @override
  String get jobsFilterJobSeek => '🔍 Търся работа';

  @override
  String get jobsCategoryAll => 'Всички';

  @override
  String get jobCategoryJobs => '💼 Работа';

  @override
  String get jobCategoryCollaboration => '🤝 Сътрудничество';

  @override
  String get jobCategoryTasks => '✅ Задачи';

  @override
  String get jobCategoryMiniJobs => '⚡ Мини работи';

  @override
  String get jobsEmpty => 'Все още няма публикации.';

  @override
  String get jobDeleteTitle => 'Изтриване на публикацията?';

  @override
  String get jobDeleteBody => 'Сигурни ли сте, че искате да я изтриете?';

  @override
  String jobsByAuthor(String name) {
    return 'От: $name';
  }

  @override
  String get jobsMineBadge => 'Ваша';

  @override
  String get selectCountryOptional => 'Изберете държава (по желание)';

  @override
  String get workCityAreaOptional => 'Град/район на работа (по желание)';

  @override
  String get notifyJobPosts => 'Известия за обяви';

  @override
  String get howItWorksBtn => 'Как работи';

  @override
  String get termsOfService => 'Условия за ползване';

  @override
  String get completeProfileTitle => 'Попълнете профила си';

  @override
  String get completeProfileSubtitle =>
      'Попълнете задължителните полета, за да се появите в общността.';

  @override
  String get other => 'Друго…';

  @override
  String get searchCountry => 'Търсене на страна…';

  @override
  String get pickCountry => 'Изберете страна';

  @override
  String get searchJob => 'Търсене на работа…';

  @override
  String get pickJob => 'Изберете работа';

  @override
  String get job => 'Работа';

  @override
  String get loginTitle => 'Вход';

  @override
  String get password => 'Парола';

  @override
  String get loginButton => 'Вход';

  @override
  String get googleSignIn => 'Продължи с Google';

  @override
  String get captchaWrong => 'Грешен отговор';

  @override
  String get captchaRefresh => 'Нов въпрос';

  @override
  String get noAccount => 'Нямате акаунт?';

  @override
  String get registerBtn => 'Регистрация';

  @override
  String get registerTitle => 'Създаване на акаунт';

  @override
  String get infoDemo => 'Информация / Демо';

  @override
  String get welcomeTitle => 'Добре дошли!';

  @override
  String get demoChatTitle => 'Примерен чат';

  @override
  String get continueBtn => 'Продължи';

  @override
  String get closeBtn => 'Затвори';

  @override
  String get jobsBannerTitle => 'Търсиш работа?';

  @override
  String get jobsBannerSubtitle => 'Виж обявите сега →';

  @override
  String get jobsBannerButton => 'Обяви';

  @override
  String get lastSeenOffline => 'офлайн';

  @override
  String get lastSeenJustNow => 'последно: преди малко';

  @override
  String lastSeenMinutes(int minutes) => 'последно: преди $minutes мин';

  @override
  String lastSeenHours(int hours) => 'последно: преди $hours ч';

  @override
  String lastSeenDays(int days) => 'последно: преди $days дни';

  @override
  String get chatTyping => 'пише…';

  @override
  String get chatToday => 'Днес';

  @override
  String get chatYesterday => 'Вчера';
  @override
  String get filterResidence => 'Страна на пребиваване';

  @override
  String get workModeLabel => 'Режим на работа';

  @override
  String get workModeRemote => 'Дистанционно';

  @override
  String get workModeHybrid => 'Хибридно';

  @override
  String get workModeOnsite => 'На място';

  @override
  String get jobTimerTitle => 'Job Ad Timer';

  @override
  String get jobTimerDisabled => 'Timer disabled';

  @override
  String get jobTimerRefresh => 'Подновява се след';


  @override
  String get msgActionsTitle => 'Съобщение';

  @override
  String get msgActionsSubtitle => 'Какво искаш да направиш?';

  @override
  String get msgDeleteForMe => 'Изтрий само за мен';

  @override
  String get msgDeleteForAll => 'Изтрий за всички';

  @override
  String get msgDeleteForAllTitle => 'Изтриване за всички?';

  @override
  String get msgDeleteForAllBody => 'Това ще изтрие съобщението за всички (завинаги).';

  @override
  String get msgReportMessage => 'Докладвай съобщение';

  @override
  String get reportUserAction => 'Докладвай потребител';

  @override
  String get reportTitle => 'Докладване';

  @override
  String get reportReasonLabel => 'Причина';

  @override
  String get reportDetailsLabel => 'Подробности (незадължително)';

  @override
  String get reportSend => 'Изпрати';

  @override
  String get reportSent => 'Докладването е изпратено.';

  @override
  String get errAlreadyReported => 'Вече сте подали доклад.';

  @override
  String get errReportLimit => 'Достигнахте лимита за доклади за днес (3).';

  @override
  String get errPermissionDenied => 'Това действие не е разрешено.';

  @override
  String get errGeneric => 'Нещо се обърка. Моля, опитайте отново.';

  @override
  String get chatMessageHint => 'Напишете съобщение...';

  @override
  String get reportReasonSpam => 'Спам/Измама';

  @override
  String get reportReasonHarassment => 'Тормоз';

  @override
  String get reportReasonHate => 'Реч на омраза/Расизъм';

  @override
  String get reportReasonSexual => 'Сексуално съдържание';

  @override
  String get reportReasonThreat => 'Заплахи/Насилие';

  @override
  String get reportReasonFake => 'Фалшив профил';

  @override
  String get reportReasonOther => 'Друго';


  @override
  String get memberSince => 'Член от';

  @override
  String get fullName => 'Потребителско име';

  @override
  String get businessOwnerBannerTitle => '👑 Собственик на бизнес';

  @override
  String get businessOwnerBannerSubtitle => 'Профилът ти е отбелязан като собственик на бизнес.';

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
