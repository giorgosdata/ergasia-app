// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'Startseite';

  @override
  String get jobs => 'Jobs';

  @override
  String get chat => 'Chat';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Einstellungen';

  @override
  String get language => 'Sprache';

  @override
  String get dash => '—';

  @override
  String get open => 'Offen';

  @override
  String get newJobs => 'Neue Stellenangebote';

  @override
  String get seeAll => 'Alle anzeigen';

  @override
  String get newGeneric => 'Neu';

  @override
  String newJobSnack(String title) {
    return 'Neues Stellenangebot: $title';
  }

  @override
  String jobsNoAccess(String error) {
    return 'Ich habe keinen Zugriff auf Stellenangebote (Regeln): $error';
  }

  @override
  String get noTitle => '(Kein Titel)';

  @override
  String get filterCountry => 'Herkunftsland';

  @override
  String get filterJob => 'Job';

  @override
  String get allFem => 'Alle';

  @override
  String get allNeut => 'Alle';

  @override
  String get clearFilters => 'Leeren';

  @override
  String usersCount(int count) {
    return '$count Benutzer';
  }

  @override
  String get noUsersFoundWithFilters =>
      'Keine Benutzer mit diesen Filtern gefunden.';

  @override
  String get userGeneric => 'Benutzer';

  @override
  String get jobTypeHiring => '📢 Einstellung';

  @override
  String get jobTypeJobSeeking => '🔍 Jobsuche';

  @override
  String get statusPrivate => '🔒 Privat';

  @override
  String get statusHiring => '📢 Einstellung';

  @override
  String get statusOpenToWork => '🔍 Offen für Arbeit';

  @override
  String get statusOpenToOpportunities => '🤝 Offen für Vorschläge';

  @override
  String get statusNewInMarket => '🧭 Neu auf dem Arbeitsmarkt';

  @override
  String get ctaSendMessage => 'Nachricht senden';

  @override
  String get ctaHiring => 'Einstellung';

  @override
  String get ctaLookingForJob => 'Suche einen Job';

  @override
  String get ctaNewInMarket => 'Neu auf dem Markt';

  @override
  String get ctaOpenToOpportunities => 'Offen für Möglichkeiten';

  @override
  String get timeJustNow => 'gerade eben';

  @override
  String timeMinutesAgo(int minutes) {
    return 'vor $minutes Min.';
  }

  @override
  String timeHoursAgo(int hours) {
    return 'vor $hours Stunden';
  }

  @override
  String timeDaysAgo(int days) {
    return 'vor $days Tagen';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return 'vor $weeks Wochen';
  }

  @override
  String get notLoggedIn => 'Nicht angemeldet';

  @override
  String profileCompletion(int percent) {
    return '$percent% abgeschlossen';
  }

  @override
  String get email => 'E-Mail';

  @override
  String get nickname => 'Spitzname';

  @override
  String get age => 'Alter';

  @override
  String get country => 'Herkunftsland';

  @override
  String get work => 'Arbeit';

  @override
  String get changeAvatar => 'Avatar ändern';

  @override
  String get editProfile => 'Profil bearbeiten';

  @override
  String get logout => 'Abmelden';

  @override
  String get privacyPolicy => 'Datenschutzrichtlinie';

  @override
  String get helpSupport => 'Hilfe / Support';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountSubtitle => 'Diese Aktion ist dauerhaft.';

  @override
  String get deleteAccountConfirm =>
      'Sind Sie sicher, dass Sie Ihr Konto löschen möchten? Dies kann nicht rückgängig gemacht werden.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get accountDeleted => 'Konto gelöscht.';

  @override
  String get deleteNeedsRecentLogin =>
      'Aus Sicherheitsgründen melden Sie sich bitte erneut an und versuchen Sie es noch einmal.';

  @override
  String get error => 'Fehler';

  @override
  String get supportTitle => 'Support';

  @override
  String get supportBody =>
      'Wenn Sie Hilfe benötigen, können Sie uns kontaktieren oder die Anleitung hier lesen.';

  @override
  String get supportDeleteHintTitle => 'Probleme beim Löschen Ihres Kontos?';

  @override
  String get supportDeleteHintBody =>
      'Wenn Sie eine Meldung über eine erforderliche kürzliche Anmeldung sehen, melden Sie sich ab, erneut an und versuchen Sie dann, das Konto zu löschen.';

  @override
  String get supportPrivacyTitle => 'Datenschutz & Daten';

  @override
  String get supportPrivacyBody =>
      'Ihre Daten werden sicher gespeichert. Sie können Ihr Konto in den Einstellungen löschen.';

  @override
  String get tapToCopy => 'zum Kopieren tippen';

  @override
  String get copiedToClipboard => 'In die Zwischenablage kopiert';

  @override
  String get mapTitle => 'Karte';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get distance => 'Entfernung';

  @override
  String get me => 'Sie';

  @override
  String mapHeaderSubtitle(int count, String km) {
    return '$count Benutzer in der Nähe • bis zu ${km}km';
  }

  @override
  String mapRadiusHint(int km, int maxKm) {
    return 'Zeigt Benutzer bis zu $km km (max $maxKm km)';
  }

  @override
  String get statusPrivateShort => '🔒 Privat';

  @override
  String get statusOpenShort => '🌍 Offen';

  @override
  String get statusAvailableShort => '🔍 Verfügbar';

  @override
  String get statusNewShort => '🧭 Neu';

  @override
  String get statusHiringShort => '📢 Einstellung';

  @override
  String get tapForProfileHint =>
      'Tippen für Profil • Pin hat Datenschutz-Jitter ✅';

  @override
  String languageLabel(String lang) {
    return 'Sprache: $lang';
  }

  @override
  String get saveUpper => 'SPEICHERN';

  @override
  String get save => 'Speichern';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get maxShort => 'MAX';

  @override
  String get enterNickname => 'Spitzname eingeben';

  @override
  String get nicknameTooShort => 'Mindestens 2 Zeichen';

  @override
  String get enterAge => 'Alter eingeben';

  @override
  String get ageMustBeNumber => 'Alter muss eine Zahl sein';

  @override
  String get ageMustBe18 => 'Sie müssen 18 Jahre oder älter sein';

  @override
  String get ageInvalid => 'Gültiges Alter eingeben';

  @override
  String get errNicknameRequired => 'Spitzname eingeben';

  @override
  String get errNicknameMin2 => 'Mindestens 2 Zeichen';

  @override
  String get errAgeRequired => 'Alter eingeben';

  @override
  String get errAgeMustBeNumber => 'Alter muss eine Zahl sein';

  @override
  String get errAge18plus => 'Sie müssen 18 Jahre oder älter sein';

  @override
  String get errAgeInvalid => 'Gültiges Alter eingeben';

  @override
  String get selectJob => 'Job auswählen';

  @override
  String get selectCountry => 'Land auswählen';

  @override
  String get selectGender => 'Geschlecht auswählen';

  @override
  String get selectLanguages => 'Sprachen auswählen';

  @override
  String get errPickJob => 'Job auswählen';

  @override
  String get errPickCountry => 'Land auswählen';

  @override
  String get errPickResidence => 'Wohnsitzland auswählen';

  @override
  String get errPickGender => 'Geschlecht auswählen';

  @override
  String get errPickLanguages => 'Mindestens eine Sprache auswählen';

  @override
  String get errPickWorkCountry => 'Arbeitsland auswählen';

  @override
  String get errWorkCityRequired => 'Arbeitsstadt eingeben';

  @override
  String get errCompanyRequired => 'Firmenname eingeben';

  @override
  String get editProfileTitle => 'Profil bearbeiten';

  @override
  String get otherDots => 'Andere…';

  @override
  String get customJob => 'Benutzerdefinierter Job';

  @override
  String get customJobHint => 'Schreiben Sie Ihren Job';

  @override
  String get customJobRequired => 'Schreiben Sie Ihren Job';

  @override
  String get customCountry => 'Benutzerdefiniertes Land';

  @override
  String get customCountryHint => 'Schreiben Sie Ihr Land';

  @override
  String get customCountryRequired => 'Schreiben Sie Ihr Land';

  @override
  String get statusPickOne => 'Status (1 auswählen)';

  @override
  String get statusNone => '— Keiner';

  @override
  String get statusPrivateSubtitle => 'Ihr Status ist für andere verborgen';

  @override
  String get searchNicknameOrEmail => 'Spitzname oder E-Mail suchen…';

  @override
  String get gender => 'Geschlecht';

  @override
  String get genderMale => 'Männlich';

  @override
  String get genderFemale => 'Weiblich';

  @override
  String get genderOther => 'Andere';

  @override
  String get languages => 'Sprachen';

  @override
  String get spokenLanguages => 'Gesprochene Sprachen';

  @override
  String get workSection => 'Arbeit';

  @override
  String get worksNow => 'Derzeit beschäftigt';

  @override
  String get companyHint => 'z.B. Google, IKEA…';

  @override
  String get workCountryOptional => 'Arbeitsland';

  @override
  String get selectWorkCountry => 'Arbeitsland auswählen';

  @override
  String get workCityOptional => 'Arbeitsstadt / Gebiet';

  @override
  String get pastJobsTitle => 'Frühere Jobs (max 3)';

  @override
  String get pastJobsEmpty => 'Noch keine früheren Jobs.';

  @override
  String pastJobsAddCount(int count) {
    return 'Hinzufügen ($count/3)';
  }

  @override
  String get pastJobAddTitle => 'Früheren Job hinzufügen';

  @override
  String get pastJobEditTitle => 'Früheren Job bearbeiten';

  @override
  String get pastJobFieldTitle => 'Titel';

  @override
  String get pastJobHintTitle => 'z.B. Barista';

  @override
  String get pastJobFieldSector => 'Branche';

  @override
  String get pastJobHintSector => 'z.B. Gastgewerbe';

  @override
  String get pastJobFieldCountry => 'Land';

  @override
  String get pastJobFieldCity => 'Stadt';

  @override
  String get pastJobHintCity => 'z.B. Athen';

  @override
  String get company => 'Unternehmen';

  @override
  String languagesPickerTitle(int count, int max) {
    return 'Sprachen ($count/$max)';
  }

  @override
  String get noChatsYet => 'Sie haben noch keine Nachrichten.';

  @override
  String get chatDeleteTitle => 'Chat löschen';

  @override
  String get chatDeleteBody =>
      'Möchten Sie es nur für sich oder für alle löschen?';

  @override
  String get chatDeleteOnlyMe => 'Nur für mich';

  @override
  String get chatDeleteForAll => 'Für alle';

  @override
  String get confirmTitle => 'Sind Sie sicher?';

  @override
  String get chatDeleteForAllConfirmBody =>
      'Dadurch wird der Chat für alle gelöscht (dauerhaft).';

  @override
  String get jobMarketplace => 'Job-Marktplatz';

  @override
  String jobMarketplaceCount(int count) {
    return '$count Beiträge • Job-Marktplatz';
  }

  @override
  String get jobsFilterAll => 'Alle';

  @override
  String get jobsFilterHiring => '📢 Einstellung';

  @override
  String get jobsFilterJobSeek => '🔍 Jobsuche';

  @override
  String get jobsCategoryAll => 'Alle';

  @override
  String get jobCategoryJobs => '💼 Jobs';

  @override
  String get jobCategoryCollaboration => '🤝 Zusammenarbeit';

  @override
  String get jobCategoryTasks => '✅ Aufgaben';

  @override
  String get jobCategoryMiniJobs => '⚡ Mini-Jobs';

  @override
  String get jobsEmpty => 'Noch keine Beiträge.';

  @override
  String get jobDeleteTitle => 'Beitrag löschen?';

  @override
  String get jobDeleteBody => 'Sind Sie sicher, dass Sie es löschen möchten?';

  @override
  String jobsByAuthor(String name) {
    return 'Von: $name';
  }

  @override
  String get jobsMineBadge => 'Ihre';

  @override
  String get selectCountryOptional => 'Land auswählen (optional)';

  @override
  String get workCityAreaOptional => 'Arbeitsstadt/-gebiet (optional)';

  @override
  String get notifyJobPosts => 'Stellenanzeigen-Benachrichtigungen';

  @override
  String get howItWorksBtn => 'Wie es funktioniert';

  @override
  String get termsOfService => 'Nutzungsbedingungen';

  @override
  String get completeProfileTitle => 'Profil vervollständigen';

  @override
  String get completeProfileSubtitle =>
      'Füllen Sie die Pflichtfelder aus, um in der Community zu erscheinen.';

  @override
  String get other => 'Andere…';

  @override
  String get searchCountry => 'Land suchen…';

  @override
  String get pickCountry => 'Land auswählen';

  @override
  String get searchJob => 'Beruf suchen…';

  @override
  String get pickJob => 'Beruf auswählen';

  @override
  String get job => 'Beruf';

  @override
  String get loginTitle => 'Anmelden';

  @override
  String get password => 'Passwort';

  @override
  String get loginButton => 'Anmelden';

  @override
  String get googleSignIn => 'Mit Google fortfahren';

  @override
  String get captchaWrong => 'Falsche Antwort';

  @override
  String get captchaRefresh => 'Neue Frage';

  @override
  String get noAccount => 'Kein Konto?';

  @override
  String get registerBtn => 'Registrieren';

  @override
  String get registerTitle => 'Konto erstellen';

  @override
  String get infoDemo => 'Info / Demo';

  @override
  String get welcomeTitle => 'Willkommen!';

  @override
  String get demoChatTitle => 'Chat-Beispiel';

  @override
  String get continueBtn => 'Weiter';

  @override
  String get closeBtn => 'Schließen';

  @override
  String get jobsBannerTitle => 'Suchst du einen Job?';

  @override
  String get jobsBannerSubtitle => 'Jetzt Anzeigen ansehen →';

  @override
  String get jobsBannerButton => 'Stellenanzeigen';

  @override
  String get lastSeenOffline => 'offline';

  @override
  String get lastSeenJustNow => 'zuletzt: gerade eben';

  @override
  String lastSeenMinutes(int minutes) => 'zuletzt: vor $minutes Min.';

  @override
  String lastSeenHours(int hours) => 'zuletzt: vor $hours Std.';

  @override
  String lastSeenDays(int days) => 'zuletzt: vor $days Tagen';

  @override
  String get chatTyping => 'schreibt…';

  @override
  String get chatToday => 'Heute';

  @override
  String get chatYesterday => 'Gestern';
  @override
  String get filterResidence => 'Wohnsitzland';

  @override
  String get workModeLabel => 'Arbeitsform';

  @override
  String get workModeRemote => 'Remote';

  @override
  String get workModeHybrid => 'Hybrid';

  @override
  String get workModeOnsite => 'Vor Ort';

  @override
  String get jobTimerTitle => 'Job Ad Timer';

  @override
  String get jobTimerDisabled => 'Timer disabled';

  @override
  String get jobTimerRefresh => 'Erneuert in';


  @override
  String get msgActionsTitle => 'Nachricht';

  @override
  String get msgActionsSubtitle => 'Was möchtest du tun?';

  @override
  String get msgDeleteForMe => 'Für mich löschen';

  @override
  String get msgDeleteForAll => 'Für alle löschen';

  @override
  String get msgDeleteForAllTitle => 'Für alle löschen?';

  @override
  String get msgDeleteForAllBody => 'Dadurch wird die Nachricht dauerhaft für alle gelöscht.';

  @override
  String get msgReportMessage => 'Nachricht melden';

  @override
  String get reportUserAction => 'Benutzer melden';

  @override
  String get reportTitle => 'Melden';

  @override
  String get reportReasonLabel => 'Grund';

  @override
  String get reportDetailsLabel => 'Details (optional)';

  @override
  String get reportSend => 'Senden';

  @override
  String get reportSent => 'Meldung gesendet.';

  @override
  String get errAlreadyReported => 'Du hast bereits eine Meldung eingereicht.';

  @override
  String get errReportLimit => 'Du hast das Meldelimit für heute erreicht (3).';

  @override
  String get errPermissionDenied => 'Diese Aktion ist nicht erlaubt.';

  @override
  String get errGeneric => 'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get chatMessageHint => 'Nachricht eingeben...';

  @override
  String get reportReasonSpam => 'Spam/Betrug';

  @override
  String get reportReasonHarassment => 'Belästigung';

  @override
  String get reportReasonHate => 'Hassrede/Rassismus';

  @override
  String get reportReasonSexual => 'Sexuelle Inhalte';

  @override
  String get reportReasonThreat => 'Drohungen/Gewalt';

  @override
  String get reportReasonFake => 'Gefälschtes Profil';

  @override
  String get reportReasonOther => 'Sonstiges';


  @override
  String get memberSince => 'Mitglied seit';

  @override
  String get fullName => 'Benutzername';

  @override
  String get businessOwnerBannerTitle => '👑 Geschäftsinhaber';

  @override
  String get businessOwnerBannerSubtitle => 'Ihr Profil ist als Geschäftsinhaber markiert.';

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
