// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'Αρχική';

  @override
  String get jobs => 'Αγγελίες';

  @override
  String get chat => 'Μηνύματα';

  @override
  String get profile => 'Προφίλ';

  @override
  String get settings => 'Ρυθμίσεις';

  @override
  String get language => 'Γλώσσα';

  @override
  String get dash => '—';

  @override
  String get open => 'Άνοιγμα';

  @override
  String get newJobs => 'Νέες αγγελίες';

  @override
  String get seeAll => 'Δες όλες';

  @override
  String get newGeneric => 'Νέα';

  @override
  String newJobSnack(String title) {
    return 'Νέα αγγελία: $title';
  }

  @override
  String jobsNoAccess(String error) {
    return 'Δεν έχω πρόσβαση στις αγγελίες (rules): $error';
  }

  @override
  String get noTitle => '(Χωρίς τίτλο)';

  @override
  String get filterCountry => 'Χώρα Καταγωγής';

  @override
  String get filterJob => 'Επάγγελμα';

  @override
  String get allFem => 'Όλες';

  @override
  String get allNeut => 'Όλα';

  @override
  String get clearFilters => 'Καθαρισμός';

  @override
  String usersCount(int count) {
    return '$count χρήστες';
  }

  @override
  String get noUsersFoundWithFilters =>
      'Δεν βρέθηκαν χρήστες με αυτά τα φίλτρα.';

  @override
  String get userGeneric => 'Χρήστης';

  @override
  String get jobTypeHiring => '📢 Πρόσληψη';

  @override
  String get jobTypeJobSeeking => '🔍 Αναζήτηση δουλειάς';

  @override
  String get statusPrivate => '🔒 Ιδιωτικός/ή';

  @override
  String get statusHiring => '📢 Ζήτηση προσωπικού';

  @override
  String get statusOpenToWork => '🔍 Διαθέσιμος/η για δουλειά';

  @override
  String get statusOpenToOpportunities => '🤝 Ανοιχτός/ή σε προτάσεις';

  @override
  String get statusNewInMarket => '🧭 Νέος/α στην αγορά εργασίας';

  @override
  String get ctaSendMessage => 'Στείλε μήνυμα';

  @override
  String get ctaHiring => 'Ζήτηση προσωπικού';

  @override
  String get ctaLookingForJob => 'Ζήτηση δουλειάς';

  @override
  String get ctaNewInMarket => 'Νέος/α στην αγορά';

  @override
  String get ctaOpenToOpportunities => 'Διαθέσιμος/η\nγια ευκαιρίες';

  @override
  String get timeJustNow => 'μόλις τώρα';

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes λεπτά πριν';
  }

  @override
  String timeHoursAgo(int hours) {
    return '$hours ώρες πριν';
  }

  @override
  String timeDaysAgo(int days) {
    return '$days μέρες πριν';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return '$weeks εβδομάδες πριν';
  }

  @override
  String get notLoggedIn => 'Δεν είσαι συνδεδεμένος';

  @override
  String profileCompletion(int percent) {
    return '$percent% ολοκληρωμένο';
  }

  @override
  String get email => 'Email';

  @override
  String get nickname => 'Όνομα χρήστη';

  @override
  String get age => 'Ηλικία';

  @override
  String get country => 'Χώρα Καταγωγής';

  @override
  String get work => 'Εργασία';

  @override
  String get changeAvatar => 'Αλλαγή Avatar';

  @override
  String get editProfile => 'Επεξεργασία Προφίλ';

  @override
  String get logout => 'Αποσύνδεση';

  @override
  String get privacyPolicy => 'Πολιτική Απορρήτου';

  @override
  String get helpSupport => 'Βοήθεια / Υποστήριξη';

  @override
  String get deleteAccount => 'Διαγραφή λογαριασμού';

  @override
  String get deleteAccountSubtitle => 'Αυτή η ενέργεια είναι μόνιμη.';

  @override
  String get deleteAccountConfirm =>
      'Θες σίγουρα να διαγράψεις τον λογαριασμό σου; Αυτή η ενέργεια δεν αναιρείται.';

  @override
  String get cancel => 'Άκυρο';

  @override
  String get delete => 'Διαγραφή';

  @override
  String get accountDeleted => 'Ο λογαριασμός διαγράφηκε.';

  @override
  String get deleteNeedsRecentLogin =>
      'Για λόγους ασφαλείας, κάνε ξανά σύνδεση και προσπάθησε πάλι.';

  @override
  String get error => 'Σφάλμα';

  @override
  String get supportTitle => 'Support';

  @override
  String get supportBody =>
      'Αν χρειάζεσαι βοήθεια, μπορείς να επικοινωνήσεις μαζί μας ή να δεις τις οδηγίες εδώ.';

  @override
  String get supportDeleteHintTitle => 'Πρόβλημα με διαγραφή λογαριασμού;';

  @override
  String get supportDeleteHintBody =>
      'Αν σου βγάλει μήνυμα ότι χρειάζεται πρόσφατη σύνδεση, κάνε Logout και ξανακάνε Login και μετά δοκίμασε πάλι.';

  @override
  String get supportPrivacyTitle => 'Ιδιωτικότητα & Δεδομένα';

  @override
  String get supportPrivacyBody =>
      'Τα δεδομένα σου αποθηκεύονται με ασφάλεια. Μπορείς να διαγράψεις τον λογαριασμό σου από τις Ρυθμίσεις.';

  @override
  String get tapToCopy => 'πάτα για αντιγραφή';

  @override
  String get copiedToClipboard => 'Αντιγράφηκε στο clipboard';

  @override
  String get mapTitle => 'Χάρτης';

  @override
  String get refresh => 'Ανανέωση';

  @override
  String get distance => 'Απόσταση';

  @override
  String get me => 'Εσύ';

  @override
  String mapHeaderSubtitle(int count, String km) {
    return '$count χρήστες κοντά σου • έως ${km}km';
  }

  @override
  String mapRadiusHint(int km, int maxKm) {
    return 'Δείχνει χρήστες μέχρι $km km (max $maxKm km)';
  }

  @override
  String get statusPrivateShort => '🔒 Private';

  @override
  String get statusOpenShort => '🌍 Open';

  @override
  String get statusAvailableShort => '🔍 Available';

  @override
  String get statusNewShort => '🧭 New';

  @override
  String get statusHiringShort => '📢 Hiring';

  @override
  String get tapForProfileHint =>
      'Πάτησε για προφίλ • Pin έχει privacy jitter ✅';

  @override
  String languageLabel(String lang) {
    return 'Γλώσσα: $lang';
  }

  @override
  String get saveUpper => 'ΑΠΟΘΗΚΕΥΣΗ';

  @override
  String get save => 'Αποθήκευση';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Επεξεργασία';

  @override
  String get maxShort => 'MAX';

  @override
  String get enterNickname => 'Βάλε όνομα χρήστη';

  @override
  String get nicknameTooShort => 'Τουλάχιστον 2 χαρακτήρες';

  @override
  String get enterAge => 'Βάλε ηλικία';

  @override
  String get ageMustBeNumber => 'Η ηλικία πρέπει να είναι αριθμός';

  @override
  String get ageMustBe18 => 'Πρέπει να είσαι 18+';

  @override
  String get ageInvalid => 'Βάλε έγκυρη ηλικία';

  @override
  String get errNicknameRequired => 'Βάλε όνομα χρήστη';

  @override
  String get errNicknameMin2 => 'Τουλάχιστον 2 χαρακτήρες';

  @override
  String get errAgeRequired => 'Βάλε ηλικία';

  @override
  String get errAgeMustBeNumber => 'Η ηλικία πρέπει να είναι αριθμός';

  @override
  String get errAge18plus => 'Πρέπει να είσαι 18+';

  @override
  String get errAgeInvalid => 'Βάλε έγκυρη ηλικία';

  @override
  String get selectJob => 'Διάλεξε Job';

  @override
  String get selectCountry => 'Διάλεξε Country';

  @override
  String get selectGender => 'Διάλεξε φύλο';

  @override
  String get selectLanguages => 'Διάλεξε γλώσσες';

  @override
  String get errPickJob => 'Διάλεξε επάγγελμα';

  @override
  String get errPickCountry => 'Διάλεξε χώρα καταγωγής';

  @override
  String get errPickResidence => 'Διάλεξε χώρα διαμονής';

  @override
  String get errPickGender => 'Διάλεξε φύλο';

  @override
  String get errPickLanguages => 'Επίλεξε τουλάχιστον μία γλώσσα';

  @override
  String get errPickWorkCountry => 'Διάλεξε χώρα εργασίας';

  @override
  String get errWorkCityRequired => 'Γράψε πόλη εργασίας';

  @override
  String get errCompanyRequired => 'Γράψε εταιρία';

  @override
  String get editProfileTitle => 'Επεξεργασία Προφίλ';

  @override
  String get otherDots => 'Άλλο…';

  @override
  String get customJob => 'Αν δεν βρεις το επάγγελμά σου, πληκτρολόγησέ το';

  @override
  String get customJobHint => 'Γράψε το επάγγελμά σου';

  @override
  String get customJobRequired => 'Γράψε το επάγγελμά σου';

  @override
  String get customCountry => 'Άλλη χώρα';

  @override
  String get customCountryHint => 'Γράψε τη χώρα σου';

  @override
  String get customCountryRequired => 'Γράψε τη χώρα σου';

  @override
  String get statusPickOne => 'Κατάσταση (διάλεξε 1)';

  @override
  String get statusNone => '— Καμία';

  @override
  String get statusPrivateSubtitle => 'Δεν δείχνεις status στους άλλους';

  @override
  String get searchNicknameOrEmail => 'Ψάξε nickname ή email…';

  @override
  String get gender => 'Φύλο';

  @override
  String get genderMale => 'Άντρας';

  @override
  String get genderFemale => 'Γυναίκα';

  @override
  String get genderOther => 'Άλλο';

  @override
  String get languages => 'Γλώσσες';

  @override
  String get spokenLanguages => 'Ομιλούμενες γλώσσες';

  @override
  String get workSection => 'Εργασία';

  @override
  String get worksNow => 'Δουλεύω αυτή τη στιγμή';

  @override
  String get companyHint => 'π.χ. Google, IKEA…';

  @override
  String get workCountryOptional => 'Χώρα εργασίας';

  @override
  String get selectWorkCountry => 'Διάλεξε χώρα εργασίας';

  @override
  String get workCityOptional => 'Πόλη εργασίας';

  @override
  String get pastJobsTitle => 'Προηγούμενες δουλειές (max 3)';

  @override
  String get pastJobsEmpty => 'Δεν υπάρχουν προηγούμενες δουλειές.';

  @override
  String pastJobsAddCount(int count) {
    return 'Προσθήκη ($count/3)';
  }

  @override
  String get pastJobAddTitle => 'Προσθήκη δουλειάς';

  @override
  String get pastJobEditTitle => 'Επεξεργασία δουλειάς';

  @override
  String get pastJobFieldTitle => 'Τίτλος';

  @override
  String get pastJobHintTitle => 'π.χ. Barista';

  @override
  String get pastJobFieldSector => 'Κλάδος';

  @override
  String get pastJobHintSector => 'π.χ. Hospitality';

  @override
  String get pastJobFieldCountry => 'Χώρα';

  @override
  String get pastJobFieldCity => 'Πόλη';

  @override
  String get pastJobHintCity => 'π.χ. Αθήνα';

  @override
  String get company => 'Εταιρία';

  @override
  String languagesPickerTitle(int count, int max) {
    return 'Γλώσσες ($count/$max)';
  }

  @override
  String get noChatsYet => 'Δεν έχεις μηνύματα ακόμα.';

  @override
  String get chatDeleteTitle => 'Διαγραφή συνομιλίας';

  @override
  String get chatDeleteBody => 'Θες να διαγραφεί μόνο για σένα ή για όλους;';

  @override
  String get chatDeleteOnlyMe => 'Μόνο για μένα';

  @override
  String get chatDeleteForAll => 'Για όλους';

  @override
  String get confirmTitle => 'Σίγουρα;';

  @override
  String get chatDeleteForAllConfirmBody =>
      'Αυτό θα διαγράψει τη συνομιλία για όλους (μόνιμα).';

  @override
  String get jobMarketplace => 'Job Marketplace';

  @override
  String jobMarketplaceCount(int count) {
    return '$count αγγελίες • Job Marketplace';
  }

  @override
  String get jobsFilterAll => 'Όλα';

  @override
  String get jobsFilterHiring => '📢 Πρόσληψη';

  @override
  String get jobsFilterJobSeek => '🔍 Αναζήτηση εργασίας';

  @override
  String get jobsCategoryAll => 'Όλα';

  @override
  String get jobCategoryJobs => '💼 Εργασία';

  @override
  String get jobCategoryCollaboration => '🤝 Συνεργασία';

  @override
  String get jobCategoryTasks => '✅ Εργασίες';

  @override
  String get jobCategoryMiniJobs => '⚡ Mini Εργασίες';

  @override
  String get jobsEmpty => 'Δεν υπάρχουν αγγελίες ακόμα.';

  @override
  String get jobDeleteTitle => 'Διαγραφή αγγελίας;';

  @override
  String get jobDeleteBody => 'Θες σίγουρα να τη διαγράψεις;';

  @override
  String jobsByAuthor(String name) {
    return 'Από: $name';
  }

  @override
  String get jobsMineBadge => 'Δικό σου';

  @override
  String get selectCountryOptional => 'Επίλεξε χώρα (προαιρετικό)';

  @override
  String get workCityAreaOptional => 'Πόλη / Περιοχή εργασίας (προαιρετικό)';

  @override
  String get notifyJobPosts => 'Ειδοποιήσεις αγγελιών';

  @override
  String get howItWorksBtn => 'Πώς φτιάχτηκε / Πώς δουλεύει';

  @override
  String get termsOfService => 'Όροι χρήσης';

  @override
  String get completeProfileTitle => 'Συμπλήρωσε το προφίλ σου';

  @override
  String get completeProfileSubtitle =>
      'Συμπλήρωσε τα υποχρεωτικά πεδία για να εμφανιστείς στην κοινότητα.';

  @override
  String get other => 'Άλλο…';

  @override
  String get searchCountry => 'Αναζήτηση χώρας…';

  @override
  String get pickCountry => 'Επίλεξε χώρα';

  @override
  String get searchJob => 'Αναζήτηση επαγγέλματος…';

  @override
  String get pickJob => 'Επίλεξε επάγγελμα';

  @override
  String get job => 'Επάγγελμα';

  @override
  String get loginTitle => 'Σύνδεση';

  @override
  String get password => 'Κωδικός';

  @override
  String get loginButton => 'Σύνδεση';

  @override
  String get googleSignIn => 'Συνέχεια με Google';

  @override
  String get captchaWrong => 'Λάθος απάντηση';

  @override
  String get captchaRefresh => 'Νέα ερώτηση';

  @override
  String get noAccount => 'Δεν έχεις λογαριασμό;';

  @override
  String get registerBtn => 'Εγγραφή';

  @override
  String get registerTitle => 'Δημιουργία λογαριασμού';

  @override
  String get infoDemo => 'Οδηγίες / Demo';

  @override
  String get welcomeTitle => 'Καλώς ήρθες!';

  @override
  String get demoChatTitle => 'Παράδειγμα συνομιλίας';

  @override
  String get continueBtn => 'Συνέχεια';

  @override
  String get closeBtn => 'Κλείσιμο';

  @override
  String get jobsBannerTitle => 'Ψάχνεις δουλειά;';

  @override
  String get jobsBannerSubtitle => 'Δες τις αγγελίες τώρα →';

  @override
  String get jobsBannerButton => 'Αγγελίες';

  @override
  String get lastSeenOffline => 'εκτός σύνδεσης';

  @override
  String get lastSeenJustNow => 'τελευταία φορά: μόλις τώρα';

  @override
  String lastSeenMinutes(int minutes) => 'τελευταία φορά: πριν $minutes λεπτά';

  @override
  String lastSeenHours(int hours) => 'τελευταία φορά: πριν $hours ώρες';

  @override
  String lastSeenDays(int days) => 'τελευταία φορά: πριν $days ημέρες';

  @override
  String get chatTyping => 'γράφει…';

  @override
  String get chatToday => 'Σήμερα';

  @override
  String get chatYesterday => 'Χθες';
  @override
  String get filterResidence => 'Χώρα Διαμονής';

  @override
  String get workModeLabel => 'Τρόπος εργασίας';

  @override
  String get workModeRemote => 'Εξ αποστάσεως';

  @override
  String get workModeHybrid => 'Υβριδική';

  @override
  String get workModeOnsite => 'Επιτόπου';

  @override
  String get jobTimerRefresh => 'Ανανεώνεται σε';

  @override
  String get jobTimerTitle => 'Timer αγγελίας';

  @override
  String get jobTimerDisabled => 'Timer απενεργοποιημένος';


  @override
  String get msgActionsTitle => 'Μήνυμα';

  @override
  String get msgActionsSubtitle => 'Τι θες να κάνεις;';

  @override
  String get msgDeleteForMe => 'Διαγραφή για μένα';

  @override
  String get msgDeleteForAll => 'Διαγραφή για όλους';

  @override
  String get msgDeleteForAllTitle => 'Διαγραφή για όλους;';

  @override
  String get msgDeleteForAllBody => 'Αυτό θα διαγράψει το μήνυμα για όλους (μόνιμα).';

  @override
  String get msgReportMessage => 'Report μήνυμα';

  @override
  String get reportUserAction => 'Report χρήστη';

  @override
  String get reportTitle => 'Αναφορά';

  @override
  String get reportReasonLabel => 'Λόγος';

  @override
  String get reportDetailsLabel => 'Λεπτομέρειες (προαιρετικό)';

  @override
  String get reportSend => 'Αποστολή';

  @override
  String get reportSent => 'Η αναφορά στάλθηκε.';

  @override
  String get errAlreadyReported => 'Έχεις ήδη κάνει report.';

  @override
  String get errReportLimit => 'Έφτασες το όριο 3 reports για σήμερα.';

  @override
  String get errPermissionDenied => 'Δεν επιτρέπεται αυτή η ενέργεια.';

  @override
  String get errGeneric => 'Κάτι πήγε στραβά. Δοκίμασε ξανά.';

  @override
  String get chatMessageHint => 'Γράψε μήνυμα...';

  @override
  String get reportReasonSpam => 'Spam/Scam';

  @override
  String get reportReasonHarassment => 'Παρενόχληση';

  @override
  String get reportReasonHate => 'Hate/Ρατσισμός';

  @override
  String get reportReasonSexual => 'Σεξουαλικό περιεχόμενο';

  @override
  String get reportReasonThreat => 'Απειλές/Βία';

  @override
  String get reportReasonFake => 'Ψεύτικο προφίλ';

  @override
  String get reportReasonOther => 'Άλλο';


  @override
  String get memberSince => 'Μέλος από';

  @override
  String get fullName => 'Όνομα χρήστη';

  @override
  String get businessOwnerBannerTitle => '👑 Επιχείρηση';

  @override
  String get businessOwnerBannerSubtitle => 'Εμφανίζεσαι ως επιχείρηση στην κοινότητα.';

  @override
  String get filters => 'Φίλτρα';

  @override
  String get apply => 'Εφαρμογή';

  @override
  String get onlineStatus => 'Σε σύνδεση';

  @override
  String get offlineStatus => 'Εκτός σύνδεσης';

  @override
  String get lastSeenLabel => 'Τελευταία σύνδεση';

  @override
  String get locationShort => 'Τοποθεσία';

  @override
  String get viewPost => '📋 Δες αγγελία';

  @override
  String get newMessage => 'Νέο μήνυμα';

  @override
  String get userNotFound => 'Δεν βρέθηκε χρήστης.';

  @override
  String get jobPost => 'Αγγελία';

  @override
  String get jobPostNoLongerExists => 'Η αγγελία δεν υπάρχει πλέον.';

  @override
  String get translate => 'Μετάφραση';

  @override
  String get translating => 'Μετάφραση…';

  @override
  String get original => 'Πρωτότυπο';

  @override
  String get alreadyInAppLanguage => 'Το κείμενο είναι ήδη στη γλώσσα της εφαρμογής.';

  @override
  String get jobAuthorNotFound => 'Δεν βρέθηκε ο δημιουργός της αγγελίας.';

  @override
  String get ownPost => 'Αυτή είναι δική σου αγγελία.';

  @override
  String get usageInstructions => 'Οδηγίες χρήσης';

  @override
  String get iconsGuide => 'Οδηγός εικονιδίων';

  @override
  String get errEmailRequired => 'Βάλε email';

  @override
  String get errEmailInvalid => 'Μη έγκυρο email';

  @override
  String get errPasswordRequired => 'Βάλε κωδικό';

  @override
  String get errPasswordMin6 => 'Τουλάχιστον 6 χαρακτήρες';

  @override
  String errFieldRequired(String label) => 'Συμπλήρωσε: $label';

  @override
  String get helpUsersListTitle => 'Λίστα χρηστών';

  @override
  String get helpUsersListBody =>
      'Βλέπεις όλους τους εγγεγραμμένους χρήστες. Πάτα πάνω σε έναν χρήστη για να δεις το πλήρες προφίλ του.';

  @override
  String get helpFiltersTitle => 'Φίλτρα αναζήτησης';

  @override
  String get helpFiltersBody =>
      'Χρησιμοποίησε τα φίλτρα (χώρα / επάγγελμα) στην κορυφή της λίστας για να βρεις γρήγορα αυτό που ψάχνεις.';

  @override
  String get helpNewBadgeTitle => 'NEW badge';

  @override
  String get helpNewBadgeBody =>
      'Το κόκκινο "NEW" εμφανίζεται δίπλα στο κουμπί επικοινωνίας όταν ο χρήστης έχει ενεργή αγγελία ζήτησης προσωπικού (Hiring).';

  @override
  String get helpTimerTitle => 'Χρονόμετρο αγγελίας';

  @override
  String get helpTimerBody =>
      'Κάτω από το κουμπί επικοινωνίας εμφανίζεται χρονόμετρο countdown 1 ώρας για αγγελίες Hiring — δείχνει πόσο απομένει μέχρι την επόμενη ανανέωση.';

  @override
  String get helpSendMsgTitle => 'Αποστολή μηνύματος';

  @override
  String get helpSendMsgBody =>
      'Πάτα το κουμπί δίπλα σε κάθε χρήστη για να του στείλεις μήνυμα. Κόκκινο dot στην καρτέλα "Chat" σημαίνει ότι έχεις αδιάβαστα μηνύματα.';

  @override
  String get helpJobPostsTitle => 'Αγγελίες εργασίας';

  @override
  String get helpJobPostsBody =>
      'Από την καρτέλα "Αγγελίες" βλέπεις όλες τις ενεργές αγγελίες ή δημοσιεύεις τη δική σου. Κόκκινο dot στην καρτέλα σημαίνει νέα αγγελία.';

  @override
  String get helpMapTitle => 'Χάρτης';

  @override
  String get helpMapBody =>
      'Από την καρτέλα "Χάρτης" βλέπεις τους χρήστες γεωγραφικά γύρω σου.';

  @override
  String get helpProfileTitle => 'Προφίλ & Ρυθμίσεις';

  @override
  String get helpProfileBody =>
      'Από την καρτέλα "Προφίλ" μπορείς να επεξεργαστείς τα στοιχεία σου, να δημοσιεύσεις αγγελία (Hiring / Job Seeking), να ενεργοποιήσεις ή απενεργοποιήσεις το χρονόμετρο και να αλλάξεις τις ρυθμίσεις σου.';
}