// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Albanian (`sq`).
class AppLocalizationsSq extends AppLocalizations {
  AppLocalizationsSq([String locale = 'sq']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'Kryefaqja';

  @override
  String get jobs => 'Punët';

  @override
  String get chat => 'Bisedë';

  @override
  String get profile => 'Profili';

  @override
  String get settings => 'Cilësimet';

  @override
  String get language => 'Gjuha';

  @override
  String get dash => '—';

  @override
  String get open => 'Hapur';

  @override
  String get newJobs => 'Oferta të reja pune';

  @override
  String get seeAll => 'Shiko të gjitha';

  @override
  String get newGeneric => 'E re';

  @override
  String newJobSnack(String title) {
    return 'Ofertë e re pune: $title';
  }

  @override
  String jobsNoAccess(String error) {
    return 'Nuk kam qasje në ofertat e punës (rregullat): $error';
  }

  @override
  String get noTitle => '(Pa titull)';

  @override
  String get filterCountry => 'Vendi i origjinës';

  @override
  String get filterJob => 'Puna';

  @override
  String get allFem => 'Të gjitha';

  @override
  String get allNeut => 'Të gjitha';

  @override
  String get clearFilters => 'Pastro';

  @override
  String usersCount(int count) {
    return '$count përdorues';
  }

  @override
  String get noUsersFoundWithFilters =>
      'Nuk u gjetën përdorues me këto filtra.';

  @override
  String get userGeneric => 'Përdorues';

  @override
  String get jobTypeHiring => '📢 Rekrutim';

  @override
  String get jobTypeJobSeeking => '🔍 Kërkon punë';

  @override
  String get statusPrivate => '🔒 Privat';

  @override
  String get statusHiring => '📢 Rekrutim';

  @override
  String get statusOpenToWork => '🔍 Hapur për punë';

  @override
  String get statusOpenToOpportunities => '🤝 Hapur për propozime';

  @override
  String get statusNewInMarket => '🧭 I ri në tregun e punës';

  @override
  String get ctaSendMessage => 'Dërgo mesazh';

  @override
  String get ctaHiring => 'Rekrutim';

  @override
  String get ctaLookingForJob => 'Kërkon punë';

  @override
  String get ctaNewInMarket => 'I ri në treg';

  @override
  String get ctaOpenToOpportunities => 'Hapur për mundësi';

  @override
  String get timeJustNow => 'tani';

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes min më parë';
  }

  @override
  String timeHoursAgo(int hours) {
    return '$hours orë më parë';
  }

  @override
  String timeDaysAgo(int days) {
    return '$days ditë më parë';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return '$weeks javë më parë';
  }

  @override
  String get notLoggedIn => 'Nuk jeni identifikuar';

  @override
  String profileCompletion(int percent) {
    return '$percent% i plotësuar';
  }

  @override
  String get email => 'Email';

  @override
  String get nickname => 'Nofka';

  @override
  String get age => 'Mosha';

  @override
  String get country => 'Vendi i origjinës';

  @override
  String get work => 'Puna';

  @override
  String get changeAvatar => 'Ndrysho avatarin';

  @override
  String get editProfile => 'Redakto profilin';

  @override
  String get logout => 'Dilni';

  @override
  String get privacyPolicy => 'Politika e privatësisë';

  @override
  String get helpSupport => 'Ndihmë / Mbështetje';

  @override
  String get deleteAccount => 'Fshij llogarinë';

  @override
  String get deleteAccountSubtitle => 'Ky veprim është i përhershëm.';

  @override
  String get deleteAccountConfirm =>
      'Jeni i sigurt që doni të fshini llogarinë tuaj? Kjo nuk mund të zhbëhet.';

  @override
  String get cancel => 'Anulo';

  @override
  String get delete => 'Fshi';

  @override
  String get accountDeleted => 'Llogaria u fshi.';

  @override
  String get deleteNeedsRecentLogin =>
      'Për arsye sigurie, ju lutemi identifikohuni sërish dhe provoni përsëri.';

  @override
  String get error => 'Gabim';

  @override
  String get supportTitle => 'Mbështetje';

  @override
  String get supportBody =>
      'Nëse keni nevojë për ndihmë, mund të na kontaktoni ose të lexoni udhëzimin këtu.';

  @override
  String get supportDeleteHintTitle => 'Probleme me fshirjen e llogarisë suaj?';

  @override
  String get supportDeleteHintBody =>
      'Nëse shihni një mesazh që kërkon hyrje të fundit, dilni, hyni sërish dhe pastaj provoni të fshini llogarinë.';

  @override
  String get supportPrivacyTitle => 'Privatësia dhe të dhënat';

  @override
  String get supportPrivacyBody =>
      'Të dhënat tuaja ruhen në mënyrë të sigurt. Mund të fshini llogarinë tuaj nga Cilësimet.';

  @override
  String get tapToCopy => 'trokitni për të kopjuar';

  @override
  String get copiedToClipboard => 'U kopjua në clipboard';

  @override
  String get mapTitle => 'Harta';

  @override
  String get refresh => 'Rifresko';

  @override
  String get distance => 'Distanca';

  @override
  String get me => 'Ju';

  @override
  String mapHeaderSubtitle(int count, String km) {
    return '$count përdorues afër • deri në ${km}km';
  }

  @override
  String mapRadiusHint(int km, int maxKm) {
    return 'Tregon përdoruesit deri në $km km (maks $maxKm km)';
  }

  @override
  String get statusPrivateShort => '🔒 Privat';

  @override
  String get statusOpenShort => '🌍 Hapur';

  @override
  String get statusAvailableShort => '🔍 I disponueshëm';

  @override
  String get statusNewShort => '🧭 I ri';

  @override
  String get statusHiringShort => '📢 Rekrutim';

  @override
  String get tapForProfileHint =>
      'Trokitni për profilin • Gjilpëra ka dridhje privatësie ✅';

  @override
  String languageLabel(String lang) {
    return 'Gjuha: $lang';
  }

  @override
  String get saveUpper => 'RUAJ';

  @override
  String get save => 'Ruaj';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Redakto';

  @override
  String get maxShort => 'MAKS';

  @override
  String get enterNickname => 'Shkruani nofkën';

  @override
  String get nicknameTooShort => 'Të paktën 2 karaktere';

  @override
  String get enterAge => 'Shkruani moshën';

  @override
  String get ageMustBeNumber => 'Mosha duhet të jetë numër';

  @override
  String get ageMustBe18 => 'Duhet të jeni 18 vjeç ose më shumë';

  @override
  String get ageInvalid => 'Shkruani një moshë të vlefshme';

  @override
  String get errNicknameRequired => 'Shkruani nofkën';

  @override
  String get errNicknameMin2 => 'Të paktën 2 karaktere';

  @override
  String get errAgeRequired => 'Shkruani moshën';

  @override
  String get errAgeMustBeNumber => 'Mosha duhet të jetë numër';

  @override
  String get errAge18plus => 'Duhet të jeni 18 vjeç ose më shumë';

  @override
  String get errAgeInvalid => 'Shkruani një moshë të vlefshme';

  @override
  String get selectJob => 'Zgjidhni punën';

  @override
  String get selectCountry => 'Zgjidhni shtetin';

  @override
  String get selectGender => 'Zgjidhni gjininë';

  @override
  String get selectLanguages => 'Zgjidhni gjuhët';

  @override
  String get errPickJob => 'Zgjidhni punën';

  @override
  String get errPickCountry => 'Zgjidhni shtetin';

  @override
  String get errPickResidence => 'Zgjidhni shtetin e rezidencës';

  @override
  String get errPickGender => 'Zgjidhni gjininë';

  @override
  String get errPickLanguages => 'Zgjidhni të paktën një gjuhë';

  @override
  String get errPickWorkCountry => 'Zgjidhni shtetin e punës';

  @override
  String get errWorkCityRequired => 'Shkruani qytetin e punës';

  @override
  String get errCompanyRequired => 'Shkruani emrin e kompanisë';

  @override
  String get editProfileTitle => 'Redakto profilin';

  @override
  String get otherDots => 'Tjetër…';

  @override
  String get customJob => 'Punë e personalizuar';

  @override
  String get customJobHint => 'Shkruani punën tuaj';

  @override
  String get customJobRequired => 'Shkruani punën tuaj';

  @override
  String get customCountry => 'Shtet i personalizuar';

  @override
  String get customCountryHint => 'Shkruani shtetin tuaj';

  @override
  String get customCountryRequired => 'Shkruani shtetin tuaj';

  @override
  String get statusPickOne => 'Statusi (zgjidhni 1)';

  @override
  String get statusNone => '— Asnjë';

  @override
  String get statusPrivateSubtitle =>
      'Statusi juaj është i fshehur nga të tjerët';

  @override
  String get searchNicknameOrEmail => 'Kërko nofkë ose email…';

  @override
  String get gender => 'Gjinia';

  @override
  String get genderMale => 'Mashkull';

  @override
  String get genderFemale => 'Femër';

  @override
  String get genderOther => 'Tjetër';

  @override
  String get languages => 'Gjuhët';

  @override
  String get spokenLanguages => 'Gjuhët e folura';

  @override
  String get workSection => 'Puna';

  @override
  String get worksNow => 'Aktualisht duke punuar';

  @override
  String get companyHint => 'p.sh. Google, IKEA…';

  @override
  String get workCountryOptional => 'Shteti i punës';

  @override
  String get selectWorkCountry => 'Zgjidhni shtetin e punës';

  @override
  String get workCityOptional => 'Qyteti / zona e punës';

  @override
  String get pastJobsTitle => 'Punët e kaluara (maks 3)';

  @override
  String get pastJobsEmpty => 'Ende nuk ka punë të kaluara.';

  @override
  String pastJobsAddCount(int count) {
    return 'Shto ($count/3)';
  }

  @override
  String get pastJobAddTitle => 'Shto punë të kaluar';

  @override
  String get pastJobEditTitle => 'Redakto punën e kaluar';

  @override
  String get pastJobFieldTitle => 'Titulli';

  @override
  String get pastJobHintTitle => 'p.sh. Barista';

  @override
  String get pastJobFieldSector => 'Sektori';

  @override
  String get pastJobHintSector => 'p.sh. Mikpritja';

  @override
  String get pastJobFieldCountry => 'Shteti';

  @override
  String get pastJobFieldCity => 'Qyteti';

  @override
  String get pastJobHintCity => 'p.sh. Athinë';

  @override
  String get company => 'Kompania';

  @override
  String languagesPickerTitle(int count, int max) {
    return 'Gjuhët ($count/$max)';
  }

  @override
  String get noChatsYet => 'Nuk keni ende asnjë mesazh.';

  @override
  String get chatDeleteTitle => 'Fshi bisedën';

  @override
  String get chatDeleteBody => 'Doni ta fshini vetëm për ju apo për të gjithë?';

  @override
  String get chatDeleteOnlyMe => 'Vetëm për mua';

  @override
  String get chatDeleteForAll => 'Për të gjithë';

  @override
  String get confirmTitle => 'Jeni i sigurt?';

  @override
  String get chatDeleteForAllConfirmBody =>
      'Kjo do të fshijë bisedën për të gjithë (përgjithmonë).';

  @override
  String get jobMarketplace => 'Tregu i punës';

  @override
  String jobMarketplaceCount(int count) {
    return '$count postime • Tregu i punës';
  }

  @override
  String get jobsFilterAll => 'Të gjitha';

  @override
  String get jobsFilterHiring => '📢 Rekrutim';

  @override
  String get jobsFilterJobSeek => '🔍 Kërkon punë';

  @override
  String get jobsCategoryAll => 'Të gjitha';

  @override
  String get jobCategoryJobs => '💼 Punë';

  @override
  String get jobCategoryCollaboration => '🤝 Bashkëpunim';

  @override
  String get jobCategoryTasks => '✅ Detyra';

  @override
  String get jobCategoryMiniJobs => '⚡ Mini punë';

  @override
  String get jobsEmpty => 'Ende nuk ka postime.';

  @override
  String get jobDeleteTitle => 'Fshi postimin?';

  @override
  String get jobDeleteBody => 'Jeni i sigurt që doni ta fshini?';

  @override
  String jobsByAuthor(String name) {
    return 'Nga: $name';
  }

  @override
  String get jobsMineBadge => 'Tuaji';

  @override
  String get selectCountryOptional => 'Zgjidhni shtetin (opsionale)';

  @override
  String get workCityAreaOptional => 'Qyteti/zona e punës (opsionale)';

  @override
  String get notifyJobPosts => 'Njoftimet e vendeve';

  @override
  String get howItWorksBtn => 'Si funksionon';

  @override
  String get termsOfService => 'Kushtet e shërbimit';

  @override
  String get completeProfileTitle => 'Plotëso profilin tënd';

  @override
  String get completeProfileSubtitle =>
      'Plotëso fushat e detyrueshme për t\'u shfaqur në komunitet.';

  @override
  String get other => 'Tjetër…';

  @override
  String get searchCountry => 'Kërko vend…';

  @override
  String get pickCountry => 'Zgjidhni një vend';

  @override
  String get searchJob => 'Kërko punë…';

  @override
  String get pickJob => 'Zgjidhni një punë';

  @override
  String get job => 'Punë';

  @override
  String get loginTitle => 'Hyrja';

  @override
  String get password => 'Fjalëkalim';

  @override
  String get loginButton => 'Hyni';

  @override
  String get googleSignIn => 'Vazhdo me Google';

  @override
  String get captchaWrong => 'Përgjigje e gabuar';

  @override
  String get captchaRefresh => 'Pyetje e re';

  @override
  String get noAccount => 'Nuk keni llogari?';

  @override
  String get registerBtn => 'Regjistrohu';

  @override
  String get registerTitle => 'Krijo llogari';

  @override
  String get infoDemo => 'Info / Demo';

  @override
  String get welcomeTitle => 'Mirë se erdhe!';

  @override
  String get demoChatTitle => 'Shembull bisede';

  @override
  String get continueBtn => 'Vazhdo';

  @override
  String get closeBtn => 'Mbyll';

  @override
  String get jobsBannerTitle => 'Po kërkon punë?';

  @override
  String get jobsBannerSubtitle => 'Shiko njoftimet tani →';

  @override
  String get jobsBannerButton => 'Njoftime';

  @override
  String get lastSeenOffline => 'jashtë linje';

  @override
  String get lastSeenJustNow => 'parë: tani';

  @override
  String lastSeenMinutes(int minutes) => 'parë: $minutes min më parë';

  @override
  String lastSeenHours(int hours) => 'parë: $hours orë më parë';

  @override
  String lastSeenDays(int days) => 'parë: $days ditë më parë';

  @override
  String get chatTyping => 'po shkruan…';

  @override
  String get chatToday => 'Sot';

  @override
  String get chatYesterday => 'Dje';
  @override
  String get filterResidence => 'Vendi i qëndrimit';

  @override
  String get workModeLabel => 'Mënyra e punës';

  @override
  String get workModeRemote => 'Nga distanca';

  @override
  String get workModeHybrid => 'Hibride';

  @override
  String get workModeOnsite => 'Në vend';

  @override
  String get jobTimerTitle => 'Job Ad Timer';

  @override
  String get jobTimerDisabled => 'Timer disabled';

  @override
  String get jobTimerRefresh => 'Rinovohet në';


  @override
  String get msgActionsTitle => 'Mesazh';

  @override
  String get msgActionsSubtitle => 'Çfarë dëshiron të bësh?';

  @override
  String get msgDeleteForMe => 'Fshij për mua';

  @override
  String get msgDeleteForAll => 'Fshij për të gjithë';

  @override
  String get msgDeleteForAllTitle => 'Fshi për të gjithë?';

  @override
  String get msgDeleteForAllBody => 'Kjo do ta fshijë mesazhin përgjithmonë për të gjithë.';

  @override
  String get msgReportMessage => 'Raportoni mesazhin';

  @override
  String get reportUserAction => 'Raportoni përdoruesin';

  @override
  String get reportTitle => 'Raportim';

  @override
  String get reportReasonLabel => 'Arsyeja';

  @override
  String get reportDetailsLabel => 'Detaje (opsionale)';

  @override
  String get reportSend => 'Dërgo';

  @override
  String get reportSent => 'Raporti u dërgua.';

  @override
  String get errAlreadyReported => 'Keni dërguar tashmë një raport.';

  @override
  String get errReportLimit => 'Keni arritur kufirin e raporteve për sot (3).';

  @override
  String get errPermissionDenied => 'Ky veprim nuk është i lejuar.';

  @override
  String get errGeneric => 'Diçka shkoi keq. Ju lutemi provoni përsëri.';

  @override
  String get chatMessageHint => 'Shkruaj mesazh...';

  @override
  String get reportReasonSpam => 'Spam/Mashtrim';

  @override
  String get reportReasonHarassment => 'Ngacmim';

  @override
  String get reportReasonHate => 'Gjuhë urrejtjeje/Racizëm';

  @override
  String get reportReasonSexual => 'Përmbajtje seksuale';

  @override
  String get reportReasonThreat => 'Kërcënime/Dhunë';

  @override
  String get reportReasonFake => 'Profil i rremë';

  @override
  String get reportReasonOther => 'Tjetër';


  @override
  String get memberSince => 'Anëtar që nga';

  @override
  String get fullName => 'Emri i përdoruesit';

  @override
  String get businessOwnerBannerTitle => '👑 Pronar Biznesi';

  @override
  String get businessOwnerBannerSubtitle => 'Profili juaj është shënuar si pronar biznesi.';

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
