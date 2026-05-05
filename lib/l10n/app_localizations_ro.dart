// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'Acasă';

  @override
  String get jobs => 'Locuri de muncă';

  @override
  String get chat => 'Chat';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Setări';

  @override
  String get language => 'Limbă';

  @override
  String get dash => '—';

  @override
  String get open => 'Deschis';

  @override
  String get newJobs => 'Anunțuri noi de angajare';

  @override
  String get seeAll => 'Vezi tot';

  @override
  String get newGeneric => 'Nou';

  @override
  String newJobSnack(String title) {
    return 'Anunț nou de angajare: $title';
  }

  @override
  String jobsNoAccess(String error) {
    return 'Nu am acces la anunțurile de angajare (reguli): $error';
  }

  @override
  String get noTitle => '(Fără titlu)';

  @override
  String get filterCountry => 'Țara de origine';

  @override
  String get filterJob => 'Loc de muncă';

  @override
  String get allFem => 'Toate';

  @override
  String get allNeut => 'Toate';

  @override
  String get clearFilters => 'Șterge';

  @override
  String usersCount(int count) {
    return '$count utilizatori';
  }

  @override
  String get noUsersFoundWithFilters =>
      'Nu s-au găsit utilizatori cu aceste filtre.';

  @override
  String get userGeneric => 'Utilizator';

  @override
  String get jobTypeHiring => '📢 Angajare';

  @override
  String get jobTypeJobSeeking => '🔍 Caută loc de muncă';

  @override
  String get statusPrivate => '🔒 Privat';

  @override
  String get statusHiring => '📢 Angajare';

  @override
  String get statusOpenToWork => '🔍 Deschis la oportunități';

  @override
  String get statusOpenToOpportunities => '🤝 Deschis la propuneri';

  @override
  String get statusNewInMarket => '🧭 Nou pe piața muncii';

  @override
  String get ctaSendMessage => 'Trimite mesaj';

  @override
  String get ctaHiring => 'Angajare';

  @override
  String get ctaLookingForJob => 'Caut loc de muncă';

  @override
  String get ctaNewInMarket => 'Nou pe piață';

  @override
  String get ctaOpenToOpportunities => 'Disponibil pentru oportunități';

  @override
  String get timeJustNow => 'chiar acum';

  @override
  String timeMinutesAgo(int minutes) {
    return 'acum $minutes min';
  }

  @override
  String timeHoursAgo(int hours) {
    return 'acum $hours ore';
  }

  @override
  String timeDaysAgo(int days) {
    return 'acum $days zile';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return 'acum $weeks săptămâni';
  }

  @override
  String get notLoggedIn => 'Neautentificat';

  @override
  String profileCompletion(int percent) {
    return '$percent% completat';
  }

  @override
  String get email => 'Email';

  @override
  String get nickname => 'Poreclă';

  @override
  String get age => 'Vârstă';

  @override
  String get country => 'Țara de origine';

  @override
  String get work => 'Muncă';

  @override
  String get changeAvatar => 'Schimbă avatarul';

  @override
  String get editProfile => 'Editează profilul';

  @override
  String get logout => 'Deconectare';

  @override
  String get privacyPolicy => 'Politica de confidențialitate';

  @override
  String get helpSupport => 'Ajutor / Suport';

  @override
  String get deleteAccount => 'Șterge contul';

  @override
  String get deleteAccountSubtitle => 'Această acțiune este permanentă.';

  @override
  String get deleteAccountConfirm =>
      'Ești sigur că vrei să ștergi contul? Aceasta nu poate fi anulată.';

  @override
  String get cancel => 'Anulare';

  @override
  String get delete => 'Șterge';

  @override
  String get accountDeleted => 'Cont șters.';

  @override
  String get deleteNeedsRecentLogin =>
      'Din motive de securitate, te rugăm să te autentifici din nou și să încerci din nou.';

  @override
  String get error => 'Eroare';

  @override
  String get supportTitle => 'Suport';

  @override
  String get supportBody =>
      'Dacă ai nevoie de ajutor, ne poți contacta sau citi ghidul aici.';

  @override
  String get supportDeleteHintTitle => 'Probleme la ștergerea contului?';

  @override
  String get supportDeleteHintBody =>
      'Dacă vezi un mesaj despre necesitatea unei autentificări recente, deconectează-te, autentifică-te din nou și încearcă să ștergi contul.';

  @override
  String get supportPrivacyTitle => 'Confidențialitate și date';

  @override
  String get supportPrivacyBody =>
      'Datele tale sunt stocate în siguranță. Poți șterge contul din Setări.';

  @override
  String get tapToCopy => 'atinge pentru a copia';

  @override
  String get copiedToClipboard => 'Copiat în clipboard';

  @override
  String get mapTitle => 'Hartă';

  @override
  String get refresh => 'Reîmprospătare';

  @override
  String get distance => 'Distanță';

  @override
  String get me => 'Tu';

  @override
  String mapHeaderSubtitle(int count, String km) {
    return '$count utilizatori apropiați • până la ${km}km';
  }

  @override
  String mapRadiusHint(int km, int maxKm) {
    return 'Afișează utilizatorii până la $km km (max $maxKm km)';
  }

  @override
  String get statusPrivateShort => '🔒 Privat';

  @override
  String get statusOpenShort => '🌍 Deschis';

  @override
  String get statusAvailableShort => '🔍 Disponibil';

  @override
  String get statusNewShort => '🧭 Nou';

  @override
  String get statusHiringShort => '📢 Angajare';

  @override
  String get tapForProfileHint =>
      'Atinge pentru profil • Pinul are deviere de confidențialitate ✅';

  @override
  String languageLabel(String lang) {
    return 'Limbă: $lang';
  }

  @override
  String get saveUpper => 'SALVEAZĂ';

  @override
  String get save => 'Salvează';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Editează';

  @override
  String get maxShort => 'MAX';

  @override
  String get enterNickname => 'Introduceți porecla';

  @override
  String get nicknameTooShort => 'Cel puțin 2 caractere';

  @override
  String get enterAge => 'Introduceți vârsta';

  @override
  String get ageMustBeNumber => 'Vârsta trebuie să fie un număr';

  @override
  String get ageMustBe18 => 'Trebuie să aveți 18 ani sau mai mult';

  @override
  String get ageInvalid => 'Introduceți o vârstă validă';

  @override
  String get errNicknameRequired => 'Introduceți porecla';

  @override
  String get errNicknameMin2 => 'Cel puțin 2 caractere';

  @override
  String get errAgeRequired => 'Introduceți vârsta';

  @override
  String get errAgeMustBeNumber => 'Vârsta trebuie să fie un număr';

  @override
  String get errAge18plus => 'Trebuie să aveți 18 ani sau mai mult';

  @override
  String get errAgeInvalid => 'Introduceți o vârstă validă';

  @override
  String get selectJob => 'Selectați loc de muncă';

  @override
  String get selectCountry => 'Selectați țara';

  @override
  String get selectGender => 'Selectați genul';

  @override
  String get selectLanguages => 'Selectați limbile';

  @override
  String get errPickJob => 'Selectați loc de muncă';

  @override
  String get errPickCountry => 'Selectați țara';

  @override
  String get errPickResidence => 'Selectați țara de reședință';

  @override
  String get errPickGender => 'Selectați genul';

  @override
  String get errPickLanguages => 'Selectați cel puțin o limbă';

  @override
  String get errPickWorkCountry => 'Selectați țara de muncă';

  @override
  String get errWorkCityRequired => 'Introduceți orașul de muncă';

  @override
  String get errCompanyRequired => 'Introduceți numele companiei';

  @override
  String get editProfileTitle => 'Editează profilul';

  @override
  String get otherDots => 'Altul…';

  @override
  String get customJob => 'Loc de muncă personalizat';

  @override
  String get customJobHint => 'Scrieți locul de muncă';

  @override
  String get customJobRequired => 'Scrieți locul de muncă';

  @override
  String get customCountry => 'Țară personalizată';

  @override
  String get customCountryHint => 'Scrieți țara';

  @override
  String get customCountryRequired => 'Scrieți țara';

  @override
  String get statusPickOne => 'Status (alege 1)';

  @override
  String get statusNone => '— Niciunul';

  @override
  String get statusPrivateSubtitle =>
      'Statusul tău este ascuns față de ceilalți';

  @override
  String get searchNicknameOrEmail => 'Caută poreclă sau email…';

  @override
  String get gender => 'Gen';

  @override
  String get genderMale => 'Masculin';

  @override
  String get genderFemale => 'Feminin';

  @override
  String get genderOther => 'Altul';

  @override
  String get languages => 'Limbi';

  @override
  String get spokenLanguages => 'Limbi vorbite';

  @override
  String get workSection => 'Muncă';

  @override
  String get worksNow => 'În prezent angajat';

  @override
  String get companyHint => 'ex. Google, IKEA…';

  @override
  String get workCountryOptional => 'Țara de muncă';

  @override
  String get selectWorkCountry => 'Selectați țara de muncă';

  @override
  String get workCityOptional => 'Oraș / zonă de muncă';

  @override
  String get pastJobsTitle => 'Locuri de muncă anterioare (max 3)';

  @override
  String get pastJobsEmpty => 'Nicio muncă anterioară încă.';

  @override
  String pastJobsAddCount(int count) {
    return 'Adaugă ($count/3)';
  }

  @override
  String get pastJobAddTitle => 'Adaugă muncă anterioară';

  @override
  String get pastJobEditTitle => 'Editează munca anterioară';

  @override
  String get pastJobFieldTitle => 'Titlu';

  @override
  String get pastJobHintTitle => 'ex. Barista';

  @override
  String get pastJobFieldSector => 'Sector';

  @override
  String get pastJobHintSector => 'ex. Ospitalitate';

  @override
  String get pastJobFieldCountry => 'Țară';

  @override
  String get pastJobFieldCity => 'Oraș';

  @override
  String get pastJobHintCity => 'ex. Atena';

  @override
  String get company => 'Companie';

  @override
  String languagesPickerTitle(int count, int max) {
    return 'Limbi ($count/$max)';
  }

  @override
  String get noChatsYet => 'Nu ai niciun mesaj încă.';

  @override
  String get chatDeleteTitle => 'Șterge chat-ul';

  @override
  String get chatDeleteBody =>
      'Vrei să îl ștergi doar pentru tine sau pentru toți?';

  @override
  String get chatDeleteOnlyMe => 'Doar pentru mine';

  @override
  String get chatDeleteForAll => 'Pentru toți';

  @override
  String get confirmTitle => 'Ești sigur?';

  @override
  String get chatDeleteForAllConfirmBody =>
      'Aceasta va șterge chat-ul pentru toți (permanent).';

  @override
  String get jobMarketplace => 'Piața muncii';

  @override
  String jobMarketplaceCount(int count) {
    return '$count anunțuri • Piața muncii';
  }

  @override
  String get jobsFilterAll => 'Toate';

  @override
  String get jobsFilterHiring => '📢 Angajare';

  @override
  String get jobsFilterJobSeek => '🔍 Caută loc de muncă';

  @override
  String get jobsCategoryAll => 'Toate';

  @override
  String get jobCategoryJobs => '💼 Locuri de muncă';

  @override
  String get jobCategoryCollaboration => '🤝 Colaborare';

  @override
  String get jobCategoryTasks => '✅ Sarcini';

  @override
  String get jobCategoryMiniJobs => '⚡ Mini locuri de muncă';

  @override
  String get jobsEmpty => 'Niciun anunț încă.';

  @override
  String get jobDeleteTitle => 'Ștergi anunțul?';

  @override
  String get jobDeleteBody => 'Ești sigur că vrei să îl ștergi?';

  @override
  String jobsByAuthor(String name) {
    return 'De: $name';
  }

  @override
  String get jobsMineBadge => 'Al tău';

  @override
  String get selectCountryOptional => 'Selectați țara (opțional)';

  @override
  String get workCityAreaOptional => 'Oraș/zonă de muncă (opțional)';

  @override
  String get notifyJobPosts => 'Notificări anunțuri';

  @override
  String get howItWorksBtn => 'Cum funcționează';

  @override
  String get termsOfService => 'Termeni de utilizare';

  @override
  String get completeProfileTitle => 'Completează-ți profilul';

  @override
  String get completeProfileSubtitle =>
      'Completează câmpurile obligatorii pentru a apărea în comunitate.';

  @override
  String get other => 'Altul…';

  @override
  String get searchCountry => 'Caută țară…';

  @override
  String get pickCountry => 'Alege o țară';

  @override
  String get searchJob => 'Caută job…';

  @override
  String get pickJob => 'Alege un job';

  @override
  String get job => 'Job';

  @override
  String get loginTitle => 'Autentificare';

  @override
  String get password => 'Parolă';

  @override
  String get loginButton => 'Autentificare';

  @override
  String get googleSignIn => 'Continuă cu Google';

  @override
  String get captchaWrong => 'Răspuns greșit';

  @override
  String get captchaRefresh => 'Întrebare nouă';

  @override
  String get noAccount => 'Nu ai cont?';

  @override
  String get registerBtn => 'Înregistrare';

  @override
  String get registerTitle => 'Creare cont';

  @override
  String get infoDemo => 'Info / Demo';

  @override
  String get welcomeTitle => 'Bun venit!';

  @override
  String get demoChatTitle => 'Exemplu de chat';

  @override
  String get continueBtn => 'Continuă';

  @override
  String get closeBtn => 'Închide';

  @override
  String get jobsBannerTitle => 'Cauți un loc de muncă?';

  @override
  String get jobsBannerSubtitle => 'Vezi anunțurile acum →';

  @override
  String get jobsBannerButton => 'Anunțuri';

  @override
  String get lastSeenOffline => 'offline';

  @override
  String get lastSeenJustNow => 'văzut: chiar acum';

  @override
  String lastSeenMinutes(int minutes) => 'văzut: acum $minutes min';

  @override
  String lastSeenHours(int hours) => 'văzut: acum $hours ore';

  @override
  String lastSeenDays(int days) => 'văzut: acum $days zile';

  @override
  String get chatTyping => 'scrie…';

  @override
  String get chatToday => 'Azi';

  @override
  String get chatYesterday => 'Ieri';
  @override
  String get filterResidence => 'Țara de reședință';

  @override
  String get workModeLabel => 'Mod de lucru';

  @override
  String get workModeRemote => 'De la distanță';

  @override
  String get workModeHybrid => 'Hibrid';

  @override
  String get workModeOnsite => 'La fața locului';

  @override
  String get jobTimerTitle => 'Job Ad Timer';

  @override
  String get jobTimerDisabled => 'Timer disabled';

  @override
  String get jobTimerRefresh => 'Se reînnoiește în';


  @override
  String get msgActionsTitle => 'Mesaj';

  @override
  String get msgActionsSubtitle => 'Ce vrei să faci?';

  @override
  String get msgDeleteForMe => 'Șterge pentru mine';

  @override
  String get msgDeleteForAll => 'Șterge pentru toți';

  @override
  String get msgDeleteForAllTitle => 'Șterge pentru toți?';

  @override
  String get msgDeleteForAllBody => 'Aceasta va șterge mesajul definitiv pentru toți.';

  @override
  String get msgReportMessage => 'Raportează mesajul';

  @override
  String get reportUserAction => 'Raportează utilizatorul';

  @override
  String get reportTitle => 'Raportare';

  @override
  String get reportReasonLabel => 'Motiv';

  @override
  String get reportDetailsLabel => 'Detalii (opțional)';

  @override
  String get reportSend => 'Trimite';

  @override
  String get reportSent => 'Raportul a fost trimis.';

  @override
  String get errAlreadyReported => 'Ai trimis deja un raport.';

  @override
  String get errReportLimit => 'Ai atins limita de rapoarte pentru azi (3).';

  @override
  String get errPermissionDenied => 'Această acțiune nu este permisă.';

  @override
  String get errGeneric => 'Ceva a mers greșit. Te rugăm să încerci din nou.';

  @override
  String get chatMessageHint => 'Scrie un mesaj...';

  @override
  String get reportReasonSpam => 'Spam/Înșelătorie';

  @override
  String get reportReasonHarassment => 'Hărțuire';

  @override
  String get reportReasonHate => 'Discurs de ură/Rasism';

  @override
  String get reportReasonSexual => 'Conținut sexual';

  @override
  String get reportReasonThreat => 'Amenințări/Violență';

  @override
  String get reportReasonFake => 'Profil fals';

  @override
  String get reportReasonOther => 'Altele';


  @override
  String get memberSince => 'Membru din';

  @override
  String get fullName => 'Nume utilizator';

  @override
  String get businessOwnerBannerTitle => '👑 Proprietar de Afaceri';

  @override
  String get businessOwnerBannerSubtitle => 'Profilul tău este marcat ca proprietar de afaceri.';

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
