import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bg.dart';
import 'app_localizations_de.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sq.dart';
import 'app_localizations_sy.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('bg'),
    Locale('de'),
    Locale('el'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pt'),
    Locale('ro'),
    Locale('ru'),
    Locale('sq'),
    Locale('sy'),
    Locale('tr'),
    Locale('fa'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Repose'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @jobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get jobs;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @dash.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get dash;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @newJobs.
  ///
  /// In en, this message translates to:
  /// **'New job posts'**
  String get newJobs;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @newGeneric.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newGeneric;

  /// No description provided for @newJobSnack.
  ///
  /// In en, this message translates to:
  /// **'New job post: {title}'**
  String newJobSnack(String title);

  /// No description provided for @jobsNoAccess.
  ///
  /// In en, this message translates to:
  /// **'I don\'t have access to job posts (rules): {error}'**
  String jobsNoAccess(String error);

  /// No description provided for @noTitle.
  ///
  /// In en, this message translates to:
  /// **'(No title)'**
  String get noTitle;

  /// No description provided for @filterCountry.
  ///
  /// In en, this message translates to:
  /// **'Area / Country'**
  String get filterCountry;

  /// No description provided for @filterJob.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get filterJob;

  /// No description provided for @allFem.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFem;

  /// No description provided for @allNeut.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allNeut;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearFilters;

  /// No description provided for @usersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} users'**
  String usersCount(int count);

  /// No description provided for @noUsersFoundWithFilters.
  ///
  /// In en, this message translates to:
  /// **'No users found with these filters.'**
  String get noUsersFoundWithFilters;

  /// No description provided for @userGeneric.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userGeneric;

  /// No description provided for @jobTypeHiring.
  ///
  /// In en, this message translates to:
  /// **'📢 Hiring'**
  String get jobTypeHiring;

  /// No description provided for @jobTypeJobSeeking.
  ///
  /// In en, this message translates to:
  /// **'🔍 Job Seeking'**
  String get jobTypeJobSeeking;

  /// No description provided for @statusOpenToOpportunities.
  ///
  /// In en, this message translates to:
  /// **'🚀 Open to opportunities'**
  String get statusOpenToOpportunities;

  /// No description provided for @statusPrivate.
  ///
  /// In en, this message translates to:
  /// **'🔒 Private'**
  String get statusPrivate;

  /// No description provided for @statusHiring.
  ///
  /// In en, this message translates to:
  /// **'📢 Hiring'**
  String get statusHiring;

  /// No description provided for @statusOpenToWork.
  ///
  /// In en, this message translates to:
  /// **'🔍 Open to work'**
  String get statusOpenToWork;

  /// No description provided for @statusNewInMarket.
  ///
  /// In en, this message translates to:
  /// **'🧭 New to the job market'**
  String get statusNewInMarket;

  /// No description provided for @ctaSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get ctaSendMessage;

  /// No description provided for @ctaHiring.
  ///
  /// In en, this message translates to:
  /// **'Hiring'**
  String get ctaHiring;

  /// No description provided for @ctaLookingForJob.
  ///
  /// In en, this message translates to:
  /// **'Looking for a job'**
  String get ctaLookingForJob;

  /// No description provided for @ctaNewInMarket.
  ///
  /// In en, this message translates to:
  /// **'New in the market'**
  String get ctaNewInMarket;

  /// No description provided for @ctaOpenToOpportunities.
  ///
  /// In en, this message translates to:
  /// **'Open to opportunities'**
  String get ctaOpenToOpportunities;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String timeMinutesAgo(int minutes);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours ago'**
  String timeHoursAgo(int hours);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String timeDaysAgo(int days);

  /// No description provided for @timeWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{weeks} weeks ago'**
  String timeWeeksAgo(int weeks);

  /// No description provided for @notLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get notLoggedIn;

  /// No description provided for @profileCompletion.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String profileCompletion(int percent);

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @nickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nickname;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @changeAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change Avatar'**
  String get changeAvatar;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help / Support'**
  String get helpSupport;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This action is permanent.'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account? This can’t be undone.'**
  String get deleteAccountConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted.'**
  String get accountDeleted;

  /// No description provided for @deleteNeedsRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'For security reasons, please sign in again and try again.'**
  String get deleteNeedsRecentLogin;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportTitle;

  /// No description provided for @supportBody.
  ///
  /// In en, this message translates to:
  /// **'If you need help, you can contact us or read the guidance here.'**
  String get supportBody;

  /// No description provided for @supportDeleteHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Trouble deleting your account?'**
  String get supportDeleteHintTitle;

  /// No description provided for @supportDeleteHintBody.
  ///
  /// In en, this message translates to:
  /// **'If you see a message about requiring a recent login, log out, log in again, then try deleting the account.'**
  String get supportDeleteHintBody;

  /// No description provided for @supportPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Data'**
  String get supportPrivacyTitle;

  /// No description provided for @supportPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Your data is stored securely. You can delete your account from Settings.'**
  String get supportPrivacyBody;

  /// No description provided for @tapToCopy.
  ///
  /// In en, this message translates to:
  /// **'tap to copy'**
  String get tapToCopy;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapTitle;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @me.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get me;

  /// No description provided for @mapHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} users nearby • up to {km}km'**
  String mapHeaderSubtitle(int count, String km);

  /// No description provided for @mapRadiusHint.
  ///
  /// In en, this message translates to:
  /// **'Shows users up to {km} km (max {maxKm} km)'**
  String mapRadiusHint(int km, int maxKm);

  /// No description provided for @statusPrivateShort.
  ///
  /// In en, this message translates to:
  /// **'🔒 Private'**
  String get statusPrivateShort;

  /// No description provided for @statusOpenShort.
  ///
  /// In en, this message translates to:
  /// **'🌍 Open'**
  String get statusOpenShort;

  /// No description provided for @statusAvailableShort.
  ///
  /// In en, this message translates to:
  /// **'🔍 Available'**
  String get statusAvailableShort;

  /// No description provided for @statusNewShort.
  ///
  /// In en, this message translates to:
  /// **'🧭 New'**
  String get statusNewShort;

  /// No description provided for @statusHiringShort.
  ///
  /// In en, this message translates to:
  /// **'📢 Hiring'**
  String get statusHiringShort;

  /// No description provided for @tapForProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Tap for profile • Pin has privacy jitter ✅'**
  String get tapForProfileHint;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Lang: {lang}'**
  String languageLabel(String lang);

  /// No description provided for @saveUpper.
  ///
  /// In en, this message translates to:
  /// **'SAVE'**
  String get saveUpper;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @maxShort.
  ///
  /// In en, this message translates to:
  /// **'MAX'**
  String get maxShort;

  /// No description provided for @enterNickname.
  ///
  /// In en, this message translates to:
  /// **'Enter nickname'**
  String get enterNickname;

  /// No description provided for @nicknameTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 2 characters'**
  String get nicknameTooShort;

  /// No description provided for @enterAge.
  ///
  /// In en, this message translates to:
  /// **'Enter age'**
  String get enterAge;

  /// No description provided for @ageMustBeNumber.
  ///
  /// In en, this message translates to:
  /// **'Age must be a number'**
  String get ageMustBeNumber;

  /// No description provided for @ageMustBe18.
  ///
  /// In en, this message translates to:
  /// **'You must be 18+'**
  String get ageMustBe18;

  /// No description provided for @ageInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid age'**
  String get ageInvalid;

  /// No description provided for @errNicknameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter nickname'**
  String get errNicknameRequired;

  /// No description provided for @errNicknameMin2.
  ///
  /// In en, this message translates to:
  /// **'At least 2 characters'**
  String get errNicknameMin2;

  /// No description provided for @errAgeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter age'**
  String get errAgeRequired;

  /// No description provided for @errAgeMustBeNumber.
  ///
  /// In en, this message translates to:
  /// **'Age must be a number'**
  String get errAgeMustBeNumber;

  /// No description provided for @errAge18plus.
  ///
  /// In en, this message translates to:
  /// **'You must be 18+'**
  String get errAge18plus;

  /// No description provided for @errAgeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid age'**
  String get errAgeInvalid;

  /// No description provided for @selectJob.
  ///
  /// In en, this message translates to:
  /// **'Select job'**
  String get selectJob;

  /// No description provided for @selectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get selectCountry;

  /// No description provided for @selectGender.
  ///
  /// In en, this message translates to:
  /// **'Select gender'**
  String get selectGender;

  /// No description provided for @selectLanguages.
  ///
  /// In en, this message translates to:
  /// **'Select languages'**
  String get selectLanguages;

  /// No description provided for @errPickJob.
  ///
  /// In en, this message translates to:
  /// **'Select job'**
  String get errPickJob;

  /// No description provided for @errPickCountry.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get errPickCountry;

  /// No description provided for @errPickResidence.
  ///
  /// In en, this message translates to:
  /// **'Select country of residence'**
  String get errPickResidence;

  /// No description provided for @errPickGender.
  ///
  /// In en, this message translates to:
  /// **'Select gender'**
  String get errPickGender;

  /// No description provided for @errPickLanguages.
  ///
  /// In en, this message translates to:
  /// **'Select at least one language'**
  String get errPickLanguages;

  /// No description provided for @errPickWorkCountry.
  ///
  /// In en, this message translates to:
  /// **'Select work country'**
  String get errPickWorkCountry;

  /// No description provided for @errWorkCityRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter work city'**
  String get errWorkCityRequired;

  /// No description provided for @errCompanyRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter company name'**
  String get errCompanyRequired;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// No description provided for @otherDots.
  ///
  /// In en, this message translates to:
  /// **'Other…'**
  String get otherDots;

  /// No description provided for @customJob.
  ///
  /// In en, this message translates to:
  /// **'Custom job'**
  String get customJob;

  /// No description provided for @customJobHint.
  ///
  /// In en, this message translates to:
  /// **'Write your job'**
  String get customJobHint;

  /// No description provided for @customJobRequired.
  ///
  /// In en, this message translates to:
  /// **'Write your job'**
  String get customJobRequired;

  /// No description provided for @customCountry.
  ///
  /// In en, this message translates to:
  /// **'Custom country'**
  String get customCountry;

  /// No description provided for @customCountryHint.
  ///
  /// In en, this message translates to:
  /// **'Write your country'**
  String get customCountryHint;

  /// No description provided for @customCountryRequired.
  ///
  /// In en, this message translates to:
  /// **'Write your country'**
  String get customCountryRequired;

  /// No description provided for @statusPickOne.
  ///
  /// In en, this message translates to:
  /// **'Status (choose 1)'**
  String get statusPickOne;

  /// No description provided for @statusNone.
  ///
  /// In en, this message translates to:
  /// **'— None'**
  String get statusNone;

  /// No description provided for @statusPrivateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your status is hidden from others'**
  String get statusPrivateSubtitle;

  /// No description provided for @searchNicknameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Search nickname or email…'**
  String get searchNicknameOrEmail;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @languages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languages;

  /// No description provided for @spokenLanguages.
  ///
  /// In en, this message translates to:
  /// **'Spoken Languages'**
  String get spokenLanguages;

  /// No description provided for @workSection.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get workSection;

  /// No description provided for @worksNow.
  ///
  /// In en, this message translates to:
  /// **'Currently working'**
  String get worksNow;

  /// No description provided for @companyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Google, IKEA…'**
  String get companyHint;

  /// No description provided for @workCountryOptional.
  ///
  /// In en, this message translates to:
  /// **'Work country'**
  String get workCountryOptional;

  /// No description provided for @selectWorkCountry.
  ///
  /// In en, this message translates to:
  /// **'Select work country'**
  String get selectWorkCountry;

  /// No description provided for @workCityOptional.
  ///
  /// In en, this message translates to:
  /// **'Work city / area'**
  String get workCityOptional;

  /// No description provided for @pastJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Past jobs (max 3)'**
  String get pastJobsTitle;

  /// No description provided for @pastJobsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No past jobs yet.'**
  String get pastJobsEmpty;

  /// No description provided for @pastJobsAddCount.
  ///
  /// In en, this message translates to:
  /// **'Add ({count}/3)'**
  String pastJobsAddCount(int count);

  /// No description provided for @pastJobAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add past job'**
  String get pastJobAddTitle;

  /// No description provided for @pastJobEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit past job'**
  String get pastJobEditTitle;

  /// No description provided for @pastJobFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get pastJobFieldTitle;

  /// No description provided for @pastJobHintTitle.
  ///
  /// In en, this message translates to:
  /// **'e.g. Barista'**
  String get pastJobHintTitle;

  /// No description provided for @pastJobFieldSector.
  ///
  /// In en, this message translates to:
  /// **'Sector'**
  String get pastJobFieldSector;

  /// No description provided for @pastJobHintSector.
  ///
  /// In en, this message translates to:
  /// **'e.g. Hospitality'**
  String get pastJobHintSector;

  /// No description provided for @pastJobFieldCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get pastJobFieldCountry;

  /// No description provided for @pastJobFieldCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get pastJobFieldCity;

  /// No description provided for @pastJobHintCity.
  ///
  /// In en, this message translates to:
  /// **'e.g. Athens'**
  String get pastJobHintCity;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @languagesPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Languages ({count}/{max})'**
  String languagesPickerTitle(int count, int max);

  /// No description provided for @noChatsYet.
  ///
  /// In en, this message translates to:
  /// **'You don’t have any messages yet.'**
  String get noChatsYet;

  /// No description provided for @chatDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete chat'**
  String get chatDeleteTitle;

  /// No description provided for @chatDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete it only for you or for everyone?'**
  String get chatDeleteBody;

  /// No description provided for @chatDeleteOnlyMe.
  ///
  /// In en, this message translates to:
  /// **'Only for me'**
  String get chatDeleteOnlyMe;

  /// No description provided for @chatDeleteForAll.
  ///
  /// In en, this message translates to:
  /// **'For everyone'**
  String get chatDeleteForAll;

  /// No description provided for @confirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get confirmTitle;

  /// No description provided for @chatDeleteForAllConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will delete the chat for everyone (permanently).'**
  String get chatDeleteForAllConfirmBody;

  /// No description provided for @jobMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Job Marketplace'**
  String get jobMarketplace;

  /// No description provided for @jobMarketplaceCount.
  ///
  /// In en, this message translates to:
  /// **'{count} posts • Job Marketplace'**
  String jobMarketplaceCount(int count);

  /// No description provided for @jobsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get jobsFilterAll;

  /// No description provided for @jobsFilterHiring.
  ///
  /// In en, this message translates to:
  /// **'📢 Hiring'**
  String get jobsFilterHiring;

  /// No description provided for @jobsFilterJobSeek.
  ///
  /// In en, this message translates to:
  /// **'🔍 Job seek'**
  String get jobsFilterJobSeek;

  /// No description provided for @jobsCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get jobsCategoryAll;

  /// No description provided for @jobCategoryJobs.
  ///
  /// In en, this message translates to:
  /// **'💼 Jobs'**
  String get jobCategoryJobs;

  /// No description provided for @jobCategoryCollaboration.
  ///
  /// In en, this message translates to:
  /// **'🤝 Collaboration'**
  String get jobCategoryCollaboration;

  /// No description provided for @jobCategoryTasks.
  ///
  /// In en, this message translates to:
  /// **'✅ Tasks'**
  String get jobCategoryTasks;

  /// No description provided for @jobCategoryMiniJobs.
  ///
  /// In en, this message translates to:
  /// **'⚡ Mini Jobs'**
  String get jobCategoryMiniJobs;

  /// No description provided for @jobsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No posts yet.'**
  String get jobsEmpty;

  /// No description provided for @jobDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete post?'**
  String get jobDeleteTitle;

  /// No description provided for @jobDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete it?'**
  String get jobDeleteBody;

  /// No description provided for @jobsByAuthor.
  ///
  /// In en, this message translates to:
  /// **'By: {name}'**
  String jobsByAuthor(String name);

  /// No description provided for @jobsMineBadge.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get jobsMineBadge;

  /// No description provided for @selectCountryOptional.
  ///
  /// In en, this message translates to:
  /// **'Select country (optional)'**
  String get selectCountryOptional;

  /// No description provided for @workCityAreaOptional.
  ///
  /// In en, this message translates to:
  /// **'Work city/area (optional)'**
  String get workCityAreaOptional;

  /// No description provided for @notifyJobPosts.
  ///
  /// In en, this message translates to:
  /// **'Job notifications'**
  String get notifyJobPosts;

  /// No description provided for @howItWorksBtn.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howItWorksBtn;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @completeProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get completeProfileTitle;

  /// No description provided for @completeProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fill in the required fields to appear in the community.'**
  String get completeProfileSubtitle;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other…'**
  String get other;

  /// No description provided for @searchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search country…'**
  String get searchCountry;

  /// No description provided for @pickCountry.
  ///
  /// In en, this message translates to:
  /// **'Pick a country'**
  String get pickCountry;

  /// No description provided for @searchJob.
  ///
  /// In en, this message translates to:
  /// **'Search job…'**
  String get searchJob;

  /// No description provided for @pickJob.
  ///
  /// In en, this message translates to:
  /// **'Pick a job'**
  String get pickJob;

  /// No description provided for @job.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get job;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginTitle;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginButton;

  /// No description provided for @googleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get googleSignIn;

  /// No description provided for @captchaWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong answer'**
  String get captchaWrong;

  /// No description provided for @captchaRefresh.
  ///
  /// In en, this message translates to:
  /// **'New question'**
  String get captchaRefresh;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccount;

  /// No description provided for @registerBtn.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerBtn;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerTitle;

  /// No description provided for @infoDemo.
  ///
  /// In en, this message translates to:
  /// **'Info / Demo'**
  String get infoDemo;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get welcomeTitle;

  /// No description provided for @demoChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo chat example'**
  String get demoChatTitle;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @closeBtn.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeBtn;

  /// No description provided for @jobsBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Looking for a job?'**
  String get jobsBannerTitle;

  /// No description provided for @jobsBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check the listings now →'**
  String get jobsBannerSubtitle;

  /// No description provided for @jobsBannerButton.
  ///
  /// In en, this message translates to:
  /// **'Job posts'**
  String get jobsBannerButton;

  /// No description provided for @lastSeenOffline.
  String get lastSeenOffline;

  /// No description provided for @lastSeenJustNow.
  String get lastSeenJustNow;

  /// No description provided for @lastSeenMinutes.
  String lastSeenMinutes(int minutes);

  /// No description provided for @lastSeenHours.
  String lastSeenHours(int hours);

  /// No description provided for @lastSeenDays.
  String lastSeenDays(int days);

  /// No description provided for @chatTyping.
  String get chatTyping;

  /// No description provided for @chatToday.
  String get chatToday;

  /// No description provided for @chatYesterday.
  String get chatYesterday;

  /// No description provided for @filterResidence.
  String get filterResidence;

  /// No description provided for @workModeLabel.
  String get workModeLabel;

  /// No description provided for @workModeRemote.
  String get workModeRemote;

  /// No description provided for @workModeHybrid.
  String get workModeHybrid;

  /// No description provided for @workModeOnsite.
  String get workModeOnsite;

  /// No description provided for @jobTimerRefresh.
  String get jobTimerRefresh;

  /// No description provided for @jobTimerTitle.
  String get jobTimerTitle;

  /// No description provided for @jobTimerDisabled.
  String get jobTimerDisabled;

  /// No description provided for @msgActionsTitle.
  String get msgActionsTitle;

  /// No description provided for @msgActionsSubtitle.
  String get msgActionsSubtitle;

  /// No description provided for @msgDeleteForMe.
  String get msgDeleteForMe;

  /// No description provided for @msgDeleteForAll.
  String get msgDeleteForAll;

  /// No description provided for @msgDeleteForAllTitle.
  String get msgDeleteForAllTitle;

  /// No description provided for @msgDeleteForAllBody.
  String get msgDeleteForAllBody;

  /// No description provided for @msgReportMessage.
  String get msgReportMessage;

  /// No description provided for @reportUserAction.
  String get reportUserAction;

  /// No description provided for @reportTitle.
  String get reportTitle;

  /// No description provided for @reportReasonLabel.
  String get reportReasonLabel;

  /// No description provided for @reportDetailsLabel.
  String get reportDetailsLabel;

  /// No description provided for @reportSend.
  String get reportSend;

  /// No description provided for @reportSent.
  String get reportSent;

  /// No description provided for @errAlreadyReported.
  String get errAlreadyReported;

  /// No description provided for @errReportLimit.
  String get errReportLimit;

  /// No description provided for @errPermissionDenied.
  String get errPermissionDenied;

  /// No description provided for @errGeneric.
  String get errGeneric;

  /// No description provided for @chatMessageHint.
  String get chatMessageHint;

  /// No description provided for @reportReasonSpam.
  String get reportReasonSpam;

  /// No description provided for @reportReasonHarassment.
  String get reportReasonHarassment;

  /// No description provided for @reportReasonHate.
  String get reportReasonHate;

  /// No description provided for @reportReasonSexual.
  String get reportReasonSexual;

  /// No description provided for @reportReasonThreat.
  String get reportReasonThreat;

  /// No description provided for @reportReasonFake.
  String get reportReasonFake;

  /// No description provided for @reportReasonOther.
  String get reportReasonOther;

  /// No description provided for @memberSince.
  String get memberSince;

  /// No description provided for @fullName.
  String get fullName;

  /// No description provided for @businessOwnerBannerTitle.
  String get businessOwnerBannerTitle;

  /// No description provided for @businessOwnerBannerSubtitle.
  String get businessOwnerBannerSubtitle;

  String get filters;
  String get apply;
  String get onlineStatus;
  String get offlineStatus;
  String get lastSeenLabel;
  String get locationShort;
  String get viewPost;
  String get newMessage;
  String get userNotFound;
  String get jobPost;
  String get jobPostNoLongerExists;
  String get translate;
  String get translating;
  String get original;
  String get alreadyInAppLanguage;
  String get jobAuthorNotFound;
  String get ownPost;
  String get usageInstructions;
  String get iconsGuide;
  String get errEmailRequired;
  String get errEmailInvalid;
  String get errPasswordRequired;
  String get errPasswordMin6;
  String errFieldRequired(String label);
  String get helpUsersListTitle;
  String get helpUsersListBody;
  String get helpFiltersTitle;
  String get helpFiltersBody;
  String get helpNewBadgeTitle;
  String get helpNewBadgeBody;
  String get helpTimerTitle;
  String get helpTimerBody;
  String get helpSendMsgTitle;
  String get helpSendMsgBody;
  String get helpJobPostsTitle;
  String get helpJobPostsBody;
  String get helpMapTitle;
  String get helpMapBody;
  String get helpProfileTitle;
  String get helpProfileBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'bg',
    'de',
    'el',
    'en',
    'es',
    'fr',
    'it',
    'pt',
    'ro',
    'ru',
    'sq',
    'sy',
    'tr',
    'fa',
    'ur',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'bg':
      return AppLocalizationsBg();
    case 'de':
      return AppLocalizationsDe();
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'sq':
      return AppLocalizationsSq();
    case 'sy':
      return AppLocalizationsSy();
    case 'tr':
      return AppLocalizationsTr();
    case 'fa':
      return AppLocalizationsFa();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
