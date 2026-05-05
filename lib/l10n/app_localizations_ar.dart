// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'الرئيسية';

  @override
  String get jobs => 'الوظائف';

  @override
  String get chat => 'المحادثة';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get dash => '—';

  @override
  String get open => 'مفتوح';

  @override
  String get newJobs => 'وظائف جديدة';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get newGeneric => 'جديد';

  @override
  String newJobSnack(String title) {
    return 'وظيفة جديدة: $title';
  }

  @override
  String jobsNoAccess(String error) {
    return 'لا يمكنني الوصول إلى الوظائف (القواعد): $error';
  }

  @override
  String get noTitle => '(بلا عنوان)';

  @override
  String get filterCountry => 'بلد الأصل';

  @override
  String get filterJob => 'الوظيفة';

  @override
  String get allFem => 'الكل';

  @override
  String get allNeut => 'الكل';

  @override
  String get clearFilters => 'مسح';

  @override
  String usersCount(int count) {
    return '$count مستخدم';
  }

  @override
  String get noUsersFoundWithFilters =>
      'لم يتم العثور على مستخدمين بهذه الفلاتر.';

  @override
  String get userGeneric => 'مستخدم';

  @override
  String get jobTypeHiring => '📢 توظيف';

  @override
  String get jobTypeJobSeeking => '🔍 باحث عن عمل';

  @override
  String get statusPrivate => '🔒 خاص';

  @override
  String get statusHiring => '📢 توظيف';

  @override
  String get statusOpenToWork => '🔍 متاح للعمل';

  @override
  String get statusOpenToOpportunities => '🚀 متاح لفرص جديدة';

  @override
  String get statusNewInMarket => '🧭 جديد في سوق العمل';

  @override
  String get ctaSendMessage => 'إرسال رسالة';

  @override
  String get ctaHiring => 'توظيف';

  @override
  String get ctaLookingForJob => 'أبحث عن عمل';

  @override
  String get ctaNewInMarket => 'جديد في السوق';

  @override
  String get ctaOpenToOpportunities => 'متاح لفرص جديدة';

  @override
  String get timeJustNow => 'الآن';

  @override
  String timeMinutesAgo(int minutes) {
    return 'منذ $minutes دقيقة';
  }

  @override
  String timeHoursAgo(int hours) {
    return 'منذ $hours ساعة';
  }

  @override
  String timeDaysAgo(int days) {
    return 'منذ $days يوم';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return 'منذ $weeks أسبوع';
  }

  @override
  String get notLoggedIn => 'غير مسجل الدخول';

  @override
  String profileCompletion(int percent) {
    return '$percent% مكتمل';
  }

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get nickname => 'الاسم المستعار';

  @override
  String get age => 'العمر';

  @override
  String get country => 'بلد الأصل';

  @override
  String get work => 'العمل';

  @override
  String get changeAvatar => 'تغيير الصورة';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get helpSupport => 'المساعدة / الدعم';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountSubtitle => 'هذا الإجراء دائم.';

  @override
  String get deleteAccountConfirm =>
      'هل أنت متأكد أنك تريد حذف حسابك؟ لا يمكن التراجع عن ذلك.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get accountDeleted => 'تم حذف الحساب.';

  @override
  String get deleteNeedsRecentLogin =>
      'لأسباب أمنية، يرجى تسجيل الدخول مرة أخرى والمحاولة مجدداً.';

  @override
  String get error => 'خطأ';

  @override
  String get supportTitle => 'الدعم';

  @override
  String get supportBody =>
      'إذا كنت بحاجة إلى مساعدة، يمكنك التواصل معنا أو قراءة الإرشادات هنا.';

  @override
  String get supportDeleteHintTitle => 'هل تواجه مشكلة في حذف حسابك؟';

  @override
  String get supportDeleteHintBody =>
      'إذا رأيت رسالة تطلب تسجيل دخول حديث، قم بتسجيل الخروج ثم الدخول مرة أخرى، ثم حاول حذف الحساب.';

  @override
  String get supportPrivacyTitle => 'الخصوصية والبيانات';

  @override
  String get supportPrivacyBody =>
      'بياناتك مخزنة بشكل آمن. يمكنك حذف حسابك من الإعدادات.';

  @override
  String get tapToCopy => 'انقر للنسخ';

  @override
  String get copiedToClipboard => 'تم النسخ إلى الحافظة';

  @override
  String get mapTitle => 'الخريطة';

  @override
  String get refresh => 'تحديث';

  @override
  String get distance => 'المسافة';

  @override
  String get me => 'أنت';

  @override
  String mapHeaderSubtitle(int count, String km) {
    return '$count مستخدم قريب • حتى $km كم';
  }

  @override
  String mapRadiusHint(int km, int maxKm) {
    return 'يعرض المستخدمين حتى $km كم (الحد الأقصى $maxKm كم)';
  }

  @override
  String get statusPrivateShort => '🔒 خاص';

  @override
  String get statusOpenShort => '🌍 مفتوح';

  @override
  String get statusAvailableShort => '🔍 متاح';

  @override
  String get statusNewShort => '🧭 جديد';

  @override
  String get statusHiringShort => '📢 توظيف';

  @override
  String get tapForProfileHint =>
      'انقر للملف الشخصي • الدبوس يحتوي على تشويش للخصوصية ✅';

  @override
  String languageLabel(String lang) {
    return 'اللغة: $lang';
  }

  @override
  String get saveUpper => 'حفظ';

  @override
  String get save => 'حفظ';

  @override
  String get ok => 'موافق';

  @override
  String get edit => 'تعديل';

  @override
  String get maxShort => 'الحد الأقصى';

  @override
  String get enterNickname => 'أدخل الاسم المستعار';

  @override
  String get nicknameTooShort => 'حرفان على الأقل';

  @override
  String get enterAge => 'أدخل العمر';

  @override
  String get ageMustBeNumber => 'يجب أن يكون العمر رقماً';

  @override
  String get ageMustBe18 => 'يجب أن تكون 18 عاماً أو أكثر';

  @override
  String get ageInvalid => 'أدخل عمراً صحيحاً';

  @override
  String get errNicknameRequired => 'أدخل الاسم المستعار';

  @override
  String get errNicknameMin2 => 'حرفان على الأقل';

  @override
  String get errAgeRequired => 'أدخل العمر';

  @override
  String get errAgeMustBeNumber => 'يجب أن يكون العمر رقماً';

  @override
  String get errAge18plus => 'يجب أن تكون 18 عاماً أو أكثر';

  @override
  String get errAgeInvalid => 'أدخل عمراً صحيحاً';

  @override
  String get selectJob => 'اختر الوظيفة';

  @override
  String get selectCountry => 'اختر الدولة';

  @override
  String get selectGender => 'اختر الجنس';

  @override
  String get selectLanguages => 'اختر اللغات';

  @override
  String get errPickJob => 'اختر الوظيفة';

  @override
  String get errPickCountry => 'اختر الدولة';

  @override
  String get errPickResidence => 'اختر دولة الإقامة';

  @override
  String get errPickGender => 'اختر الجنس';

  @override
  String get errPickLanguages => 'اختر لغة واحدة على الأقل';

  @override
  String get errPickWorkCountry => 'اختر دولة العمل';

  @override
  String get errWorkCityRequired => 'أدخل مدينة العمل';

  @override
  String get errCompanyRequired => 'أدخل اسم الشركة';

  @override
  String get editProfileTitle => 'تعديل الملف الشخصي';

  @override
  String get otherDots => 'أخرى…';

  @override
  String get customJob => 'وظيفة مخصصة';

  @override
  String get customJobHint => 'اكتب وظيفتك';

  @override
  String get customJobRequired => 'اكتب وظيفتك';

  @override
  String get customCountry => 'دولة مخصصة';

  @override
  String get customCountryHint => 'اكتب دولتك';

  @override
  String get customCountryRequired => 'اكتب دولتك';

  @override
  String get statusPickOne => 'الحالة (اختر 1)';

  @override
  String get statusNone => '— لا شيء';

  @override
  String get statusPrivateSubtitle => 'حالتك مخفية عن الآخرين';

  @override
  String get searchNicknameOrEmail => 'ابحث عن اسم مستعار أو بريد إلكتروني…';

  @override
  String get gender => 'الجنس';

  @override
  String get genderMale => 'ذكر';

  @override
  String get genderFemale => 'أنثى';

  @override
  String get genderOther => 'آخر';

  @override
  String get languages => 'اللغات';

  @override
  String get spokenLanguages => 'اللغات المتحدثة';

  @override
  String get workSection => 'العمل';

  @override
  String get worksNow => 'يعمل حالياً';

  @override
  String get companyHint => 'مثل: Google، IKEA…';

  @override
  String get workCountryOptional => 'دولة العمل';

  @override
  String get selectWorkCountry => 'اختر دولة العمل';

  @override
  String get workCityOptional => 'مدينة العمل / المنطقة';

  @override
  String get pastJobsTitle => 'الوظائف السابقة (الحد الأقصى 3)';

  @override
  String get pastJobsEmpty => 'لا توجد وظائف سابقة بعد.';

  @override
  String pastJobsAddCount(int count) {
    return 'إضافة ($count/3)';
  }

  @override
  String get pastJobAddTitle => 'إضافة وظيفة سابقة';

  @override
  String get pastJobEditTitle => 'تعديل وظيفة سابقة';

  @override
  String get pastJobFieldTitle => 'المسمى الوظيفي';

  @override
  String get pastJobHintTitle => 'مثل: باريستا';

  @override
  String get pastJobFieldSector => 'القطاع';

  @override
  String get pastJobHintSector => 'مثل: الضيافة';

  @override
  String get pastJobFieldCountry => 'الدولة';

  @override
  String get pastJobFieldCity => 'المدينة';

  @override
  String get pastJobHintCity => 'مثل: أثينا';

  @override
  String get company => 'الشركة';

  @override
  String languagesPickerTitle(int count, int max) {
    return 'اللغات ($count/$max)';
  }

  @override
  String get noChatsYet => 'ليس لديك أي رسائل بعد.';

  @override
  String get chatDeleteTitle => 'حذف المحادثة';

  @override
  String get chatDeleteBody => 'هل تريد حذفها لك فقط أم للجميع؟';

  @override
  String get chatDeleteOnlyMe => 'لي فقط';

  @override
  String get chatDeleteForAll => 'للجميع';

  @override
  String get confirmTitle => 'هل أنت متأكد؟';

  @override
  String get chatDeleteForAllConfirmBody =>
      'سيؤدي هذا إلى حذف المحادثة للجميع (بشكل دائم).';

  @override
  String get jobMarketplace => 'سوق العمل';

  @override
  String jobMarketplaceCount(int count) {
    return '$count منشور • سوق العمل';
  }

  @override
  String get jobsFilterAll => 'الكل';

  @override
  String get jobsFilterHiring => '📢 توظيف';

  @override
  String get jobsFilterJobSeek => '🔍 بحث عن عمل';

  @override
  String get jobsCategoryAll => 'الكل';

  @override
  String get jobCategoryJobs => '💼 وظائف';

  @override
  String get jobCategoryCollaboration => '🤝 تعاون';

  @override
  String get jobCategoryTasks => '✅ مهام';

  @override
  String get jobCategoryMiniJobs => '⚡ وظائف صغيرة';

  @override
  String get jobsEmpty => 'لا توجد منشورات بعد.';

  @override
  String get jobDeleteTitle => 'حذف المنشور؟';

  @override
  String get jobDeleteBody => 'هل أنت متأكد أنك تريد حذفه؟';

  @override
  String jobsByAuthor(String name) {
    return 'بقلم: $name';
  }

  @override
  String get jobsMineBadge => 'منشوركَ';

  @override
  String get selectCountryOptional => 'اختر الدولة (اختياري)';

  @override
  String get workCityAreaOptional => 'مدينة/منطقة العمل (اختياري)';

  @override
  String get notifyJobPosts => 'إشعارات الوظائف';

  @override
  String get howItWorksBtn => 'كيف يعمل';

  @override
  String get termsOfService => 'شروط الخدمة';

  @override
  String get completeProfileTitle => 'أكمل ملفك الشخصي';

  @override
  String get completeProfileSubtitle =>
      'أكمل الحقول المطلوبة لتظهر في المجتمع.';

  @override
  String get other => 'أخرى…';

  @override
  String get searchCountry => 'ابحث عن دولة…';

  @override
  String get pickCountry => 'اختر دولة';

  @override
  String get searchJob => 'ابحث عن وظيفة…';

  @override
  String get pickJob => 'اختر وظيفة';

  @override
  String get job => 'وظيفة';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get password => 'كلمة المرور';

  @override
  String get loginButton => 'دخول';

  @override
  String get googleSignIn => 'متابعة مع Google';

  @override
  String get captchaWrong => 'إجابة خاطئة';

  @override
  String get captchaRefresh => 'سؤال جديد';

  @override
  String get noAccount => 'ليس لديك حساب؟';

  @override
  String get registerBtn => 'تسجيل';

  @override
  String get registerTitle => 'إنشاء حساب';

  @override
  String get infoDemo => 'معلومات / عرض';

  @override
  String get welcomeTitle => 'مرحباً!';

  @override
  String get demoChatTitle => 'مثال على المحادثة';

  @override
  String get continueBtn => 'متابعة';

  @override
  String get closeBtn => 'إغلاق';

  @override
  String get jobsBannerTitle => 'تبحث عن عمل؟';

  @override
  String get jobsBannerSubtitle => 'تحقق من الإعلانات الآن →';

  @override
  String get jobsBannerButton => 'الوظائف';

  @override
  String get lastSeenOffline => 'غير متصل';

  @override
  String get lastSeenJustNow => 'آخر ظهور: منذ لحظة';

  @override
  String lastSeenMinutes(int minutes) => 'آخر ظهور: منذ $minutes دقيقة';

  @override
  String lastSeenHours(int hours) => 'آخر ظهور: منذ $hours ساعة';

  @override
  String lastSeenDays(int days) => 'آخر ظهور: منذ $days يوم';

  @override
  String get chatTyping => 'يكتب…';

  @override
  String get chatToday => 'اليوم';

  @override
  String get chatYesterday => 'أمس';
  @override
  String get filterResidence => 'بلد الإقامة';

  @override
  String get workModeLabel => 'نمط العمل';

  @override
  String get workModeRemote => 'عن بُعد';

  @override
  String get workModeHybrid => 'هجين';

  @override
  String get workModeOnsite => 'في الموقع';

  @override
  String get jobTimerTitle => 'Job Ad Timer';

  @override
  String get jobTimerDisabled => 'Timer disabled';

  @override
  String get jobTimerRefresh => 'يتجدد في';


  @override
  String get msgActionsTitle => 'رسالة';

  @override
  String get msgActionsSubtitle => 'ماذا تريد أن تفعل؟';

  @override
  String get msgDeleteForMe => 'حذف لي فقط';

  @override
  String get msgDeleteForAll => 'حذف للجميع';

  @override
  String get msgDeleteForAllTitle => 'حذف للجميع؟';

  @override
  String get msgDeleteForAllBody => 'سيؤدي هذا إلى حذف الرسالة للجميع بشكل دائم.';

  @override
  String get msgReportMessage => 'الإبلاغ عن رسالة';

  @override
  String get reportUserAction => 'الإبلاغ عن مستخدم';

  @override
  String get reportTitle => 'إبلاغ';

  @override
  String get reportReasonLabel => 'السبب';

  @override
  String get reportDetailsLabel => 'التفاصيل (اختياري)';

  @override
  String get reportSend => 'إرسال';

  @override
  String get reportSent => 'تم إرسال البلاغ.';

  @override
  String get errAlreadyReported => 'لقد أرسلت بلاغاً بالفعل.';

  @override
  String get errReportLimit => 'لقد وصلت إلى حد البلاغات لهذا اليوم (3).';

  @override
  String get errPermissionDenied => 'هذا الإجراء غير مسموح به.';

  @override
  String get errGeneric => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get chatMessageHint => 'اكتب رسالة...';

  @override
  String get reportReasonSpam => 'سبام/احتيال';

  @override
  String get reportReasonHarassment => 'مضايقة';

  @override
  String get reportReasonHate => 'خطاب كراهية/عنصرية';

  @override
  String get reportReasonSexual => 'محتوى جنسي';

  @override
  String get reportReasonThreat => 'تهديدات/عنف';

  @override
  String get reportReasonFake => 'ملف شخصي مزيف';

  @override
  String get reportReasonOther => 'أخرى';


  @override
  String get memberSince => 'عضو منذ';

  @override
  String get fullName => 'اسم المستخدم';

  @override
  String get businessOwnerBannerTitle => '👑 صاحب عمل';

  @override
  String get businessOwnerBannerSubtitle => 'ملفك الشخصي مُصنَّف كصاحب عمل في المجتمع.';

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
