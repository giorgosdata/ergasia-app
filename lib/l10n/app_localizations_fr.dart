// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'Accueil';

  @override
  String get jobs => 'Emplois';

  @override
  String get chat => 'Chat';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Paramètres';

  @override
  String get language => 'Langue';

  @override
  String get dash => '—';

  @override
  String get open => 'Ouvert';

  @override
  String get newJobs => 'Nouvelles offres d\'emploi';

  @override
  String get seeAll => 'Voir tout';

  @override
  String get newGeneric => 'Nouveau';

  @override
  String newJobSnack(String title) {
    return 'Nouvelle offre d\'emploi : $title';
  }

  @override
  String jobsNoAccess(String error) {
    return 'Je n\'ai pas accès aux offres d\'emploi (règles) : $error';
  }

  @override
  String get noTitle => '(Sans titre)';

  @override
  String get filterCountry => "Pays d'origine";

  @override
  String get filterJob => 'Emploi';

  @override
  String get allFem => 'Toutes';

  @override
  String get allNeut => 'Tous';

  @override
  String get clearFilters => 'Effacer';

  @override
  String usersCount(int count) {
    return '$count utilisateurs';
  }

  @override
  String get noUsersFoundWithFilters =>
      'Aucun utilisateur trouvé avec ces filtres.';

  @override
  String get userGeneric => 'Utilisateur';

  @override
  String get jobTypeHiring => '📢 Recrutement';

  @override
  String get jobTypeJobSeeking => '🔍 Recherche d\'emploi';

  @override
  String get statusPrivate => '🔒 Privé';

  @override
  String get statusHiring => '📢 Recrutement';

  @override
  String get statusOpenToWork => '🔍 Ouvert aux opportunités';

  @override
  String get statusOpenToOpportunities => '🤝 Ouvert aux propositions';

  @override
  String get statusNewInMarket => '🧭 Nouveau sur le marché du travail';

  @override
  String get ctaSendMessage => 'Envoyer un message';

  @override
  String get ctaHiring => 'Recrutement';

  @override
  String get ctaLookingForJob => 'À la recherche d\'un emploi';

  @override
  String get ctaNewInMarket => 'Nouveau sur le marché';

  @override
  String get ctaOpenToOpportunities => 'Ouvert aux opportunités';

  @override
  String get timeJustNow => 'à l\'instant';

  @override
  String timeMinutesAgo(int minutes) {
    return 'il y a $minutes min';
  }

  @override
  String timeHoursAgo(int hours) {
    return 'il y a $hours heures';
  }

  @override
  String timeDaysAgo(int days) {
    return 'il y a $days jours';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return 'il y a $weeks semaines';
  }

  @override
  String get notLoggedIn => 'Non connecté';

  @override
  String profileCompletion(int percent) {
    return '$percent% complété';
  }

  @override
  String get email => 'E-mail';

  @override
  String get nickname => 'Pseudo';

  @override
  String get age => 'Âge';

  @override
  String get country => "Pays d'origine";

  @override
  String get work => 'Travail';

  @override
  String get changeAvatar => 'Changer l\'avatar';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get helpSupport => 'Aide / Support';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountSubtitle => 'Cette action est permanente.';

  @override
  String get deleteAccountConfirm =>
      'Êtes-vous sûr de vouloir supprimer votre compte ? Cette action est irréversible.';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get accountDeleted => 'Compte supprimé.';

  @override
  String get deleteNeedsRecentLogin =>
      'Pour des raisons de sécurité, veuillez vous reconnecter et réessayer.';

  @override
  String get error => 'Erreur';

  @override
  String get supportTitle => 'Support';

  @override
  String get supportBody =>
      'Si vous avez besoin d\'aide, vous pouvez nous contacter ou lire le guide ici.';

  @override
  String get supportDeleteHintTitle => 'Problème pour supprimer votre compte ?';

  @override
  String get supportDeleteHintBody =>
      'Si vous voyez un message concernant la nécessité d\'une connexion récente, déconnectez-vous, reconnectez-vous, puis essayez de supprimer le compte.';

  @override
  String get supportPrivacyTitle => 'Confidentialité et données';

  @override
  String get supportPrivacyBody =>
      'Vos données sont stockées en toute sécurité. Vous pouvez supprimer votre compte depuis les Paramètres.';

  @override
  String get tapToCopy => 'appuyer pour copier';

  @override
  String get copiedToClipboard => 'Copié dans le presse-papiers';

  @override
  String get mapTitle => 'Carte';

  @override
  String get refresh => 'Actualiser';

  @override
  String get distance => 'Distance';

  @override
  String get me => 'Vous';

  @override
  String mapHeaderSubtitle(int count, String km) {
    return '$count utilisateurs à proximité • jusqu\'à ${km}km';
  }

  @override
  String mapRadiusHint(int km, int maxKm) {
    return 'Affiche les utilisateurs jusqu\'à $km km (max $maxKm km)';
  }

  @override
  String get statusPrivateShort => '🔒 Privé';

  @override
  String get statusOpenShort => '🌍 Ouvert';

  @override
  String get statusAvailableShort => '🔍 Disponible';

  @override
  String get statusNewShort => '🧭 Nouveau';

  @override
  String get statusHiringShort => '📢 Recrutement';

  @override
  String get tapForProfileHint =>
      'Appuyer pour voir le profil • L\'épingle a un décalage de confidentialité ✅';

  @override
  String languageLabel(String lang) {
    return 'Langue : $lang';
  }

  @override
  String get saveUpper => 'ENREGISTRER';

  @override
  String get save => 'Enregistrer';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Modifier';

  @override
  String get maxShort => 'MAX';

  @override
  String get enterNickname => 'Entrez un pseudo';

  @override
  String get nicknameTooShort => 'Au moins 2 caractères';

  @override
  String get enterAge => 'Entrez votre âge';

  @override
  String get ageMustBeNumber => 'L\'âge doit être un nombre';

  @override
  String get ageMustBe18 => 'Vous devez avoir 18 ans ou plus';

  @override
  String get ageInvalid => 'Entrez un âge valide';

  @override
  String get errNicknameRequired => 'Entrez un pseudo';

  @override
  String get errNicknameMin2 => 'Au moins 2 caractères';

  @override
  String get errAgeRequired => 'Entrez votre âge';

  @override
  String get errAgeMustBeNumber => 'L\'âge doit être un nombre';

  @override
  String get errAge18plus => 'Vous devez avoir 18 ans ou plus';

  @override
  String get errAgeInvalid => 'Entrez un âge valide';

  @override
  String get selectJob => 'Sélectionner un emploi';

  @override
  String get selectCountry => 'Sélectionner un pays';

  @override
  String get selectGender => 'Sélectionner un genre';

  @override
  String get selectLanguages => 'Sélectionner des langues';

  @override
  String get errPickJob => 'Sélectionner un emploi';

  @override
  String get errPickCountry => 'Sélectionner un pays';

  @override
  String get errPickResidence => 'Sélectionner le pays de résidence';

  @override
  String get errPickGender => 'Sélectionner un genre';

  @override
  String get errPickLanguages => 'Sélectionner au moins une langue';

  @override
  String get errPickWorkCountry => 'Sélectionner le pays de travail';

  @override
  String get errWorkCityRequired => 'Entrez la ville de travail';

  @override
  String get errCompanyRequired => 'Entrez le nom de l\'entreprise';

  @override
  String get editProfileTitle => 'Modifier le profil';

  @override
  String get otherDots => 'Autre…';

  @override
  String get customJob => 'Emploi personnalisé';

  @override
  String get customJobHint => 'Écrivez votre emploi';

  @override
  String get customJobRequired => 'Écrivez votre emploi';

  @override
  String get customCountry => 'Pays personnalisé';

  @override
  String get customCountryHint => 'Écrivez votre pays';

  @override
  String get customCountryRequired => 'Écrivez votre pays';

  @override
  String get statusPickOne => 'Statut (choisir 1)';

  @override
  String get statusNone => '— Aucun';

  @override
  String get statusPrivateSubtitle => 'Votre statut est caché des autres';

  @override
  String get searchNicknameOrEmail => 'Rechercher un pseudo ou un e-mail…';

  @override
  String get gender => 'Genre';

  @override
  String get genderMale => 'Masculin';

  @override
  String get genderFemale => 'Féminin';

  @override
  String get genderOther => 'Autre';

  @override
  String get languages => 'Langues';

  @override
  String get spokenLanguages => 'Langues parlées';

  @override
  String get workSection => 'Travail';

  @override
  String get worksNow => 'Travaille actuellement';

  @override
  String get companyHint => 'ex. Google, IKEA…';

  @override
  String get workCountryOptional => 'Pays de travail';

  @override
  String get selectWorkCountry => 'Sélectionner le pays de travail';

  @override
  String get workCityOptional => 'Ville / zone de travail';

  @override
  String get pastJobsTitle => 'Emplois passés (max 3)';

  @override
  String get pastJobsEmpty => 'Aucun emploi passé pour l\'instant.';

  @override
  String pastJobsAddCount(int count) {
    return 'Ajouter ($count/3)';
  }

  @override
  String get pastJobAddTitle => 'Ajouter un emploi passé';

  @override
  String get pastJobEditTitle => 'Modifier un emploi passé';

  @override
  String get pastJobFieldTitle => 'Titre';

  @override
  String get pastJobHintTitle => 'ex. Barista';

  @override
  String get pastJobFieldSector => 'Secteur';

  @override
  String get pastJobHintSector => 'ex. Hôtellerie';

  @override
  String get pastJobFieldCountry => 'Pays';

  @override
  String get pastJobFieldCity => 'Ville';

  @override
  String get pastJobHintCity => 'ex. Athènes';

  @override
  String get company => 'Entreprise';

  @override
  String languagesPickerTitle(int count, int max) {
    return 'Langues ($count/$max)';
  }

  @override
  String get noChatsYet => 'Vous n\'avez pas encore de messages.';

  @override
  String get chatDeleteTitle => 'Supprimer le chat';

  @override
  String get chatDeleteBody =>
      'Voulez-vous le supprimer uniquement pour vous ou pour tout le monde ?';

  @override
  String get chatDeleteOnlyMe => 'Seulement pour moi';

  @override
  String get chatDeleteForAll => 'Pour tout le monde';

  @override
  String get confirmTitle => 'Êtes-vous sûr ?';

  @override
  String get chatDeleteForAllConfirmBody =>
      'Cela supprimera le chat pour tout le monde (définitivement).';

  @override
  String get jobMarketplace => 'Marché de l\'emploi';

  @override
  String jobMarketplaceCount(int count) {
    return '$count annonces • Marché de l\'emploi';
  }

  @override
  String get jobsFilterAll => 'Tous';

  @override
  String get jobsFilterHiring => '📢 Recrutement';

  @override
  String get jobsFilterJobSeek => '🔍 Cherche emploi';

  @override
  String get jobsCategoryAll => 'Tous';

  @override
  String get jobCategoryJobs => '💼 Emplois';

  @override
  String get jobCategoryCollaboration => '🤝 Collaboration';

  @override
  String get jobCategoryTasks => '✅ Tâches';

  @override
  String get jobCategoryMiniJobs => '⚡ Mini emplois';

  @override
  String get jobsEmpty => 'Aucune annonce pour l\'instant.';

  @override
  String get jobDeleteTitle => 'Supprimer l\'annonce ?';

  @override
  String get jobDeleteBody => 'Êtes-vous sûr de vouloir le supprimer ?';

  @override
  String jobsByAuthor(String name) {
    return 'Par : $name';
  }

  @override
  String get jobsMineBadge => 'La vôtre';

  @override
  String get selectCountryOptional => 'Sélectionner un pays (optionnel)';

  @override
  String get workCityAreaOptional => 'Ville/zone de travail (optionnel)';

  @override
  String get notifyJobPosts => 'Notifications d\'offres';

  @override
  String get howItWorksBtn => 'Comment ça marche';

  @override
  String get termsOfService => 'Conditions d\'utilisation';

  @override
  String get completeProfileTitle => 'Complétez votre profil';

  @override
  String get completeProfileSubtitle =>
      'Remplissez les champs obligatoires pour apparaître dans la communauté.';

  @override
  String get other => 'Autre…';

  @override
  String get searchCountry => 'Chercher un pays…';

  @override
  String get pickCountry => 'Choisissez un pays';

  @override
  String get searchJob => 'Chercher un emploi…';

  @override
  String get pickJob => 'Choisissez un emploi';

  @override
  String get job => 'Emploi';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get password => 'Mot de passe';

  @override
  String get loginButton => 'Connexion';

  @override
  String get googleSignIn => 'Continuer avec Google';

  @override
  String get captchaWrong => 'Mauvaise réponse';

  @override
  String get captchaRefresh => 'Nouvelle question';

  @override
  String get noAccount => 'Pas de compte ?';

  @override
  String get registerBtn => 'S\'inscrire';

  @override
  String get registerTitle => 'Créer un compte';

  @override
  String get infoDemo => 'Info / Démo';

  @override
  String get welcomeTitle => 'Bienvenue !';

  @override
  String get demoChatTitle => 'Exemple de chat';

  @override
  String get continueBtn => 'Continuer';

  @override
  String get closeBtn => 'Fermer';

  @override
  String get jobsBannerTitle => 'Vous cherchez un emploi ?';

  @override
  String get jobsBannerSubtitle => 'Voir les annonces maintenant →';

  @override
  String get jobsBannerButton => 'Annonces';

  @override
  String get lastSeenOffline => 'hors ligne';

  @override
  String get lastSeenJustNow => "vu: à l'instant";

  @override
  String lastSeenMinutes(int minutes) => 'vu: il y a $minutes min';

  @override
  String lastSeenHours(int hours) => 'vu: il y a $hours h';

  @override
  String lastSeenDays(int days) => 'vu: il y a $days jours';

  @override
  String get chatTyping => 'écrit…';

  @override
  String get chatToday => "Aujourd'hui";

  @override
  String get chatYesterday => 'Hier';
  @override
  String get filterResidence => 'Pays de résidence';

  @override
  String get workModeLabel => 'Mode de travail';

  @override
  String get workModeRemote => 'Télétravail';

  @override
  String get workModeHybrid => 'Hybride';

  @override
  String get workModeOnsite => 'Présentiel';

  @override
  String get jobTimerTitle => 'Job Ad Timer';

  @override
  String get jobTimerDisabled => 'Timer disabled';

  @override
  String get jobTimerRefresh => 'Renouvellement dans';


  @override
  String get msgActionsTitle => 'Message';

  @override
  String get msgActionsSubtitle => 'Que veux-tu faire ?';

  @override
  String get msgDeleteForMe => 'Supprimer pour moi';

  @override
  String get msgDeleteForAll => 'Supprimer pour tous';

  @override
  String get msgDeleteForAllTitle => 'Supprimer pour tous ?';

  @override
  String get msgDeleteForAllBody => 'Cela supprimera définitivement le message pour tout le monde.';

  @override
  String get msgReportMessage => 'Signaler le message';

  @override
  String get reportUserAction => 'Signaler l\'utilisateur';

  @override
  String get reportTitle => 'Signalement';

  @override
  String get reportReasonLabel => 'Raison';

  @override
  String get reportDetailsLabel => 'Détails (facultatif)';

  @override
  String get reportSend => 'Envoyer';

  @override
  String get reportSent => 'Signalement envoyé.';

  @override
  String get errAlreadyReported => 'Vous avez déjà soumis un signalement.';

  @override
  String get errReportLimit => 'Vous avez atteint la limite de signalements pour aujourd\'hui (3).';

  @override
  String get errPermissionDenied => 'Cette action n\'est pas autorisée.';

  @override
  String get errGeneric => 'Une erreur s\'est produite. Veuillez réessayer.';

  @override
  String get chatMessageHint => 'Écrire un message...';

  @override
  String get reportReasonSpam => 'Spam/Arnaque';

  @override
  String get reportReasonHarassment => 'Harcèlement';

  @override
  String get reportReasonHate => 'Discours haineux/Racisme';

  @override
  String get reportReasonSexual => 'Contenu sexuel';

  @override
  String get reportReasonThreat => 'Menaces/Violence';

  @override
  String get reportReasonFake => 'Faux profil';

  @override
  String get reportReasonOther => 'Autre';


  @override
  String get memberSince => 'Membre depuis';

  @override
  String get fullName => "Nom d'utilisateur";

  @override
  String get businessOwnerBannerTitle => '👑 Propriétaire d\'entreprise';

  @override
  String get businessOwnerBannerSubtitle => 'Votre profil est marqué comme propriétaire d\'entreprise.';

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
