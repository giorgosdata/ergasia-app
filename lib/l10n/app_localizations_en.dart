// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'Home';

  @override
  String get jobs => 'Jobs';

  @override
  String get chat => 'Chat';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get dash => '—';

  @override
  String get open => 'Open';

  @override
  String get newJobs => 'New job posts';

  @override
  String get seeAll => 'See all';

  @override
  String get newGeneric => 'New';

  @override
  String newJobSnack(String title) {
    return 'New job post: $title';
  }

  @override
  String jobsNoAccess(String error) {
    return 'I don\'t have access to job posts (rules): $error';
  }

  @override
  String get noTitle => '(No title)';

  @override
  String get filterCountry => 'Country of Origin';

  @override
  String get filterJob => 'Job';

  @override
  String get allFem => 'All';

  @override
  String get allNeut => 'All';

  @override
  String get clearFilters => 'Clear';

  @override
  String usersCount(int count) {
    return '$count users';
  }

  @override
  String get noUsersFoundWithFilters => 'No users found with these filters.';

  @override
  String get userGeneric => 'User';

  @override
  String get jobTypeHiring => '📢 Hiring';

  @override
  String get jobTypeJobSeeking => '🔍 Job Seeking';

  @override
  String get statusPrivate => '🔒 Private';

  @override
  String get statusHiring => '📢 Hiring';

  @override
  String get statusOpenToWork => '🔍 Open to work';

  @override
  String get statusOpenToOpportunities => '🤝 Open to proposals';

  @override
  String get statusNewInMarket => '🧭 New to the job market';

  @override
  String get ctaSendMessage => 'Send message';

  @override
  String get ctaHiring => 'Hiring';

  @override
  String get ctaLookingForJob => 'Looking for a job';

  @override
  String get ctaNewInMarket => 'New in the market';

  @override
  String get ctaOpenToOpportunities => 'Open to opportunities';

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes min ago';
  }

  @override
  String timeHoursAgo(int hours) {
    return '$hours hours ago';
  }

  @override
  String timeDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return '$weeks weeks ago';
  }

  @override
  String get notLoggedIn => 'Not logged in';

  @override
  String profileCompletion(int percent) {
    return '$percent% complete';
  }

  @override
  String get email => 'Email';

  @override
  String get nickname => 'Nickname';

  @override
  String get age => 'Age';

  @override
  String get country => 'Country of Origin';

  @override
  String get work => 'Work';

  @override
  String get changeAvatar => 'Change Avatar';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get logout => 'Logout';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get helpSupport => 'Help / Support';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountSubtitle => 'This action is permanent.';

  @override
  String get deleteAccountConfirm =>
      'Are you sure you want to delete your account? This can’t be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get accountDeleted => 'Account deleted.';

  @override
  String get deleteNeedsRecentLogin =>
      'For security reasons, please sign in again and try again.';

  @override
  String get error => 'Error';

  @override
  String get supportTitle => 'Support';

  @override
  String get supportBody =>
      'If you need help, you can contact us or read the guidance here.';

  @override
  String get supportDeleteHintTitle => 'Trouble deleting your account?';

  @override
  String get supportDeleteHintBody =>
      'If you see a message about requiring a recent login, log out, log in again, then try deleting the account.';

  @override
  String get supportPrivacyTitle => 'Privacy & Data';

  @override
  String get supportPrivacyBody =>
      'Your data is stored securely. You can delete your account from Settings.';

  @override
  String get tapToCopy => 'tap to copy';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get mapTitle => 'Map';

  @override
  String get refresh => 'Refresh';

  @override
  String get distance => 'Distance';

  @override
  String get me => 'You';

  @override
  String mapHeaderSubtitle(int count, String km) {
    return '$count users nearby • up to ${km}km';
  }

  @override
  String mapRadiusHint(int km, int maxKm) {
    return 'Shows users up to $km km (max $maxKm km)';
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
  String get tapForProfileHint => 'Tap for profile • Pin has privacy jitter ✅';

  @override
  String languageLabel(String lang) {
    return 'Lang: $lang';
  }

  @override
  String get saveUpper => 'SAVE';

  @override
  String get save => 'Save';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Edit';

  @override
  String get maxShort => 'MAX';

  @override
  String get enterNickname => 'Enter nickname';

  @override
  String get nicknameTooShort => 'At least 2 characters';

  @override
  String get enterAge => 'Enter age';

  @override
  String get ageMustBeNumber => 'Age must be a number';

  @override
  String get ageMustBe18 => 'You must be 18+';

  @override
  String get ageInvalid => 'Enter a valid age';

  @override
  String get errNicknameRequired => 'Enter nickname';

  @override
  String get errNicknameMin2 => 'At least 2 characters';

  @override
  String get errAgeRequired => 'Enter age';

  @override
  String get errAgeMustBeNumber => 'Age must be a number';

  @override
  String get errAge18plus => 'You must be 18+';

  @override
  String get errAgeInvalid => 'Enter a valid age';

  @override
  String get selectJob => 'Select job';

  @override
  String get selectCountry => 'Select country';

  @override
  String get selectGender => 'Select gender';

  @override
  String get selectLanguages => 'Select languages';

  @override
  String get errPickJob => 'Select job';

  @override
  String get errPickCountry => 'Select country';

  @override
  String get errPickResidence => 'Select country of residence';

  @override
  String get errPickGender => 'Select gender';

  @override
  String get errPickLanguages => 'Select at least one language';

  @override
  String get errPickWorkCountry => 'Select work country';

  @override
  String get errWorkCityRequired => 'Enter work city';

  @override
  String get errCompanyRequired => 'Enter company name';

  @override
  String get editProfileTitle => 'Edit Profile';

  @override
  String get otherDots => 'Other…';

  @override
  String get customJob => 'Custom job';

  @override
  String get customJobHint => 'Write your job';

  @override
  String get customJobRequired => 'Write your job';

  @override
  String get customCountry => 'Custom country';

  @override
  String get customCountryHint => 'Write your country';

  @override
  String get customCountryRequired => 'Write your country';

  @override
  String get statusPickOne => 'Status (choose 1)';

  @override
  String get statusNone => '— None';

  @override
  String get statusPrivateSubtitle => 'Your status is hidden from others';

  @override
  String get searchNicknameOrEmail => 'Search nickname or email…';

  @override
  String get gender => 'Gender';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderOther => 'Other';

  @override
  String get languages => 'Languages';

  @override
  String get spokenLanguages => 'Spoken Languages';

  @override
  String get workSection => 'Work';

  @override
  String get worksNow => 'Currently working';

  @override
  String get companyHint => 'e.g. Google, IKEA…';

  @override
  String get workCountryOptional => 'Work country';

  @override
  String get selectWorkCountry => 'Select work country';

  @override
  String get workCityOptional => 'Work city / area';

  @override
  String get pastJobsTitle => 'Past jobs (max 3)';

  @override
  String get pastJobsEmpty => 'No past jobs yet.';

  @override
  String pastJobsAddCount(int count) {
    return 'Add ($count/3)';
  }

  @override
  String get pastJobAddTitle => 'Add past job';

  @override
  String get pastJobEditTitle => 'Edit past job';

  @override
  String get pastJobFieldTitle => 'Title';

  @override
  String get pastJobHintTitle => 'e.g. Barista';

  @override
  String get pastJobFieldSector => 'Sector';

  @override
  String get pastJobHintSector => 'e.g. Hospitality';

  @override
  String get pastJobFieldCountry => 'Country';

  @override
  String get pastJobFieldCity => 'City';

  @override
  String get pastJobHintCity => 'e.g. Athens';

  @override
  String get company => 'Company';

  @override
  String languagesPickerTitle(int count, int max) {
    return 'Languages ($count/$max)';
  }

  @override
  String get noChatsYet => 'You don’t have any messages yet.';

  @override
  String get chatDeleteTitle => 'Delete chat';

  @override
  String get chatDeleteBody =>
      'Do you want to delete it only for you or for everyone?';

  @override
  String get chatDeleteOnlyMe => 'Only for me';

  @override
  String get chatDeleteForAll => 'For everyone';

  @override
  String get confirmTitle => 'Are you sure?';

  @override
  String get chatDeleteForAllConfirmBody =>
      'This will delete the chat for everyone (permanently).';

  @override
  String get jobMarketplace => 'Job Marketplace';

  @override
  String jobMarketplaceCount(int count) {
    return '$count posts • Job Marketplace';
  }

  @override
  String get jobsFilterAll => 'All';

  @override
  String get jobsFilterHiring => '📢 Hiring';

  @override
  String get jobsFilterJobSeek => '🔍 Job seek';

  @override
  String get jobsCategoryAll => 'All';

  @override
  String get jobCategoryJobs => '💼 Jobs';

  @override
  String get jobCategoryCollaboration => '🤝 Collaboration';

  @override
  String get jobCategoryTasks => '✅ Tasks';

  @override
  String get jobCategoryMiniJobs => '⚡ Mini Jobs';

  @override
  String get jobsEmpty => 'No posts yet.';

  @override
  String get jobDeleteTitle => 'Delete post?';

  @override
  String get jobDeleteBody => 'Are you sure you want to delete it?';

  @override
  String jobsByAuthor(String name) {
    return 'By: $name';
  }

  @override
  String get jobsMineBadge => 'Yours';

  @override
  String get selectCountryOptional => 'Select country (optional)';

  @override
  String get workCityAreaOptional => 'Work city/area (optional)';

  @override
  String get notifyJobPosts => 'Job notifications';

  @override
  String get howItWorksBtn => 'How it works';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get completeProfileTitle => 'Complete your profile';

  @override
  String get completeProfileSubtitle =>
      'Fill in the required fields to appear in the community.';

  @override
  String get other => 'Other…';

  @override
  String get searchCountry => 'Search country…';

  @override
  String get pickCountry => 'Pick a country';

  @override
  String get searchJob => 'Search job…';

  @override
  String get pickJob => 'Pick a job';

  @override
  String get job => 'Job';

  @override
  String get loginTitle => 'Sign In';

  @override
  String get password => 'Password';

  @override
  String get loginButton => 'Sign In';

  @override
  String get googleSignIn => 'Continue with Google';

  @override
  String get captchaWrong => 'Wrong answer';

  @override
  String get captchaRefresh => 'New question';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get registerBtn => 'Register';

  @override
  String get registerTitle => 'Create account';

  @override
  String get infoDemo => 'Info / Demo';

  @override
  String get welcomeTitle => 'Welcome!';

  @override
  String get demoChatTitle => 'Demo chat example';

  @override
  String get continueBtn => 'Continue';

  @override
  String get closeBtn => 'Close';

  @override
  String get jobsBannerTitle => 'Looking for a job?';

  @override
  String get jobsBannerSubtitle => 'Check the listings now →';

  @override
  String get jobsBannerButton => 'Job posts';

  @override
  String get lastSeenOffline => 'offline';

  @override
  String get lastSeenJustNow => 'last seen: just now';

  @override
  String lastSeenMinutes(int minutes) => 'last seen: $minutes min ago';

  @override
  String lastSeenHours(int hours) => 'last seen: $hours hours ago';

  @override
  String lastSeenDays(int days) => 'last seen: $days days ago';

  @override
  String get chatTyping => 'typing…';

  @override
  String get chatToday => 'Today';

  @override
  String get chatYesterday => 'Yesterday';
  @override
  String get filterResidence => 'Country of Residence';

  @override
  String get workModeLabel => 'Work Mode';

  @override
  String get workModeRemote => 'Remote';

  @override
  String get workModeHybrid => 'Hybrid';

  @override
  String get workModeOnsite => 'On-site';

  @override
  String get jobTimerRefresh => 'Renews in';

  @override
  String get jobTimerTitle => 'Job Ad Timer';

  @override
  String get jobTimerDisabled => 'Timer disabled';


  @override
  String get msgActionsTitle => 'Message';

  @override
  String get msgActionsSubtitle => 'What do you want to do?';

  @override
  String get msgDeleteForMe => 'Delete for me';

  @override
  String get msgDeleteForAll => 'Delete for everyone';

  @override
  String get msgDeleteForAllTitle => 'Delete for everyone?';

  @override
  String get msgDeleteForAllBody => 'This will permanently delete the message for everyone.';

  @override
  String get msgReportMessage => 'Report message';

  @override
  String get reportUserAction => 'Report user';

  @override
  String get reportTitle => 'Report';

  @override
  String get reportReasonLabel => 'Reason';

  @override
  String get reportDetailsLabel => 'Details (optional)';

  @override
  String get reportSend => 'Send';

  @override
  String get reportSent => 'Report sent.';

  @override
  String get errAlreadyReported => 'You have already submitted a report.';

  @override
  String get errReportLimit => 'You have reached the report limit for today (3).';

  @override
  String get errPermissionDenied => 'This action is not allowed.';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

  @override
  String get chatMessageHint => 'Type message...';

  @override
  String get reportReasonSpam => 'Spam/Scam';

  @override
  String get reportReasonHarassment => 'Harassment';

  @override
  String get reportReasonHate => 'Hate speech/Racism';

  @override
  String get reportReasonSexual => 'Sexual content';

  @override
  String get reportReasonThreat => 'Threats/Violence';

  @override
  String get reportReasonFake => 'Fake profile';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get memberSince => 'Member since';

  @override
  String get fullName => 'Username';

  @override
  String get businessOwnerBannerTitle => '👑 Business Owner';

  @override
  String get businessOwnerBannerSubtitle => 'Your profile is marked as a business owner.';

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
  String errFieldRequired(String label) => 'Fill in: $label';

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