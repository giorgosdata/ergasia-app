// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'Ana Sayfa';

  @override
  String get jobs => 'İşler';

  @override
  String get chat => 'Sohbet';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Ayarlar';

  @override
  String get language => 'Dil';

  @override
  String get dash => '—';

  @override
  String get open => 'Açık';

  @override
  String get newJobs => 'Yeni iş ilanları';

  @override
  String get seeAll => 'Tümünü gör';

  @override
  String get newGeneric => 'Yeni';

  @override
  String newJobSnack(String title) {
    return 'Yeni iş ilanı: $title';
  }

  @override
  String jobsNoAccess(String error) {
    return 'İş ilanlarına erişimim yok (kurallar): $error';
  }

  @override
  String get noTitle => '(Başlık yok)';

  @override
  String get filterCountry => 'Köken ülkesi';

  @override
  String get filterJob => 'İş';

  @override
  String get allFem => 'Tümü';

  @override
  String get allNeut => 'Tümü';

  @override
  String get clearFilters => 'Temizle';

  @override
  String usersCount(int count) {
    return '$count kullanıcı';
  }

  @override
  String get noUsersFoundWithFilters => 'Bu filtrelerle kullanıcı bulunamadı.';

  @override
  String get userGeneric => 'Kullanıcı';

  @override
  String get jobTypeHiring => '📢 İşe alım';

  @override
  String get jobTypeJobSeeking => '🔍 İş arıyor';

  @override
  String get statusPrivate => '🔒 Gizli';

  @override
  String get statusHiring => '📢 İşe alım';

  @override
  String get statusOpenToWork => '🔍 Çalışmaya açık';

  @override
  String get statusOpenToOpportunities => '🤝 Tekliflere açık';

  @override
  String get statusNewInMarket => '🧭 İş pazarında yeni';

  @override
  String get ctaSendMessage => 'Mesaj gönder';

  @override
  String get ctaHiring => 'İşe alım';

  @override
  String get ctaLookingForJob => 'İş arıyorum';

  @override
  String get ctaNewInMarket => 'Pazarda yeni';

  @override
  String get ctaOpenToOpportunities => 'Fırsatlara açık';

  @override
  String get timeJustNow => 'az önce';

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes dk önce';
  }

  @override
  String timeHoursAgo(int hours) {
    return '$hours saat önce';
  }

  @override
  String timeDaysAgo(int days) {
    return '$days gün önce';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return '$weeks hafta önce';
  }

  @override
  String get notLoggedIn => 'Giriş yapılmadı';

  @override
  String profileCompletion(int percent) {
    return '%$percent tamamlandı';
  }

  @override
  String get email => 'E-posta';

  @override
  String get nickname => 'Takma ad';

  @override
  String get age => 'Yaş';

  @override
  String get country => 'Köken ülkesi';

  @override
  String get work => 'İş';

  @override
  String get changeAvatar => 'Avatarı değiştir';

  @override
  String get editProfile => 'Profili düzenle';

  @override
  String get logout => 'Çıkış yap';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get helpSupport => 'Yardım / Destek';

  @override
  String get deleteAccount => 'Hesabı sil';

  @override
  String get deleteAccountSubtitle => 'Bu işlem kalıcıdır.';

  @override
  String get deleteAccountConfirm =>
      'Hesabınızı silmek istediğinizden emin misiniz? Bu geri alınamaz.';

  @override
  String get cancel => 'İptal';

  @override
  String get delete => 'Sil';

  @override
  String get accountDeleted => 'Hesap silindi.';

  @override
  String get deleteNeedsRecentLogin =>
      'Güvenlik nedeniyle lütfen tekrar giriş yapın ve tekrar deneyin.';

  @override
  String get error => 'Hata';

  @override
  String get supportTitle => 'Destek';

  @override
  String get supportBody =>
      'Yardıma ihtiyacınız varsa bize ulaşabilir veya buradaki kılavuzu okuyabilirsiniz.';

  @override
  String get supportDeleteHintTitle =>
      'Hesabınızı silmekte sorun mu yaşıyorsunuz?';

  @override
  String get supportDeleteHintBody =>
      'Son giriş gerektiren bir mesaj görürseniz, çıkış yapın, tekrar giriş yapın ve ardından hesabı silmeyi deneyin.';

  @override
  String get supportPrivacyTitle => 'Gizlilik ve Veriler';

  @override
  String get supportPrivacyBody =>
      'Verileriniz güvenli şekilde saklanmaktadır. Hesabınızı Ayarlar\'dan silebilirsiniz.';

  @override
  String get tapToCopy => 'kopyalamak için dokun';

  @override
  String get copiedToClipboard => 'Panoya kopyalandı';

  @override
  String get mapTitle => 'Harita';

  @override
  String get refresh => 'Yenile';

  @override
  String get distance => 'Mesafe';

  @override
  String get me => 'Siz';

  @override
  String mapHeaderSubtitle(int count, String km) {
    return '$count yakın kullanıcı • ${km}km\'ye kadar';
  }

  @override
  String mapRadiusHint(int km, int maxKm) {
    return '$km km\'ye kadar kullanıcıları gösterir (maks $maxKm km)';
  }

  @override
  String get statusPrivateShort => '🔒 Gizli';

  @override
  String get statusOpenShort => '🌍 Açık';

  @override
  String get statusAvailableShort => '🔍 Müsait';

  @override
  String get statusNewShort => '🧭 Yeni';

  @override
  String get statusHiringShort => '📢 İşe alım';

  @override
  String get tapForProfileHint =>
      'Profil için dokun • Pin gizlilik titremesine sahip ✅';

  @override
  String languageLabel(String lang) {
    return 'Dil: $lang';
  }

  @override
  String get saveUpper => 'KAYDET';

  @override
  String get save => 'Kaydet';

  @override
  String get ok => 'Tamam';

  @override
  String get edit => 'Düzenle';

  @override
  String get maxShort => 'MAKS';

  @override
  String get enterNickname => 'Takma ad girin';

  @override
  String get nicknameTooShort => 'En az 2 karakter';

  @override
  String get enterAge => 'Yaş girin';

  @override
  String get ageMustBeNumber => 'Yaş bir sayı olmalıdır';

  @override
  String get ageMustBe18 => '18 yaşında veya daha büyük olmalısınız';

  @override
  String get ageInvalid => 'Geçerli bir yaş girin';

  @override
  String get errNicknameRequired => 'Takma ad girin';

  @override
  String get errNicknameMin2 => 'En az 2 karakter';

  @override
  String get errAgeRequired => 'Yaş girin';

  @override
  String get errAgeMustBeNumber => 'Yaş bir sayı olmalıdır';

  @override
  String get errAge18plus => '18 yaşında veya daha büyük olmalısınız';

  @override
  String get errAgeInvalid => 'Geçerli bir yaş girin';

  @override
  String get selectJob => 'İş seçin';

  @override
  String get selectCountry => 'Ülke seçin';

  @override
  String get selectGender => 'Cinsiyet seçin';

  @override
  String get selectLanguages => 'Dil seçin';

  @override
  String get errPickJob => 'İş seçin';

  @override
  String get errPickCountry => 'Ülke seçin';

  @override
  String get errPickResidence => 'İkamet ülkesi seçin';

  @override
  String get errPickGender => 'Cinsiyet seçin';

  @override
  String get errPickLanguages => 'En az bir dil seçin';

  @override
  String get errPickWorkCountry => 'Çalışma ülkesi seçin';

  @override
  String get errWorkCityRequired => 'Çalışma şehrini girin';

  @override
  String get errCompanyRequired => 'Şirket adı girin';

  @override
  String get editProfileTitle => 'Profili düzenle';

  @override
  String get otherDots => 'Diğer…';

  @override
  String get customJob => 'Özel iş';

  @override
  String get customJobHint => 'İşinizi yazın';

  @override
  String get customJobRequired => 'İşinizi yazın';

  @override
  String get customCountry => 'Özel ülke';

  @override
  String get customCountryHint => 'Ülkenizi yazın';

  @override
  String get customCountryRequired => 'Ülkenizi yazın';

  @override
  String get statusPickOne => 'Durum (1 seçin)';

  @override
  String get statusNone => '— Yok';

  @override
  String get statusPrivateSubtitle => 'Durumunuz diğerlerinden gizlendi';

  @override
  String get searchNicknameOrEmail => 'Takma ad veya e-posta ara…';

  @override
  String get gender => 'Cinsiyet';

  @override
  String get genderMale => 'Erkek';

  @override
  String get genderFemale => 'Kadın';

  @override
  String get genderOther => 'Diğer';

  @override
  String get languages => 'Diller';

  @override
  String get spokenLanguages => 'Konuşulan diller';

  @override
  String get workSection => 'İş';

  @override
  String get worksNow => 'Şu anda çalışıyor';

  @override
  String get companyHint => 'örn. Google, IKEA…';

  @override
  String get workCountryOptional => 'Çalışma ülkesi';

  @override
  String get selectWorkCountry => 'Çalışma ülkesi seçin';

  @override
  String get workCityOptional => 'Çalışma şehri / bölgesi';

  @override
  String get pastJobsTitle => 'Geçmiş işler (maks 3)';

  @override
  String get pastJobsEmpty => 'Henüz geçmiş iş yok.';

  @override
  String pastJobsAddCount(int count) {
    return 'Ekle ($count/3)';
  }

  @override
  String get pastJobAddTitle => 'Geçmiş iş ekle';

  @override
  String get pastJobEditTitle => 'Geçmiş işi düzenle';

  @override
  String get pastJobFieldTitle => 'Başlık';

  @override
  String get pastJobHintTitle => 'örn. Barista';

  @override
  String get pastJobFieldSector => 'Sektör';

  @override
  String get pastJobHintSector => 'örn. Konaklama';

  @override
  String get pastJobFieldCountry => 'Ülke';

  @override
  String get pastJobFieldCity => 'Şehir';

  @override
  String get pastJobHintCity => 'örn. Atina';

  @override
  String get company => 'Şirket';

  @override
  String languagesPickerTitle(int count, int max) {
    return 'Diller ($count/$max)';
  }

  @override
  String get noChatsYet => 'Henüz mesajınız yok.';

  @override
  String get chatDeleteTitle => 'Sohbeti sil';

  @override
  String get chatDeleteBody =>
      'Bunu yalnızca kendiniz için mi yoksa herkes için mi silmek istiyorsunuz?';

  @override
  String get chatDeleteOnlyMe => 'Yalnızca benim için';

  @override
  String get chatDeleteForAll => 'Herkes için';

  @override
  String get confirmTitle => 'Emin misiniz?';

  @override
  String get chatDeleteForAllConfirmBody =>
      'Bu, sohbeti herkes için (kalıcı olarak) silecektir.';

  @override
  String get jobMarketplace => 'İş Pazarı';

  @override
  String jobMarketplaceCount(int count) {
    return '$count ilan • İş Pazarı';
  }

  @override
  String get jobsFilterAll => 'Tümü';

  @override
  String get jobsFilterHiring => '📢 İşe alım';

  @override
  String get jobsFilterJobSeek => '🔍 İş arıyor';

  @override
  String get jobsCategoryAll => 'Tümü';

  @override
  String get jobCategoryJobs => '💼 İşler';

  @override
  String get jobCategoryCollaboration => '🤝 İşbirliği';

  @override
  String get jobCategoryTasks => '✅ Görevler';

  @override
  String get jobCategoryMiniJobs => '⚡ Mini işler';

  @override
  String get jobsEmpty => 'Henüz ilan yok.';

  @override
  String get jobDeleteTitle => 'İlanı sil?';

  @override
  String get jobDeleteBody => 'Silmek istediğinizden emin misiniz?';

  @override
  String jobsByAuthor(String name) {
    return 'Yazan: $name';
  }

  @override
  String get jobsMineBadge => 'Sizin';

  @override
  String get selectCountryOptional => 'Ülke seçin (isteğe bağlı)';

  @override
  String get workCityAreaOptional => 'Çalışma şehri/bölgesi (isteğe bağlı)';

  @override
  String get notifyJobPosts => 'İş bildirimleri';

  @override
  String get howItWorksBtn => 'Nasıl çalışır';

  @override
  String get termsOfService => 'Kullanım Koşulları';

  @override
  String get completeProfileTitle => 'Profilini tamamla';

  @override
  String get completeProfileSubtitle =>
      'Toplulukta görünmek için zorunlu alanları doldurun.';

  @override
  String get other => 'Diğer…';

  @override
  String get searchCountry => 'Ülke ara…';

  @override
  String get pickCountry => 'Ülke seçin';

  @override
  String get searchJob => 'İş ara…';

  @override
  String get pickJob => 'İş seçin';

  @override
  String get job => 'İş';

  @override
  String get loginTitle => 'Giriş';

  @override
  String get password => 'Şifre';

  @override
  String get loginButton => 'Giriş Yap';

  @override
  String get googleSignIn => 'Google ile devam et';

  @override
  String get captchaWrong => 'Yanlış cevap';

  @override
  String get captchaRefresh => 'Yeni soru';

  @override
  String get noAccount => 'Hesabınız yok mu?';

  @override
  String get registerBtn => 'Kayıt Ol';

  @override
  String get registerTitle => 'Hesap oluştur';

  @override
  String get infoDemo => 'Bilgi / Demo';

  @override
  String get welcomeTitle => 'Hoş geldiniz!';

  @override
  String get demoChatTitle => 'Sohbet örneği';

  @override
  String get continueBtn => 'Devam';

  @override
  String get closeBtn => 'Kapat';

  @override
  String get jobsBannerTitle => 'İş mi arıyorsun?';

  @override
  String get jobsBannerSubtitle => 'İlanları şimdi gör →';

  @override
  String get jobsBannerButton => 'İlanlar';

  @override
  String get lastSeenOffline => 'çevrimdışı';

  @override
  String get lastSeenJustNow => 'son görülme: az önce';

  @override
  String lastSeenMinutes(int minutes) => 'son görülme: $minutes dk önce';

  @override
  String lastSeenHours(int hours) => 'son görülme: $hours sa önce';

  @override
  String lastSeenDays(int days) => 'son görülme: $days gün önce';

  @override
  String get chatTyping => 'yazıyor…';

  @override
  String get chatToday => 'Bugün';

  @override
  String get chatYesterday => 'Dün';
  @override
  String get filterResidence => 'İkamet ülkesi';

  @override
  String get workModeLabel => 'Çalışma şekli';

  @override
  String get workModeRemote => 'Uzaktan';

  @override
  String get workModeHybrid => 'Hibrit';

  @override
  String get workModeOnsite => 'Yerinde';

  @override
  String get jobTimerTitle => 'Job Ad Timer';

  @override
  String get jobTimerDisabled => 'Timer disabled';

  @override
  String get jobTimerRefresh => 'Yenileniyor';


  @override
  String get msgActionsTitle => 'Mesaj';

  @override
  String get msgActionsSubtitle => 'Ne yapmak istiyorsun?';

  @override
  String get msgDeleteForMe => 'Yalnızca benim için sil';

  @override
  String get msgDeleteForAll => 'Herkes için sil';

  @override
  String get msgDeleteForAllTitle => 'Herkes için silinsin mi?';

  @override
  String get msgDeleteForAllBody => 'Bu, mesajı herkes için kalıcı olarak silecek.';

  @override
  String get msgReportMessage => 'Mesajı şikayet et';

  @override
  String get reportUserAction => 'Kullanıcıyı şikayet et';

  @override
  String get reportTitle => 'Şikayet';

  @override
  String get reportReasonLabel => 'Neden';

  @override
  String get reportDetailsLabel => 'Ayrıntılar (isteğe bağlı)';

  @override
  String get reportSend => 'Gönder';

  @override
  String get reportSent => 'Şikayet gönderildi.';

  @override
  String get errAlreadyReported => 'Zaten bir şikayet göndermişsiniz.';

  @override
  String get errReportLimit => 'Bugünkü şikayet limitine ulaştınız (3).';

  @override
  String get errPermissionDenied => 'Bu işleme izin verilmiyor.';

  @override
  String get errGeneric => 'Bir şeyler ters gitti. Lütfen tekrar deneyin.';

  @override
  String get chatMessageHint => 'Mesaj yazın...';

  @override
  String get reportReasonSpam => 'Spam/Dolandırıcılık';

  @override
  String get reportReasonHarassment => 'Taciz';

  @override
  String get reportReasonHate => 'Nefret söylemi/Irkçılık';

  @override
  String get reportReasonSexual => 'Cinsel içerik';

  @override
  String get reportReasonThreat => 'Tehditler/Şiddet';

  @override
  String get reportReasonFake => 'Sahte profil';

  @override
  String get reportReasonOther => 'Diğer';


  @override
  String get memberSince => 'Üye olma tarihi';

  @override
  String get fullName => 'Kullanıcı adı';

  @override
  String get businessOwnerBannerTitle => '👑 İşletme Sahibi';

  @override
  String get businessOwnerBannerSubtitle => 'Profiliniz işletme sahibi olarak işaretlenmiştir.';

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
