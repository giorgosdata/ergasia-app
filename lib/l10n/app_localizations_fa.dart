// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'خانه';

  @override
  String get jobs => 'شغل‌ها';

  @override
  String get chat => 'گفتگو';

  @override
  String get profile => 'پروفایل';

  @override
  String get settings => 'تنظیمات';

  @override
  String get language => 'زبان';

  @override
  String get dash => '—';

  @override
  String get open => 'باز';

  @override
  String get newJobs => 'شغل‌های جدید';

  @override
  String get seeAll => 'مشاهده همه';

  @override
  String get newGeneric => 'جدید';

  @override
  String newJobSnack(String title) => 'شغل جدید: $title';

  @override
  String jobsNoAccess(String error) => 'دسترسی به شغل‌ها ندارم (قوانین): $error';

  @override
  String get noTitle => '(بدون عنوان)';

  @override
  String get filterCountry => 'کشور مبدأ';

  @override
  String get filterJob => 'شغل';

  @override
  String get allFem => 'همه';

  @override
  String get allNeut => 'همه';

  @override
  String get clearFilters => 'پاک کردن';

  @override
  String usersCount(int count) => '$count کاربر';

  @override
  String get noUsersFoundWithFilters => 'کاربری با این فیلترها یافت نشد.';

  @override
  String get userGeneric => 'کاربر';

  @override
  String get jobTypeHiring => '📢 استخدام';

  @override
  String get jobTypeJobSeeking => '🔍 جویای کار';

  @override
  String get statusPrivate => '🔒 خصوصی';

  @override
  String get statusHiring => '📢 استخدام';

  @override
  String get statusOpenToWork => '🔍 آماده به کار';

  @override
  String get statusOpenToOpportunities => '🚀 باز برای فرصت‌ها';

  @override
  String get statusNewInMarket => '🧭 تازه‌وارد بازار کار';

  @override
  String get ctaSendMessage => 'ارسال پیام';

  @override
  String get ctaHiring => 'استخدام';

  @override
  String get ctaLookingForJob => 'دنبال کار می‌گردم';

  @override
  String get ctaNewInMarket => 'تازه‌وارد بازار';

  @override
  String get ctaOpenToOpportunities => 'باز برای فرصت‌ها';

  @override
  String get timeJustNow => 'همین الان';

  @override
  String timeMinutesAgo(int minutes) => '$minutes دقیقه پیش';

  @override
  String timeHoursAgo(int hours) => '$hours ساعت پیش';

  @override
  String timeDaysAgo(int days) => '$days روز پیش';

  @override
  String timeWeeksAgo(int weeks) => '$weeks هفته پیش';

  @override
  String get notLoggedIn => 'وارد نشده‌اید';

  @override
  String profileCompletion(int percent) => '$percent% تکمیل شده';

  @override
  String get email => 'ایمیل';

  @override
  String get nickname => 'نام کاربری';

  @override
  String get age => 'سن';

  @override
  String get country => 'کشور مبدأ';

  @override
  String get work => 'کار';

  @override
  String get changeAvatar => 'تغییر آواتار';

  @override
  String get editProfile => 'ویرایش پروفایل';

  @override
  String get logout => 'خروج';

  @override
  String get privacyPolicy => 'سیاست حریم خصوصی';

  @override
  String get helpSupport => 'راهنمایی / پشتیبانی';

  @override
  String get deleteAccount => 'حذف حساب';

  @override
  String get deleteAccountSubtitle => 'این عملیات دائمی است.';

  @override
  String get deleteAccountConfirm =>
      'آیا مطمئنید که می‌خواهید حساب خود را حذف کنید؟ این کار قابل برگشت نیست.';

  @override
  String get cancel => 'لغو';

  @override
  String get delete => 'حذف';

  @override
  String get accountDeleted => 'حساب حذف شد.';

  @override
  String get deleteNeedsRecentLogin =>
      'به دلایل امنیتی، لطفاً دوباره وارد شوید و دوباره امتحان کنید.';

  @override
  String get error => 'خطا';

  @override
  String get supportTitle => 'پشتیبانی';

  @override
  String get supportBody =>
      'اگر به کمک نیاز دارید، می‌توانید با ما تماس بگیرید یا راهنمایی‌ها را اینجا بخوانید.';

  @override
  String get supportDeleteHintTitle => 'مشکل در حذف حساب؟';

  @override
  String get supportDeleteHintBody =>
      'اگر پیام لاگین اخیر می‌بینید، ابتدا خروج کنید، سپس مجدد وارد شوید.';

  @override
  String get supportPrivacyTitle => 'حریم خصوصی و داده‌ها';

  @override
  String get supportPrivacyBody =>
      'داده‌های شما امن ذخیره شده‌اند. می‌توانید حساب را از تنظیمات حذف کنید.';

  @override
  String get tapToCopy => 'برای کپی لمس کنید';

  @override
  String get copiedToClipboard => 'در حافظه موقت کپی شد';

  @override
  String get mapTitle => 'نقشه';

  @override
  String get refresh => 'بارگذاری مجدد';

  @override
  String get distance => 'فاصله';

  @override
  String get me => 'شما';

  @override
  String mapHeaderSubtitle(int count, String km) =>
      '$count کاربر نزدیک • تا $km کیلومتر';

  @override
  String mapRadiusHint(int km, int maxKm) =>
      'کاربران تا $km کیلومتر نمایش داده می‌شوند (حداکثر $maxKm کیلومتر)';

  @override
  String get statusPrivateShort => '🔒 خصوصی';

  @override
  String get statusOpenShort => '🌍 باز';

  @override
  String get statusAvailableShort => '🔍 موجود';

  @override
  String get statusNewShort => '🧭 جدید';

  @override
  String get statusHiringShort => '📢 استخدام';

  @override
  String get tapForProfileHint =>
      'برای پروفایل لمس کنید • پین دارای اختلال حریم خصوصی است ✅';

  @override
  String languageLabel(String lang) => 'زبان: $lang';

  @override
  String get saveUpper => 'ذخیره';

  @override
  String get save => 'ذخیره';

  @override
  String get ok => 'باشه';

  @override
  String get edit => 'ویرایش';

  @override
  String get maxShort => 'حداکثر';

  @override
  String get enterNickname => 'نام کاربری را وارد کنید';

  @override
  String get nicknameTooShort => 'حداقل ۲ کاراکتر';

  @override
  String get enterAge => 'سن را وارد کنید';

  @override
  String get ageMustBeNumber => 'سن باید عدد باشد';

  @override
  String get ageMustBe18 => 'باید ۱۸ سال یا بیشتر باشید';

  @override
  String get ageInvalid => 'سن معتبر وارد کنید';

  @override
  String get errNicknameRequired => 'نام کاربری الزامی است';

  @override
  String get errNicknameMin2 => 'حداقل ۲ کاراکتر';

  @override
  String get errAgeRequired => 'سن الزامی است';

  @override
  String get errAgeMustBeNumber => 'سن باید عدد باشد';

  @override
  String get errAge18plus => 'باید ۱۸ سال یا بیشتر باشید';

  @override
  String get errAgeInvalid => 'سن معتبر وارد کنید';

  @override
  String get selectJob => 'شغل را انتخاب کنید';

  @override
  String get selectCountry => 'کشور را انتخاب کنید';

  @override
  String get selectGender => 'جنسیت را انتخاب کنید';

  @override
  String get selectLanguages => 'زبان‌ها را انتخاب کنید';

  @override
  String get errPickJob => 'شغل را انتخاب کنید';

  @override
  String get errPickCountry => 'کشور را انتخاب کنید';

  @override
  String get errPickResidence => 'کشور محل سکونت را انتخاب کنید';

  @override
  String get errPickGender => 'جنسیت را انتخاب کنید';

  @override
  String get errPickLanguages => 'حداقل یک زبان انتخاب کنید';

  @override
  String get errPickWorkCountry => 'کشور کار را انتخاب کنید';

  @override
  String get errWorkCityRequired => 'شهر کار را وارد کنید';

  @override
  String get errCompanyRequired => 'نام شرکت را وارد کنید';

  @override
  String get editProfileTitle => 'ویرایش پروفایل';

  @override
  String get otherDots => 'سایر…';

  @override
  String get customJob => 'اگر شغلت را پیدا نکردی، بنویسش';

  @override
  String get customJobHint => 'شغل خود را بنویسید';

  @override
  String get customJobRequired => 'شغل خود را بنویسید';

  @override
  String get customCountry => 'کشور دلخواه';

  @override
  String get customCountryHint => 'کشور خود را بنویسید';

  @override
  String get customCountryRequired => 'کشور خود را بنویسید';

  @override
  String get statusPickOne => 'وضعیت (یکی را انتخاب کنید)';

  @override
  String get statusNone => '— هیچ';

  @override
  String get statusPrivateSubtitle => 'وضعیت شما از دیگران پنهان است';

  @override
  String get searchNicknameOrEmail => 'جستجوی نام کاربری یا ایمیل…';

  @override
  String get gender => 'جنسیت';

  @override
  String get genderMale => 'مرد';

  @override
  String get genderFemale => 'زن';

  @override
  String get genderOther => 'سایر';

  @override
  String get languages => 'زبان‌ها';

  @override
  String get spokenLanguages => 'زبان‌های گفتاری';

  @override
  String get workSection => 'کار';

  @override
  String get worksNow => 'در حال حاضر مشغول به کار';

  @override
  String get companyHint => 'مثلاً Google، IKEA…';

  @override
  String get workCountryOptional => 'کشور کار';

  @override
  String get selectWorkCountry => 'کشور کار را انتخاب کنید';

  @override
  String get workCityOptional => 'شهر/منطقه کار';

  @override
  String get pastJobsTitle => 'مشاغل قبلی (حداکثر ۳)';

  @override
  String get pastJobsEmpty => 'هنوز شغل قبلی وجود ندارد.';

  @override
  String pastJobsAddCount(int count) => 'اضافه کردن ($count/3)';

  @override
  String get pastJobAddTitle => 'اضافه کردن شغل قبلی';

  @override
  String get pastJobEditTitle => 'ویرایش شغل قبلی';

  @override
  String get pastJobFieldTitle => 'عنوان';

  @override
  String get pastJobHintTitle => 'مثلاً باریستا';

  @override
  String get pastJobFieldSector => 'بخش';

  @override
  String get pastJobHintSector => 'مثلاً پذیرایی';

  @override
  String get pastJobFieldCountry => 'کشور';

  @override
  String get pastJobFieldCity => 'شهر';

  @override
  String get pastJobHintCity => 'مثلاً تهران';

  @override
  String get company => 'شرکت';

  @override
  String languagesPickerTitle(int count, int max) => 'زبان‌ها ($count/$max)';

  @override
  String get noChatsYet => 'هنوز پیامی ندارید.';

  @override
  String get chatDeleteTitle => 'حذف مکالمه';

  @override
  String get chatDeleteBody =>
      'آیا می‌خواهید فقط برای خودتان یا برای همه حذف کنید؟';

  @override
  String get chatDeleteOnlyMe => 'فقط برای من';

  @override
  String get chatDeleteForAll => 'برای همه';

  @override
  String get confirmTitle => 'آیا مطمئنید؟';

  @override
  String get chatDeleteForAllConfirmBody =>
      'این کار مکالمه را برای همه (به صورت دائمی) حذف می‌کند.';

  @override
  String get jobMarketplace => 'بازار کار';

  @override
  String jobMarketplaceCount(int count) => '$count پست • بازار کار';

  @override
  String get jobsFilterAll => 'همه';

  @override
  String get jobsFilterHiring => '📢 استخدام';

  @override
  String get jobsFilterJobSeek => '🔍 جستجوی کار';

  @override
  String get jobsCategoryAll => 'همه';

  @override
  String get jobCategoryJobs => '💼 شغل‌ها';

  @override
  String get jobCategoryCollaboration => '🤝 همکاری';

  @override
  String get jobCategoryTasks => '✅ وظایف';

  @override
  String get jobCategoryMiniJobs => '⚡ مشاغل کوچک';

  @override
  String get jobsEmpty => 'هنوز پستی وجود ندارد.';

  @override
  String get jobDeleteTitle => 'حذف پست؟';

  @override
  String get jobDeleteBody => 'آیا مطمئنید که می‌خواهید آن را حذف کنید؟';

  @override
  String jobsByAuthor(String name) => 'توسط: $name';

  @override
  String get jobsMineBadge => 'پست شما';

  @override
  String get selectCountryOptional => 'کشور را انتخاب کنید (اختیاری)';

  @override
  String get workCityAreaOptional => 'شهر/منطقه کار (اختیاری)';

  @override
  String get notifyJobPosts => 'اعلان‌های شغلی';

  @override
  String get howItWorksBtn => 'نحوه کارکرد';

  @override
  String get termsOfService => 'شرایط خدمات';

  @override
  String get completeProfileTitle => 'پروفایل را تکمیل کنید';

  @override
  String get completeProfileSubtitle =>
      'فیلدهای لازم را پر کنید تا در جامعه ظاهر شوید.';

  @override
  String get other => 'سایر…';

  @override
  String get searchCountry => 'جستجوی کشور…';

  @override
  String get pickCountry => 'کشور را انتخاب کنید';

  @override
  String get searchJob => 'جستجوی شغل…';

  @override
  String get pickJob => 'شغل را انتخاب کنید';

  @override
  String get job => 'شغل';

  @override
  String get loginTitle => 'ورود';

  @override
  String get password => 'رمز عبور';

  @override
  String get loginButton => 'ورود';

  @override
  String get googleSignIn => 'ادامه با Google';

  @override
  String get captchaWrong => 'پاسخ اشتباه';

  @override
  String get captchaRefresh => 'سوال جدید';

  @override
  String get noAccount => 'حساب ندارید؟';

  @override
  String get registerBtn => 'ثبت‌نام';

  @override
  String get registerTitle => 'ایجاد حساب';

  @override
  String get infoDemo => 'اطلاعات / نمایش';

  @override
  String get welcomeTitle => 'خوش آمدید!';

  @override
  String get demoChatTitle => 'مثال چت';

  @override
  String get continueBtn => 'ادامه';

  @override
  String get closeBtn => 'بستن';

  @override
  String get jobsBannerTitle => 'دنبال کار هستید؟';

  @override
  String get jobsBannerSubtitle => 'آگهی‌ها را ببینید ←';

  @override
  String get jobsBannerButton => 'آگهی‌های شغلی';

  @override
  String get lastSeenOffline => 'آفلاین';

  @override
  String get lastSeenJustNow => 'آخرین بازدید: همین الان';

  @override
  String lastSeenMinutes(int minutes) => 'آخرین بازدید: $minutes دقیقه پیش';

  @override
  String lastSeenHours(int hours) => 'آخرین بازدید: $hours ساعت پیش';

  @override
  String lastSeenDays(int days) => 'آخرین بازدید: $days روز پیش';

  @override
  String get chatTyping => 'در حال تایپ…';

  @override
  String get chatToday => 'امروز';

  @override
  String get chatYesterday => 'دیروز';

  @override
  String get filterResidence => 'کشور محل سکونت';

  @override
  String get workModeLabel => 'نحوه کار';

  @override
  String get workModeRemote => 'از راه دور';

  @override
  String get workModeHybrid => 'ترکیبی';

  @override
  String get workModeOnsite => 'حضوری';

  @override
  String get jobTimerTitle => 'تایمر آگهی شغلی';

  @override
  String get jobTimerDisabled => 'تایمر غیرفعال';

  @override
  String get jobTimerRefresh => 'تجدید می‌شود در';

  @override
  String get msgActionsTitle => 'پیام';

  @override
  String get msgActionsSubtitle => 'چه کار می‌خواهید انجام دهید؟';

  @override
  String get msgDeleteForMe => 'حذف برای من';

  @override
  String get msgDeleteForAll => 'حذف برای همه';

  @override
  String get msgDeleteForAllTitle => 'حذف برای همه؟';

  @override
  String get msgDeleteForAllBody =>
      'این پیام را برای همه به صورت دائمی حذف می‌کند.';

  @override
  String get msgReportMessage => 'گزارش پیام';

  @override
  String get reportUserAction => 'گزارش کاربر';

  @override
  String get reportTitle => 'گزارش';

  @override
  String get reportReasonLabel => 'دلیل';

  @override
  String get reportDetailsLabel => 'جزئیات (اختیاری)';

  @override
  String get reportSend => 'ارسال';

  @override
  String get reportSent => 'گزارش ارسال شد.';

  @override
  String get errAlreadyReported => 'قبلاً گزارش داده‌اید.';

  @override
  String get errReportLimit => 'به حداکثر تعداد گزارش امروز رسیده‌اید (۳).';

  @override
  String get errPermissionDenied => 'این عملیات مجاز نیست.';

  @override
  String get errGeneric => 'مشکلی پیش آمد. لطفاً دوباره امتحان کنید.';

  @override
  String get chatMessageHint => 'پیام بنویسید...';

  @override
  String get reportReasonSpam => 'اسپم/کلاهبرداری';

  @override
  String get reportReasonHarassment => 'آزار و اذیت';

  @override
  String get reportReasonHate => 'گفتار نفرت‌انگیز/نژادپرستی';

  @override
  String get reportReasonSexual => 'محتوای جنسی';

  @override
  String get reportReasonThreat => 'تهدید/خشونت';

  @override
  String get reportReasonFake => 'پروفایل جعلی';

  @override
  String get reportReasonOther => 'سایر';

  @override
  String get memberSince => 'عضو از';

  @override
  String get fullName => 'نام کاربری';

  @override
  String get businessOwnerBannerTitle => '👑 کارفرما';

  @override
  String get businessOwnerBannerSubtitle =>
      'پروفایل شما به عنوان کارفرما در جامعه شناخته شده است.';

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
