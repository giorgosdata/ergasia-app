// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Syrian Arabic (`sy`).
class AppLocalizationsSy extends AppLocalizations {
  AppLocalizationsSy([String locale = 'sy']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'الرئيسية';

  @override
  String get jobs => 'الشغل';

  @override
  String get chat => 'المحادثة';

  @override
  String get profile => 'البروفايل';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get dash => '—';

  @override
  String get open => 'مفتوح';

  @override
  String get newJobs => 'شغل جديد';

  @override
  String get seeAll => 'شوف الكل';

  @override
  String get newGeneric => 'جديد';

  @override
  String newJobSnack(String title) => 'شغل جديد: $title';

  @override
  String jobsNoAccess(String error) => 'ما في وصول للشغل (القواعد): $error';

  @override
  String get noTitle => '(بلا عنوان)';

  @override
  String get filterCountry => 'بلد الأصل';

  @override
  String get filterJob => 'الشغل';

  @override
  String get allFem => 'الكل';

  @override
  String get allNeut => 'الكل';

  @override
  String get clearFilters => 'مسح';

  @override
  String usersCount(int count) => '$count مستخدم';

  @override
  String get noUsersFoundWithFilters => 'ما في مستخدمين بهاي الفلاتر.';

  @override
  String get userGeneric => 'مستخدم';

  @override
  String get jobTypeHiring => '📢 توظيف';

  @override
  String get jobTypeJobSeeking => '🔍 عم يدور شغل';

  @override
  String get statusPrivate => '🔒 خاص';

  @override
  String get statusHiring => '📢 توظيف';

  @override
  String get statusOpenToWork => '🔍 متاح للشغل';

  @override
  String get statusOpenToOpportunities => '🚀 متاح لفرص جديدة';

  @override
  String get statusNewInMarket => '🧭 جديد بسوق الشغل';

  @override
  String get ctaSendMessage => 'ابعت رسالة';

  @override
  String get ctaHiring => 'توظيف';

  @override
  String get ctaLookingForJob => 'عم دور على شغل';

  @override
  String get ctaNewInMarket => 'جديد بالسوق';

  @override
  String get ctaOpenToOpportunities => 'متاح لفرص جديدة';

  @override
  String get timeJustNow => 'هلق';

  @override
  String timeMinutesAgo(int minutes) => 'من $minutes دقيقة';

  @override
  String timeHoursAgo(int hours) => 'من $hours ساعة';

  @override
  String timeDaysAgo(int days) => 'من $days يوم';

  @override
  String timeWeeksAgo(int weeks) => 'من $weeks أسبوع';

  @override
  String get notLoggedIn => 'ما دخلت';

  @override
  String profileCompletion(int percent) => '$percent% مكتمل';

  @override
  String get email => 'الإيميل';

  @override
  String get nickname => 'اسم المستخدم';

  @override
  String get age => 'العمر';

  @override
  String get country => 'بلد الأصل';

  @override
  String get work => 'الشغل';

  @override
  String get changeAvatar => 'غير الصورة';

  @override
  String get editProfile => 'عدل البروفايل';

  @override
  String get logout => 'اخرج';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get helpSupport => 'المساعدة / الدعم';

  @override
  String get deleteAccount => 'احذف الحساب';

  @override
  String get deleteAccountSubtitle => 'هاد الإجراء دائم.';

  @override
  String get deleteAccountConfirm =>
      'متأكد إنك بدك تحذف حسابك؟ ما رح تقدر ترجع.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'احذف';

  @override
  String get accountDeleted => 'انحذف الحساب.';

  @override
  String get deleteNeedsRecentLogin =>
      'لأسباب أمنية، ادخل مرة تانية وجرب مجددًا.';

  @override
  String get error => 'خطأ';

  @override
  String get supportTitle => 'الدعم';

  @override
  String get supportBody =>
      'إذا محتاج مساعدة، تواصل معنا أو اقرأ الإرشادات هون.';

  @override
  String get supportDeleteHintTitle => 'عندك مشكلة بحذف الحساب؟';

  @override
  String get supportDeleteHintBody =>
      'إذا شفت رسالة عن دخول حديث، اخرج وارجع ادخل، بعدين جرب تحذف الحساب.';

  @override
  String get supportPrivacyTitle => 'الخصوصية والبيانات';

  @override
  String get supportPrivacyBody =>
      'بياناتك محفوظة بأمان. تقدر تحذف حسابك من الإعدادات.';

  @override
  String get tapToCopy => 'اضغط للنسخ';

  @override
  String get copiedToClipboard => 'انتسخ للحافظة';

  @override
  String get mapTitle => 'الخريطة';

  @override
  String get refresh => 'جدد';

  @override
  String get distance => 'المسافة';

  @override
  String get me => 'أنت';

  @override
  String mapHeaderSubtitle(int count, String km) =>
      '$count مستخدم قريب • لحد $km كم';

  @override
  String mapRadiusHint(int km, int maxKm) =>
      'بيعرض مستخدمين لحد $km كم (أقصى $maxKm كم)';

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
      'اضغط للبروفايل • الدبوس فيه خصوصية ✅';

  @override
  String languageLabel(String lang) => 'اللغة: $lang';

  @override
  String get saveUpper => 'احفظ';

  @override
  String get save => 'احفظ';

  @override
  String get ok => 'تمام';

  @override
  String get edit => 'عدل';

  @override
  String get maxShort => 'الحد الأقصى';

  @override
  String get enterNickname => 'ادخل اسم المستخدم';

  @override
  String get nicknameTooShort => 'حرفين على الأقل';

  @override
  String get enterAge => 'ادخل العمر';

  @override
  String get ageMustBeNumber => 'العمر لازم يكون رقم';

  @override
  String get ageMustBe18 => 'لازم يكون عمرك 18 أو أكثر';

  @override
  String get ageInvalid => 'ادخل عمر صح';

  @override
  String get errNicknameRequired => 'ادخل اسم المستخدم';

  @override
  String get errNicknameMin2 => 'حرفين على الأقل';

  @override
  String get errAgeRequired => 'ادخل العمر';

  @override
  String get errAgeMustBeNumber => 'العمر لازم يكون رقم';

  @override
  String get errAge18plus => 'لازم يكون عمرك 18 أو أكثر';

  @override
  String get errAgeInvalid => 'ادخل عمر صح';

  @override
  String get selectJob => 'اختر الشغل';

  @override
  String get selectCountry => 'اختر الدولة';

  @override
  String get selectGender => 'اختر الجنس';

  @override
  String get selectLanguages => 'اختر اللغات';

  @override
  String get errPickJob => 'اختر الشغل';

  @override
  String get errPickCountry => 'اختر الدولة';

  @override
  String get errPickResidence => 'اختر دولة الإقامة';

  @override
  String get errPickGender => 'اختر الجنس';

  @override
  String get errPickLanguages => 'اختر لغة واحدة على الأقل';

  @override
  String get errPickWorkCountry => 'اختر دولة الشغل';

  @override
  String get errWorkCityRequired => 'ادخل مدينة الشغل';

  @override
  String get errCompanyRequired => 'ادخل اسم الشركة';

  @override
  String get editProfileTitle => 'عدل البروفايل';

  @override
  String get otherDots => 'غيرها…';

  @override
  String get customJob => 'إذا ما لقيت شغلتك، اكتبها';

  @override
  String get customJobHint => 'اكتب شغلتك';

  @override
  String get customJobRequired => 'اكتب شغلتك';

  @override
  String get customCountry => 'دولة مخصصة';

  @override
  String get customCountryHint => 'اكتب دولتك';

  @override
  String get customCountryRequired => 'اكتب دولتك';

  @override
  String get statusPickOne => 'الحالة (اختر 1)';

  @override
  String get statusNone => '— ولا شي';

  @override
  String get statusPrivateSubtitle => 'حالتك مخفية عن الناس';

  @override
  String get searchNicknameOrEmail => 'دور على اسم مستخدم أو إيميل…';

  @override
  String get gender => 'الجنس';

  @override
  String get genderMale => 'ذكر';

  @override
  String get genderFemale => 'أنثى';

  @override
  String get genderOther => 'غيره';

  @override
  String get languages => 'اللغات';

  @override
  String get spokenLanguages => 'اللغات المنحكية';

  @override
  String get workSection => 'الشغل';

  @override
  String get worksNow => 'عم يشتغل هلق';

  @override
  String get companyHint => 'متل: Google، IKEA…';

  @override
  String get workCountryOptional => 'دولة الشغل';

  @override
  String get selectWorkCountry => 'اختر دولة الشغل';

  @override
  String get workCityOptional => 'مدينة الشغل / المنطقة';

  @override
  String get pastJobsTitle => 'الشغلات السابقة (أكثر شي 3)';

  @override
  String get pastJobsEmpty => 'ما في شغلات سابقة لهلق.';

  @override
  String pastJobsAddCount(int count) => 'زود ($count/3)';

  @override
  String get pastJobAddTitle => 'زود شغلة سابقة';

  @override
  String get pastJobEditTitle => 'عدل شغلة سابقة';

  @override
  String get pastJobFieldTitle => 'المسمى الوظيفي';

  @override
  String get pastJobHintTitle => 'متل: باريستا';

  @override
  String get pastJobFieldSector => 'القطاع';

  @override
  String get pastJobHintSector => 'متل: الضيافة';

  @override
  String get pastJobFieldCountry => 'الدولة';

  @override
  String get pastJobFieldCity => 'المدينة';

  @override
  String get pastJobHintCity => 'متل: دمشق';

  @override
  String get company => 'الشركة';

  @override
  String languagesPickerTitle(int count, int max) => 'اللغات ($count/$max)';

  @override
  String get noChatsYet => 'ما عندك رسايل لهلق.';

  @override
  String get chatDeleteTitle => 'احذف المحادثة';

  @override
  String get chatDeleteBody => 'بدك تحذفها إلك بس أو للكل؟';

  @override
  String get chatDeleteOnlyMe => 'إلي بس';

  @override
  String get chatDeleteForAll => 'للكل';

  @override
  String get confirmTitle => 'متأكد؟';

  @override
  String get chatDeleteForAllConfirmBody =>
      'هاد رح يحذف المحادثة للكل (نهائي).';

  @override
  String get jobMarketplace => 'سوق الشغل';

  @override
  String jobMarketplaceCount(int count) => '$count منشور • سوق الشغل';

  @override
  String get jobsFilterAll => 'الكل';

  @override
  String get jobsFilterHiring => '📢 توظيف';

  @override
  String get jobsFilterJobSeek => '🔍 عم يدور شغل';

  @override
  String get jobsCategoryAll => 'الكل';

  @override
  String get jobCategoryJobs => '💼 شغلات';

  @override
  String get jobCategoryCollaboration => '🤝 تعاون';

  @override
  String get jobCategoryTasks => '✅ مهام';

  @override
  String get jobCategoryMiniJobs => '⚡ شغلات صغيرة';

  @override
  String get jobsEmpty => 'ما في منشورات لهلق.';

  @override
  String get jobDeleteTitle => 'احذف المنشور؟';

  @override
  String get jobDeleteBody => 'متأكد إنك بدك تحذفه؟';

  @override
  String jobsByAuthor(String name) => 'من: $name';

  @override
  String get jobsMineBadge => 'منشورك';

  @override
  String get selectCountryOptional => 'اختر الدولة (اختياري)';

  @override
  String get workCityAreaOptional => 'مدينة/منطقة الشغل (اختياري)';

  @override
  String get notifyJobPosts => 'إشعارات الشغل';

  @override
  String get howItWorksBtn => 'كيف يشتغل';

  @override
  String get termsOfService => 'شروط الخدمة';

  @override
  String get completeProfileTitle => 'كمّل بروفايلك';

  @override
  String get completeProfileSubtitle =>
      'كمّل الحقول المطلوبة لتظهر بالمجتمع.';

  @override
  String get other => 'غيرها…';

  @override
  String get searchCountry => 'دور على دولة…';

  @override
  String get pickCountry => 'اختر دولة';

  @override
  String get searchJob => 'دور على شغلة…';

  @override
  String get pickJob => 'اختر شغلة';

  @override
  String get job => 'شغلة';

  @override
  String get loginTitle => 'ادخل';

  @override
  String get password => 'كلمة السر';

  @override
  String get loginButton => 'ادخل';

  @override
  String get googleSignIn => 'كمّل مع Google';

  @override
  String get captchaWrong => 'جواب غلط';

  @override
  String get captchaRefresh => 'سؤال جديد';

  @override
  String get noAccount => 'ما عندك حساب؟';

  @override
  String get registerBtn => 'سجّل';

  @override
  String get registerTitle => 'افتح حساب';

  @override
  String get infoDemo => 'معلومات / عرض';

  @override
  String get welcomeTitle => 'أهلاً وسهلاً!';

  @override
  String get demoChatTitle => 'مثال محادثة';

  @override
  String get continueBtn => 'كمّل';

  @override
  String get closeBtn => 'سكّر';

  @override
  String get jobsBannerTitle => 'عم تدور على شغل؟';

  @override
  String get jobsBannerSubtitle => 'شوف الإعلانات هلق ←';

  @override
  String get jobsBannerButton => 'إعلانات الشغل';

  @override
  String get lastSeenOffline => 'أوفلاين';

  @override
  String get lastSeenJustNow => 'آخر ظهور: هلق';

  @override
  String lastSeenMinutes(int minutes) => 'آخر ظهور: من $minutes دقيقة';

  @override
  String lastSeenHours(int hours) => 'آخر ظهور: من $hours ساعة';

  @override
  String lastSeenDays(int days) => 'آخر ظهور: من $days يوم';

  @override
  String get chatTyping => 'عم يكتب…';

  @override
  String get chatToday => 'اليوم';

  @override
  String get chatYesterday => 'امبارح';

  @override
  String get filterResidence => 'بلد الإقامة';

  @override
  String get workModeLabel => 'نمط الشغل';

  @override
  String get workModeRemote => 'عن بُعد';

  @override
  String get workModeHybrid => 'هجين';

  @override
  String get workModeOnsite => 'بالموقع';

  @override
  String get jobTimerTitle => 'تايمر إعلان الشغل';

  @override
  String get jobTimerDisabled => 'التايمر معطل';

  @override
  String get jobTimerRefresh => 'يتجدد بـ';

  @override
  String get msgActionsTitle => 'رسالة';

  @override
  String get msgActionsSubtitle => 'شو بدك تعمل؟';

  @override
  String get msgDeleteForMe => 'احذف إلي بس';

  @override
  String get msgDeleteForAll => 'احذف للكل';

  @override
  String get msgDeleteForAllTitle => 'احذف للكل؟';

  @override
  String get msgDeleteForAllBody =>
      'هاد رح يحذف الرسالة للكل بشكل نهائي.';

  @override
  String get msgReportMessage => 'بلّغ عن رسالة';

  @override
  String get reportUserAction => 'بلّغ عن مستخدم';

  @override
  String get reportTitle => 'بلاغ';

  @override
  String get reportReasonLabel => 'السبب';

  @override
  String get reportDetailsLabel => 'التفاصيل (اختياري)';

  @override
  String get reportSend => 'ابعت';

  @override
  String get reportSent => 'انبعت البلاغ.';

  @override
  String get errAlreadyReported => 'بعثت بلاغ قبل.';

  @override
  String get errReportLimit => 'وصلت لحد البلاغات اليوم (3).';

  @override
  String get errPermissionDenied => 'هاد الإجراء مو مسموح.';

  @override
  String get errGeneric => 'صار في مشكلة. جرب مرة تانية.';

  @override
  String get chatMessageHint => 'اكتب رسالة...';

  @override
  String get reportReasonSpam => 'سبام/احتيال';

  @override
  String get reportReasonHarassment => 'مضايقة';

  @override
  String get reportReasonHate => 'كلام كراهية/عنصرية';

  @override
  String get reportReasonSexual => 'محتوى جنسي';

  @override
  String get reportReasonThreat => 'تهديد/عنف';

  @override
  String get reportReasonFake => 'بروفايل مزيف';

  @override
  String get reportReasonOther => 'غيره';

  @override
  String get memberSince => 'عضو من';

  @override
  String get fullName => 'اسم المستخدم';

  @override
  String get businessOwnerBannerTitle => '👑 صاحب شغل';

  @override
  String get businessOwnerBannerSubtitle =>
      'بروفايلك مصنف كصاحب شغل بالمجتمع.';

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
