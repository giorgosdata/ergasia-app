// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'Home';

  @override
  String get jobs => 'Lavori';

  @override
  String get chat => 'Chat';

  @override
  String get profile => 'Profilo';

  @override
  String get settings => 'Impostazioni';

  @override
  String get language => 'Lingua';

  @override
  String get dash => '—';

  @override
  String get open => 'Aperto';

  @override
  String get newJobs => 'Nuove offerte di lavoro';

  @override
  String get seeAll => 'Vedi tutto';

  @override
  String get newGeneric => 'Nuovo';

  @override
  String newJobSnack(String title) {
    return 'Nuova offerta di lavoro: $title';
  }

  @override
  String jobsNoAccess(String error) {
    return 'Non ho accesso alle offerte di lavoro (regole): $error';
  }

  @override
  String get noTitle => '(Nessun titolo)';

  @override
  String get filterCountry => "Paese d'origine";

  @override
  String get filterJob => 'Lavoro';

  @override
  String get allFem => 'Tutte';

  @override
  String get allNeut => 'Tutti';

  @override
  String get clearFilters => 'Cancella';

  @override
  String usersCount(int count) {
    return '$count utenti';
  }

  @override
  String get noUsersFoundWithFilters =>
      'Nessun utente trovato con questi filtri.';

  @override
  String get userGeneric => 'Utente';

  @override
  String get jobTypeHiring => '📢 Assunzione';

  @override
  String get jobTypeJobSeeking => '🔍 Ricerca lavoro';

  @override
  String get statusPrivate => '🔒 Privato';

  @override
  String get statusHiring => '📢 Assunzione';

  @override
  String get statusOpenToWork => '🔍 Disponibile al lavoro';

  @override
  String get statusOpenToOpportunities => '🤝 Aperto a proposte';

  @override
  String get statusNewInMarket => '🧭 Nuovo nel mercato del lavoro';

  @override
  String get ctaSendMessage => 'Invia messaggio';

  @override
  String get ctaHiring => 'Assunzione';

  @override
  String get ctaLookingForJob => 'In cerca di lavoro';

  @override
  String get ctaNewInMarket => 'Nuovo nel mercato';

  @override
  String get ctaOpenToOpportunities => 'Disponibile a opportunità';

  @override
  String get timeJustNow => 'proprio ora';

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes min fa';
  }

  @override
  String timeHoursAgo(int hours) {
    return '$hours ore fa';
  }

  @override
  String timeDaysAgo(int days) {
    return '$days giorni fa';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return '$weeks settimane fa';
  }

  @override
  String get notLoggedIn => 'Non connesso';

  @override
  String profileCompletion(int percent) {
    return '$percent% completato';
  }

  @override
  String get email => 'Email';

  @override
  String get nickname => 'Soprannome';

  @override
  String get age => 'Età';

  @override
  String get country => "Paese d'origine";

  @override
  String get work => 'Lavoro';

  @override
  String get changeAvatar => 'Cambia avatar';

  @override
  String get editProfile => 'Modifica profilo';

  @override
  String get logout => 'Esci';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get helpSupport => 'Aiuto / Supporto';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteAccountSubtitle => 'Questa azione è permanente.';

  @override
  String get deleteAccountConfirm =>
      'Sei sicuro di voler eliminare il tuo account? Questa azione non può essere annullata.';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get accountDeleted => 'Account eliminato.';

  @override
  String get deleteNeedsRecentLogin =>
      'Per motivi di sicurezza, accedi nuovamente e riprova.';

  @override
  String get error => 'Errore';

  @override
  String get supportTitle => 'Supporto';

  @override
  String get supportBody =>
      'Se hai bisogno di aiuto, puoi contattarci o leggere la guida qui.';

  @override
  String get supportDeleteHintTitle =>
      'Problemi nell\'eliminare il tuo account?';

  @override
  String get supportDeleteHintBody =>
      'Se vedi un messaggio che richiede un accesso recente, disconnettiti, accedi di nuovo e poi prova a eliminare l\'account.';

  @override
  String get supportPrivacyTitle => 'Privacy e dati';

  @override
  String get supportPrivacyBody =>
      'I tuoi dati sono archiviati in modo sicuro. Puoi eliminare il tuo account dalle Impostazioni.';

  @override
  String get tapToCopy => 'tocca per copiare';

  @override
  String get copiedToClipboard => 'Copiato negli appunti';

  @override
  String get mapTitle => 'Mappa';

  @override
  String get refresh => 'Aggiorna';

  @override
  String get distance => 'Distanza';

  @override
  String get me => 'Tu';

  @override
  String mapHeaderSubtitle(int count, String km) {
    return '$count utenti nelle vicinanze • fino a ${km}km';
  }

  @override
  String mapRadiusHint(int km, int maxKm) {
    return 'Mostra utenti fino a $km km (max $maxKm km)';
  }

  @override
  String get statusPrivateShort => '🔒 Privato';

  @override
  String get statusOpenShort => '🌍 Aperto';

  @override
  String get statusAvailableShort => '🔍 Disponibile';

  @override
  String get statusNewShort => '🧭 Nuovo';

  @override
  String get statusHiringShort => '📢 Assunzione';

  @override
  String get tapForProfileHint =>
      'Tocca per il profilo • Il pin ha un jitter di privacy ✅';

  @override
  String languageLabel(String lang) {
    return 'Lingua: $lang';
  }

  @override
  String get saveUpper => 'SALVA';

  @override
  String get save => 'Salva';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Modifica';

  @override
  String get maxShort => 'MAX';

  @override
  String get enterNickname => 'Inserisci soprannome';

  @override
  String get nicknameTooShort => 'Almeno 2 caratteri';

  @override
  String get enterAge => 'Inserisci età';

  @override
  String get ageMustBeNumber => 'L\'età deve essere un numero';

  @override
  String get ageMustBe18 => 'Devi avere 18 anni o più';

  @override
  String get ageInvalid => 'Inserisci un\'età valida';

  @override
  String get errNicknameRequired => 'Inserisci soprannome';

  @override
  String get errNicknameMin2 => 'Almeno 2 caratteri';

  @override
  String get errAgeRequired => 'Inserisci età';

  @override
  String get errAgeMustBeNumber => 'L\'età deve essere un numero';

  @override
  String get errAge18plus => 'Devi avere 18 anni o più';

  @override
  String get errAgeInvalid => 'Inserisci un\'età valida';

  @override
  String get selectJob => 'Seleziona lavoro';

  @override
  String get selectCountry => 'Seleziona paese';

  @override
  String get selectGender => 'Seleziona genere';

  @override
  String get selectLanguages => 'Seleziona lingue';

  @override
  String get errPickJob => 'Seleziona lavoro';

  @override
  String get errPickCountry => 'Seleziona paese';

  @override
  String get errPickResidence => 'Seleziona paese di residenza';

  @override
  String get errPickGender => 'Seleziona genere';

  @override
  String get errPickLanguages => 'Seleziona almeno una lingua';

  @override
  String get errPickWorkCountry => 'Seleziona paese di lavoro';

  @override
  String get errWorkCityRequired => 'Inserisci città di lavoro';

  @override
  String get errCompanyRequired => 'Inserisci nome azienda';

  @override
  String get editProfileTitle => 'Modifica profilo';

  @override
  String get otherDots => 'Altro…';

  @override
  String get customJob => 'Lavoro personalizzato';

  @override
  String get customJobHint => 'Scrivi il tuo lavoro';

  @override
  String get customJobRequired => 'Scrivi il tuo lavoro';

  @override
  String get customCountry => 'Paese personalizzato';

  @override
  String get customCountryHint => 'Scrivi il tuo paese';

  @override
  String get customCountryRequired => 'Scrivi il tuo paese';

  @override
  String get statusPickOne => 'Stato (scegli 1)';

  @override
  String get statusNone => '— Nessuno';

  @override
  String get statusPrivateSubtitle => 'Il tuo stato è nascosto agli altri';

  @override
  String get searchNicknameOrEmail => 'Cerca soprannome o email…';

  @override
  String get gender => 'Genere';

  @override
  String get genderMale => 'Maschile';

  @override
  String get genderFemale => 'Femminile';

  @override
  String get genderOther => 'Altro';

  @override
  String get languages => 'Lingue';

  @override
  String get spokenLanguages => 'Lingue parlate';

  @override
  String get workSection => 'Lavoro';

  @override
  String get worksNow => 'Attualmente lavorante';

  @override
  String get companyHint => 'es. Google, IKEA…';

  @override
  String get workCountryOptional => 'Paese di lavoro';

  @override
  String get selectWorkCountry => 'Seleziona paese di lavoro';

  @override
  String get workCityOptional => 'Città / area di lavoro';

  @override
  String get pastJobsTitle => 'Lavori passati (max 3)';

  @override
  String get pastJobsEmpty => 'Nessun lavoro passato ancora.';

  @override
  String pastJobsAddCount(int count) {
    return 'Aggiungi ($count/3)';
  }

  @override
  String get pastJobAddTitle => 'Aggiungi lavoro passato';

  @override
  String get pastJobEditTitle => 'Modifica lavoro passato';

  @override
  String get pastJobFieldTitle => 'Titolo';

  @override
  String get pastJobHintTitle => 'es. Barista';

  @override
  String get pastJobFieldSector => 'Settore';

  @override
  String get pastJobHintSector => 'es. Ristorazione';

  @override
  String get pastJobFieldCountry => 'Paese';

  @override
  String get pastJobFieldCity => 'Città';

  @override
  String get pastJobHintCity => 'es. Atene';

  @override
  String get company => 'Azienda';

  @override
  String languagesPickerTitle(int count, int max) {
    return 'Lingue ($count/$max)';
  }

  @override
  String get noChatsYet => 'Non hai ancora messaggi.';

  @override
  String get chatDeleteTitle => 'Elimina chat';

  @override
  String get chatDeleteBody => 'Vuoi eliminarlo solo per te o per tutti?';

  @override
  String get chatDeleteOnlyMe => 'Solo per me';

  @override
  String get chatDeleteForAll => 'Per tutti';

  @override
  String get confirmTitle => 'Sei sicuro?';

  @override
  String get chatDeleteForAllConfirmBody =>
      'Questo eliminerà la chat per tutti (definitivamente).';

  @override
  String get jobMarketplace => 'Mercato del lavoro';

  @override
  String jobMarketplaceCount(int count) {
    return '$count annunci • Mercato del lavoro';
  }

  @override
  String get jobsFilterAll => 'Tutti';

  @override
  String get jobsFilterHiring => '📢 Assunzione';

  @override
  String get jobsFilterJobSeek => '🔍 Cerca lavoro';

  @override
  String get jobsCategoryAll => 'Tutti';

  @override
  String get jobCategoryJobs => '💼 Lavori';

  @override
  String get jobCategoryCollaboration => '🤝 Collaborazione';

  @override
  String get jobCategoryTasks => '✅ Compiti';

  @override
  String get jobCategoryMiniJobs => '⚡ Mini lavori';

  @override
  String get jobsEmpty => 'Nessun annuncio ancora.';

  @override
  String get jobDeleteTitle => 'Eliminare annuncio?';

  @override
  String get jobDeleteBody => 'Sei sicuro di volerlo eliminare?';

  @override
  String jobsByAuthor(String name) {
    return 'Di: $name';
  }

  @override
  String get jobsMineBadge => 'Tuo';

  @override
  String get selectCountryOptional => 'Seleziona paese (opzionale)';

  @override
  String get workCityAreaOptional => 'Città/area di lavoro (opzionale)';

  @override
  String get notifyJobPosts => 'Notifiche offerte';

  @override
  String get howItWorksBtn => 'Come funziona';

  @override
  String get termsOfService => 'Termini di servizio';

  @override
  String get completeProfileTitle => 'Completa il tuo profilo';

  @override
  String get completeProfileSubtitle =>
      'Compila i campi obbligatori per apparire nella comunità.';

  @override
  String get other => 'Altro…';

  @override
  String get searchCountry => 'Cerca paese…';

  @override
  String get pickCountry => 'Scegli un paese';

  @override
  String get searchJob => 'Cerca lavoro…';

  @override
  String get pickJob => 'Scegli un lavoro';

  @override
  String get job => 'Lavoro';

  @override
  String get loginTitle => 'Accedi';

  @override
  String get password => 'Password';

  @override
  String get loginButton => 'Accedi';

  @override
  String get googleSignIn => 'Continua con Google';

  @override
  String get captchaWrong => 'Risposta errata';

  @override
  String get captchaRefresh => 'Nuova domanda';

  @override
  String get noAccount => 'Non hai un account?';

  @override
  String get registerBtn => 'Registrati';

  @override
  String get registerTitle => 'Crea account';

  @override
  String get infoDemo => 'Info / Demo';

  @override
  String get welcomeTitle => 'Benvenuto!';

  @override
  String get demoChatTitle => 'Esempio chat';

  @override
  String get continueBtn => 'Continua';

  @override
  String get closeBtn => 'Chiudi';

  @override
  String get jobsBannerTitle => 'Cerchi lavoro?';

  @override
  String get jobsBannerSubtitle => 'Vedi gli annunci ora →';

  @override
  String get jobsBannerButton => 'Annunci';

  @override
  String get lastSeenOffline => 'offline';

  @override
  String get lastSeenJustNow => 'visto: appena ora';

  @override
  String lastSeenMinutes(int minutes) => 'visto: $minutes min fa';

  @override
  String lastSeenHours(int hours) => 'visto: $hours ore fa';

  @override
  String lastSeenDays(int days) => 'visto: $days giorni fa';

  @override
  String get chatTyping => 'sta scrivendo…';

  @override
  String get chatToday => 'Oggi';

  @override
  String get chatYesterday => 'Ieri';
  @override
  String get filterResidence => 'Paese di residenza';

  @override
  String get workModeLabel => 'Modalità di lavoro';

  @override
  String get workModeRemote => 'Remoto';

  @override
  String get workModeHybrid => 'Ibrido';

  @override
  String get workModeOnsite => 'In sede';

  @override
  String get jobTimerTitle => 'Job Ad Timer';

  @override
  String get jobTimerDisabled => 'Timer disabled';

  @override
  String get jobTimerRefresh => 'Si rinnova tra';


  @override
  String get msgActionsTitle => 'Messaggio';

  @override
  String get msgActionsSubtitle => 'Cosa vuoi fare?';

  @override
  String get msgDeleteForMe => 'Elimina per me';

  @override
  String get msgDeleteForAll => 'Elimina per tutti';

  @override
  String get msgDeleteForAllTitle => 'Eliminare per tutti?';

  @override
  String get msgDeleteForAllBody => 'Questo eliminerà il messaggio per tutti in modo permanente.';

  @override
  String get msgReportMessage => 'Segnala messaggio';

  @override
  String get reportUserAction => 'Segnala utente';

  @override
  String get reportTitle => 'Segnalazione';

  @override
  String get reportReasonLabel => 'Motivo';

  @override
  String get reportDetailsLabel => 'Dettagli (facoltativo)';

  @override
  String get reportSend => 'Invia';

  @override
  String get reportSent => 'Segnalazione inviata.';

  @override
  String get errAlreadyReported => 'Hai già inviato una segnalazione.';

  @override
  String get errReportLimit => 'Hai raggiunto il limite di segnalazioni per oggi (3).';

  @override
  String get errPermissionDenied => 'Questa azione non è consentita.';

  @override
  String get errGeneric => 'Qualcosa è andato storto. Riprova.';

  @override
  String get chatMessageHint => 'Scrivi un messaggio...';

  @override
  String get reportReasonSpam => 'Spam/Truffa';

  @override
  String get reportReasonHarassment => 'Molestie';

  @override
  String get reportReasonHate => 'Discorso d\'odio/Razzismo';

  @override
  String get reportReasonSexual => 'Contenuto sessuale';

  @override
  String get reportReasonThreat => 'Minacce/Violenza';

  @override
  String get reportReasonFake => 'Profilo falso';

  @override
  String get reportReasonOther => 'Altro';


  @override
  String get memberSince => 'Membro da';

  @override
  String get fullName => 'Nome utente';

  @override
  String get businessOwnerBannerTitle => '👑 Titolare d\'azienda';

  @override
  String get businessOwnerBannerSubtitle => 'Il tuo profilo è contrassegnato come titolare d\'azienda.';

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
