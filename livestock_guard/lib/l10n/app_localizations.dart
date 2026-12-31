import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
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
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'LivestockGuard'**
  String get appTitle;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to manage your farm'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @createNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Create new account'**
  String get createNewAccount;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @passwordMin.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMin;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @animals.
  ///
  /// In en, this message translates to:
  /// **'Animals'**
  String get animals;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @feed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get feed;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @farm.
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get farm;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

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

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @createAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register to start protecting your livestock'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterName;

  /// No description provided for @passwordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsMismatch;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @enterValidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get enterValidPhone;

  /// No description provided for @verifyPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone'**
  String get verifyPhoneTitle;

  /// No description provided for @verifyPhoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {phone}'**
  String verifyPhoneSubtitle(String phone);

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get verificationCode;

  /// No description provided for @enterValidCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get enterValidCode;

  /// No description provided for @verifyContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify and continue'**
  String get verifyContinue;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we will send a reset link'**
  String get forgotSubtitle;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @firebaseNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Firebase not connected yet'**
  String get firebaseNotConnected;

  /// No description provided for @farmSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your farm'**
  String get farmSetupTitle;

  /// No description provided for @farmSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your farm. You can edit this later.'**
  String get farmSetupSubtitle;

  /// No description provided for @farmName.
  ///
  /// In en, this message translates to:
  /// **'Farm name'**
  String get farmName;

  /// No description provided for @locationField.
  ///
  /// In en, this message translates to:
  /// **'Location (city / village)'**
  String get locationField;

  /// No description provided for @enterFarmName.
  ///
  /// In en, this message translates to:
  /// **'Enter your farm name'**
  String get enterFarmName;

  /// No description provided for @enterLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter your location'**
  String get enterLocation;

  /// No description provided for @addFarmPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add farm photo'**
  String get addFarmPhoto;

  /// No description provided for @useGps.
  ///
  /// In en, this message translates to:
  /// **'Use my GPS location'**
  String get useGps;

  /// No description provided for @saveFarm.
  ///
  /// In en, this message translates to:
  /// **'Save farm'**
  String get saveFarm;

  /// No description provided for @photoSoon.
  ///
  /// In en, this message translates to:
  /// **'Photo upload coming soon'**
  String get photoSoon;

  /// No description provided for @gpsSoon.
  ///
  /// In en, this message translates to:
  /// **'GPS location coming soon'**
  String get gpsSoon;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Assalam o Alaikum'**
  String get greeting;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention today'**
  String get needsAttention;

  /// No description provided for @myAnimals.
  ///
  /// In en, this message translates to:
  /// **'My Animals'**
  String get myAnimals;

  /// No description provided for @addAnimal.
  ///
  /// In en, this message translates to:
  /// **'Add Animal'**
  String get addAnimal;

  /// No description provided for @vaccines.
  ///
  /// In en, this message translates to:
  /// **'Vaccines'**
  String get vaccines;

  /// No description provided for @feedStock.
  ///
  /// In en, this message translates to:
  /// **'Feed stock'**
  String get feedStock;

  /// No description provided for @health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get health;

  /// No description provided for @vaccinesDue.
  ///
  /// In en, this message translates to:
  /// **'Vaccines due'**
  String get vaccinesDue;

  /// No description provided for @lowFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed alerts'**
  String get lowFeed;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get lowStock;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @soonMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} is coming soon'**
  String soonMessage(String name);

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @locationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Location not set'**
  String get locationNotSet;

  /// No description provided for @sampleVaccineTitle.
  ///
  /// In en, this message translates to:
  /// **'Cow #12 - FMD vaccine'**
  String get sampleVaccineTitle;

  /// No description provided for @sampleVaccineSub.
  ///
  /// In en, this message translates to:
  /// **'Overdue by 3 days'**
  String get sampleVaccineSub;

  /// No description provided for @sampleFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Wheat bran stock'**
  String get sampleFeedTitle;

  /// No description provided for @sampleFeedSub.
  ///
  /// In en, this message translates to:
  /// **'Only 2 bags left'**
  String get sampleFeedSub;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Healthy animals. Prosperous farmers.'**
  String get splashTagline;

  /// No description provided for @authWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get authWrongCredentials;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'This email is not valid'**
  String get authInvalidEmail;

  /// No description provided for @authEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists'**
  String get authEmailInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get authWeakPassword;

  /// No description provided for @authNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get authNoInternet;

  /// No description provided for @authTooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Please wait and try again'**
  String get authTooManyTries;

  /// No description provided for @authGenericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again'**
  String get authGenericError;

  /// No description provided for @farmerDefault.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get farmerDefault;

  /// No description provided for @myFarmDefault.
  ///
  /// In en, this message translates to:
  /// **'My Farm'**
  String get myFarmDefault;

  /// No description provided for @farmProfile.
  ///
  /// In en, this message translates to:
  /// **'Farm profile'**
  String get farmProfile;

  /// No description provided for @editFarm.
  ///
  /// In en, this message translates to:
  /// **'Edit farm'**
  String get editFarm;

  /// No description provided for @farmType.
  ///
  /// In en, this message translates to:
  /// **'Farm type'**
  String get farmType;

  /// No description provided for @selectFarmType.
  ///
  /// In en, this message translates to:
  /// **'Select your farm type'**
  String get selectFarmType;

  /// No description provided for @farmTypeDairy.
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get farmTypeDairy;

  /// No description provided for @farmTypeBeef.
  ///
  /// In en, this message translates to:
  /// **'Beef'**
  String get farmTypeBeef;

  /// No description provided for @farmTypePoultry.
  ///
  /// In en, this message translates to:
  /// **'Poultry'**
  String get farmTypePoultry;

  /// No description provided for @farmTypeMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get farmTypeMixed;

  /// No description provided for @farmTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get farmTypeOther;

  /// No description provided for @farmSize.
  ///
  /// In en, this message translates to:
  /// **'Farm size in acres (optional)'**
  String get farmSize;

  /// No description provided for @enterValidSize.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid size'**
  String get enterValidSize;

  /// No description provided for @farmSizeValue.
  ///
  /// In en, this message translates to:
  /// **'{size} acres'**
  String farmSizeValue(String size);

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @photoGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get photoGallery;

  /// No description provided for @photoCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoCamera;

  /// No description provided for @photoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This photo is too large. Please choose a smaller one'**
  String get photoTooLarge;

  /// No description provided for @gpsFound.
  ///
  /// In en, this message translates to:
  /// **'Location found'**
  String get gpsFound;

  /// No description provided for @gpsDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied'**
  String get gpsDenied;

  /// No description provided for @gpsOff.
  ///
  /// In en, this message translates to:
  /// **'Could not get your location. Turn on GPS and try again'**
  String get gpsOff;

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// No description provided for @createdOn.
  ///
  /// In en, this message translates to:
  /// **'Created on'**
  String get createdOn;

  /// No description provided for @noFarmYet.
  ///
  /// In en, this message translates to:
  /// **'No farm yet'**
  String get noFarmYet;

  /// No description provided for @noFarmSub.
  ///
  /// In en, this message translates to:
  /// **'Add your farm to get started'**
  String get noFarmSub;

  /// No description provided for @addYourFarm.
  ///
  /// In en, this message translates to:
  /// **'Add your farm'**
  String get addYourFarm;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @checkEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkEmailTitle;

  /// No description provided for @checkEmailBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a password reset link to {email}. Open it to choose a new password.'**
  String checkEmailBody(String email);

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get backToLogin;

  /// No description provided for @sendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get sendAgain;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {email}. Open it to verify your account.'**
  String verifyEmailBody(String email);

  /// No description provided for @resendEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get resendEmail;

  /// No description provided for @iHaveVerified.
  ///
  /// In en, this message translates to:
  /// **'I have verified'**
  String get iHaveVerified;

  /// No description provided for @verificationSent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent'**
  String get verificationSent;

  /// No description provided for @emailVerified.
  ///
  /// In en, this message translates to:
  /// **'Email verified. Thank you!'**
  String get emailVerified;

  /// No description provided for @notVerifiedYet.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet. Open the link in your email first.'**
  String get notVerifiedYet;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @profileEditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update your name and phone number'**
  String get profileEditSubtitle;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileSaved;

  /// No description provided for @emailReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Email is your login and cannot be changed here'**
  String get emailReadOnly;

  /// No description provided for @animalDetails.
  ///
  /// In en, this message translates to:
  /// **'Animal Details'**
  String get animalDetails;

  /// No description provided for @animalName.
  ///
  /// In en, this message translates to:
  /// **'Animal Name'**
  String get animalName;

  /// No description provided for @tagNumber.
  ///
  /// In en, this message translates to:
  /// **'Tag Number'**
  String get tagNumber;

  /// No description provided for @tagLabel.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get tagLabel;

  /// No description provided for @species.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get species;

  /// No description provided for @animalType.
  ///
  /// In en, this message translates to:
  /// **'Animal Type'**
  String get animalType;

  /// No description provided for @cattle.
  ///
  /// In en, this message translates to:
  /// **'Cattle'**
  String get cattle;

  /// No description provided for @buffaloes.
  ///
  /// In en, this message translates to:
  /// **'Buffaloes'**
  String get buffaloes;

  /// No description provided for @goats.
  ///
  /// In en, this message translates to:
  /// **'Goats'**
  String get goats;

  /// No description provided for @breed.
  ///
  /// In en, this message translates to:
  /// **'Breed'**
  String get breed;

  /// No description provided for @sex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get sex;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// No description provided for @invalidDate.
  ///
  /// In en, this message translates to:
  /// **'Invalid date'**
  String get invalidDate;

  /// No description provided for @lessThanOneMonth.
  ///
  /// In en, this message translates to:
  /// **'Less than 1 month'**
  String get lessThanOneMonth;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get month;

  /// No description provided for @months.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get months;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'year'**
  String get year;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get years;

  /// No description provided for @deleteAnimalQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete Animal?'**
  String get deleteAnimalQuestion;

  /// No description provided for @deleteAnimalPrompt.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name} from your animal records?'**
  String deleteAnimalPrompt(String name);

  /// No description provided for @searchAnimals.
  ///
  /// In en, this message translates to:
  /// **'Search animals'**
  String get searchAnimals;

  /// No description provided for @allAnimals.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allAnimals;

  /// No description provided for @noAnimalsYet.
  ///
  /// In en, this message translates to:
  /// **'No animals added yet'**
  String get noAnimalsYet;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAnimal.
  ///
  /// In en, this message translates to:
  /// **'Delete Animal'**
  String get deleteAnimal;

  /// No description provided for @deleteAnimalConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this animal?'**
  String get deleteAnimalConfirmation;

  /// No description provided for @animalAdded.
  ///
  /// In en, this message translates to:
  /// **'Animal added successfully'**
  String get animalAdded;

  /// No description provided for @animalUpdated.
  ///
  /// In en, this message translates to:
  /// **'Animal updated successfully'**
  String get animalUpdated;

  /// No description provided for @animalDeleted.
  ///
  /// In en, this message translates to:
  /// **'Animal deleted successfully'**
  String get animalDeleted;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @manageLivestock.
  ///
  /// In en, this message translates to:
  /// **'Manage your livestock with ease'**
  String get manageLivestock;

  /// No description provided for @animalsOnFarm.
  ///
  /// In en, this message translates to:
  /// **'{count} animals on your farm'**
  String animalsOnFarm(int count);

  /// No description provided for @animalOnFarm.
  ///
  /// In en, this message translates to:
  /// **'{count} animal on your farm'**
  String animalOnFarm(int count);

  /// No description provided for @searchNameOrTag.
  ///
  /// In en, this message translates to:
  /// **'Search name or tag number...'**
  String get searchNameOrTag;

  /// No description provided for @yourAnimals.
  ///
  /// In en, this message translates to:
  /// **'Your Animals'**
  String get yourAnimals;

  /// No description provided for @found.
  ///
  /// In en, this message translates to:
  /// **'found'**
  String get found;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All animals'**
  String get allCategories;

  /// No description provided for @noAnimalsFound.
  ///
  /// In en, this message translates to:
  /// **'No animals found'**
  String get noAnimalsFound;

  /// No description provided for @tryAnotherSearch.
  ///
  /// In en, this message translates to:
  /// **'Try another name, tag number, or category.'**
  String get tryAnotherSearch;

  /// No description provided for @addFirstAnimalDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your first animal to start managing its health, vaccinations and more.'**
  String get addFirstAnimalDescription;

  /// No description provided for @tagWithNumber.
  ///
  /// In en, this message translates to:
  /// **'Tag {tag}'**
  String tagWithNumber(String tag);

  /// No description provided for @animalInformation.
  ///
  /// In en, this message translates to:
  /// **'Animal Information'**
  String get animalInformation;

  /// No description provided for @addAnimalDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the details of your new animal.'**
  String get addAnimalDescription;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Photo'**
  String get addPhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @unableToSelectPhoto.
  ///
  /// In en, this message translates to:
  /// **'Unable to select photo: {error}'**
  String unableToSelectPhoto(String error);

  /// No description provided for @selectDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Select date of birth'**
  String get selectDateOfBirth;

  /// No description provided for @selectAnimalType.
  ///
  /// In en, this message translates to:
  /// **'Select animal type'**
  String get selectAnimalType;

  /// No description provided for @selectSex.
  ///
  /// In en, this message translates to:
  /// **'Select sex'**
  String get selectSex;

  /// No description provided for @enterAnimalName.
  ///
  /// In en, this message translates to:
  /// **'Enter animal name'**
  String get enterAnimalName;

  /// No description provided for @animalNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bella'**
  String get animalNameHint;

  /// No description provided for @tagNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. COW-001'**
  String get tagNumberHint;

  /// No description provided for @enterIdentificationNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter an identification number'**
  String get enterIdentificationNumber;

  /// No description provided for @chooseDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Choose date of birth'**
  String get chooseDateOfBirth;

  /// No description provided for @enterBreed.
  ///
  /// In en, this message translates to:
  /// **'Enter breed'**
  String get enterBreed;

  /// No description provided for @selectAnimalTypeAndSex.
  ///
  /// In en, this message translates to:
  /// **'Please select animal type and sex.'**
  String get selectAnimalTypeAndSex;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @saveAnimal.
  ///
  /// In en, this message translates to:
  /// **'Save Animal'**
  String get saveAnimal;

  /// No description provided for @vaccinesDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Vaccines Due'**
  String get vaccinesDueTitle;

  /// No description provided for @vaccinationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your animals protected'**
  String get vaccinationSubtitle;

  /// No description provided for @vaccinationViewStatusFor.
  ///
  /// In en, this message translates to:
  /// **'View vaccination status for'**
  String get vaccinationViewStatusFor;

  /// No description provided for @vaccinationAllAnimals.
  ///
  /// In en, this message translates to:
  /// **'All animals'**
  String get vaccinationAllAnimals;

  /// No description provided for @vaccinationOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get vaccinationOverdue;

  /// No description provided for @vaccinationCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get vaccinationCompleted;

  /// No description provided for @vaccinationExtraDoses.
  ///
  /// In en, this message translates to:
  /// **'Extra Doses'**
  String get vaccinationExtraDoses;

  /// No description provided for @vaccinationRecords.
  ///
  /// In en, this message translates to:
  /// **'Vaccination Records'**
  String get vaccinationRecords;

  /// No description provided for @vaccinationOverdueRecords.
  ///
  /// In en, this message translates to:
  /// **'Overdue Records'**
  String get vaccinationOverdueRecords;

  /// No description provided for @vaccinationCompletedRecords.
  ///
  /// In en, this message translates to:
  /// **'Completed Records'**
  String get vaccinationCompletedRecords;

  /// No description provided for @vaccinationExtraDoseRecords.
  ///
  /// In en, this message translates to:
  /// **'Extra Dose Records'**
  String get vaccinationExtraDoseRecords;

  /// No description provided for @vaccinationRecordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} records'**
  String vaccinationRecordCount(int count);

  /// No description provided for @vaccinationAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Vaccination'**
  String get vaccinationAdd;

  /// No description provided for @vaccinationAddAnimalFirst.
  ///
  /// In en, this message translates to:
  /// **'Please add an animal before recording a vaccination.'**
  String get vaccinationAddAnimalFirst;

  /// No description provided for @vaccinationSaved.
  ///
  /// In en, this message translates to:
  /// **'Vaccination record saved successfully.'**
  String get vaccinationSaved;

  /// No description provided for @vaccinationSaveError.
  ///
  /// In en, this message translates to:
  /// **'Unable to save vaccination: {error}'**
  String vaccinationSaveError(Object error);

  /// No description provided for @vaccinationMarkCompletedQuestion.
  ///
  /// In en, this message translates to:
  /// **'Mark course as completed?'**
  String get vaccinationMarkCompletedQuestion;

  /// No description provided for @vaccinationMarkCompletedConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark {vaccine} for {tag} as completed? Only do this when the required course has actually been completed.'**
  String vaccinationMarkCompletedConfirm(Object vaccine, Object tag);

  /// No description provided for @vaccinationMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark completed'**
  String get vaccinationMarkCompleted;

  /// No description provided for @vaccinationCourseMarkedCompleted.
  ///
  /// In en, this message translates to:
  /// **'Vaccination course marked completed.'**
  String get vaccinationCourseMarkedCompleted;

  /// No description provided for @vaccinationDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete vaccination record?'**
  String get vaccinationDeleteQuestion;

  /// No description provided for @vaccinationDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'This record will be removed from your vaccination history.'**
  String get vaccinationDeleteConfirm;

  /// No description provided for @vaccinationDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get vaccinationDelete;

  /// No description provided for @vaccinationDeleted.
  ///
  /// In en, this message translates to:
  /// **'Vaccination record deleted.'**
  String get vaccinationDeleted;

  /// No description provided for @vaccinationCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get vaccinationCancel;

  /// No description provided for @vaccinationSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get vaccinationSave;

  /// No description provided for @vaccinationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get vaccinationNotSet;

  /// No description provided for @vaccinationNoNextDose.
  ///
  /// In en, this message translates to:
  /// **'No next dose'**
  String get vaccinationNoNextDose;

  /// No description provided for @vaccinationDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get vaccinationDueToday;

  /// No description provided for @vaccinationUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get vaccinationUpcoming;

  /// No description provided for @vaccinationExtraDose.
  ///
  /// In en, this message translates to:
  /// **'Extra dose'**
  String get vaccinationExtraDose;

  /// No description provided for @vaccinationGivenDate.
  ///
  /// In en, this message translates to:
  /// **'Given: {date}'**
  String vaccinationGivenDate(Object date);

  /// No description provided for @vaccinationNextDate.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String vaccinationNextDate(Object date);

  /// No description provided for @vaccinationGivenBy.
  ///
  /// In en, this message translates to:
  /// **'Given by: {name}'**
  String vaccinationGivenBy(Object name);

  /// No description provided for @vaccinationCourseCompleted.
  ///
  /// In en, this message translates to:
  /// **'Course completed'**
  String get vaccinationCourseCompleted;

  /// No description provided for @vaccinationLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading vaccination records...'**
  String get vaccinationLoading;

  /// No description provided for @vaccinationLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load vaccination records.'**
  String get vaccinationLoadError;

  /// No description provided for @vaccinationTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get vaccinationTryAgain;

  /// No description provided for @vaccinationRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get vaccinationRetry;

  /// No description provided for @vaccinationNoOverdue.
  ///
  /// In en, this message translates to:
  /// **'No overdue vaccinations for this selection.'**
  String get vaccinationNoOverdue;

  /// No description provided for @vaccinationNoCompleted.
  ///
  /// In en, this message translates to:
  /// **'No completed vaccinations for this selection.'**
  String get vaccinationNoCompleted;

  /// No description provided for @vaccinationNoExtraDoses.
  ///
  /// In en, this message translates to:
  /// **'No extra or booster doses for this selection.'**
  String get vaccinationNoExtraDoses;

  /// No description provided for @vaccinationEmpty.
  ///
  /// In en, this message translates to:
  /// **'Vaccination records will appear here.'**
  String get vaccinationEmpty;

  /// No description provided for @vaccinationShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all records'**
  String get vaccinationShowAll;

  /// No description provided for @vaccinationSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get vaccinationSelectDate;

  /// No description provided for @vaccinationSelectNextDoseDate.
  ///
  /// In en, this message translates to:
  /// **'Select next dose date'**
  String get vaccinationSelectNextDoseDate;

  /// No description provided for @vaccinationSelectDateGiven.
  ///
  /// In en, this message translates to:
  /// **'Select date given'**
  String get vaccinationSelectDateGiven;

  /// No description provided for @vaccinationVaccineDisease.
  ///
  /// In en, this message translates to:
  /// **'Vaccine / disease'**
  String get vaccinationVaccineDisease;

  /// No description provided for @vaccinationVetAdvice.
  ///
  /// In en, this message translates to:
  /// **'Confirm vaccine and timing with a vet.'**
  String get vaccinationVetAdvice;

  /// No description provided for @vaccinationSelectVaccine.
  ///
  /// In en, this message translates to:
  /// **'Select a vaccine'**
  String get vaccinationSelectVaccine;

  /// No description provided for @vaccinationSelectAnimal.
  ///
  /// In en, this message translates to:
  /// **'Select animal'**
  String get vaccinationSelectAnimal;

  /// No description provided for @vaccinationEnterVaccineName.
  ///
  /// In en, this message translates to:
  /// **'Enter vaccine name'**
  String get vaccinationEnterVaccineName;

  /// No description provided for @vaccinationVetRecommended.
  ///
  /// In en, this message translates to:
  /// **'As recommended by your veterinarian'**
  String get vaccinationVetRecommended;

  /// No description provided for @vaccinationEnterVaccineError.
  ///
  /// In en, this message translates to:
  /// **'Enter the vaccine name'**
  String get vaccinationEnterVaccineError;

  /// No description provided for @vaccinationDateGiven.
  ///
  /// In en, this message translates to:
  /// **'Date given'**
  String get vaccinationDateGiven;

  /// No description provided for @vaccinationNextDoseOptional.
  ///
  /// In en, this message translates to:
  /// **'Next dose (optional)'**
  String get vaccinationNextDoseOptional;

  /// No description provided for @vaccinationExtraBooster.
  ///
  /// In en, this message translates to:
  /// **'Extra / booster dose'**
  String get vaccinationExtraBooster;

  /// No description provided for @vaccinationGivenByOptional.
  ///
  /// In en, this message translates to:
  /// **'Given by (optional)'**
  String get vaccinationGivenByOptional;

  /// No description provided for @vaccinationDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is a record-keeping tool, not a diagnosis. Ask a veterinarian to confirm vaccine choice and timing.'**
  String get vaccinationDisclaimer;

  /// No description provided for @vaccinationNextDateError.
  ///
  /// In en, this message translates to:
  /// **'Next dose date cannot be before the date given.'**
  String get vaccinationNextDateError;

  /// No description provided for @vaccinationFormSelectAnimalError.
  ///
  /// In en, this message translates to:
  /// **'Select an animal'**
  String get vaccinationFormSelectAnimalError;

  /// No description provided for @vaccinationEmptyDueTitle.
  ///
  /// In en, this message translates to:
  /// **'No due or upcoming vaccines'**
  String get vaccinationEmptyDueTitle;

  /// No description provided for @vaccinationEmptyDueDescription.
  ///
  /// In en, this message translates to:
  /// **'Vaccines with a next due date will appear here.'**
  String get vaccinationEmptyDueDescription;

  /// No description provided for @vaccinationDueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep track of your animals’ next vaccinations.'**
  String get vaccinationDueSubtitle;

  /// No description provided for @vaccinationNextDoseLabel.
  ///
  /// In en, this message translates to:
  /// **'Next dose: {date}'**
  String vaccinationNextDoseLabel(Object date);

  /// No description provided for @vaccinationOverdueBy.
  ///
  /// In en, this message translates to:
  /// **'Overdue by {days} {unit}'**
  String vaccinationOverdueBy(int days, Object unit);

  /// No description provided for @vaccinationDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get vaccinationDueTomorrow;

  /// No description provided for @vaccinationDueInDays.
  ///
  /// In en, this message translates to:
  /// **'Due in {days} days'**
  String vaccinationDueInDays(int days);

  /// No description provided for @vaccinationDay.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get vaccinationDay;

  /// No description provided for @vaccinationDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get vaccinationDays;

  /// No description provided for @vaccinationAnimalTag.
  ///
  /// In en, this message translates to:
  /// **'Tag: {tag}'**
  String vaccinationAnimalTag(Object tag);

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @animalWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get animalWeight;

  /// No description provided for @animalWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Enter weight in kilograms'**
  String get animalWeightHint;

  /// No description provided for @invalidAnimalWeight.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight greater than 0 kg.'**
  String get invalidAnimalWeight;

  /// No description provided for @duplicateAnimalTag.
  ///
  /// In en, this message translates to:
  /// **'This animal tag already exists on your farm. Please enter a different tag.'**
  String get duplicateAnimalTag;

  /// No description provided for @animalSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the animal. Please try again.'**
  String get animalSaveFailed;

  /// No description provided for @photoSelectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to select the photo. Please try again.'**
  String get photoSelectionFailed;

  /// No description provided for @ecDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get ecDialogTitle;

  /// No description provided for @ecPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get ecPasswordLabel;

  /// No description provided for @ecCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get ecCancel;

  /// No description provided for @ecConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get ecConfirm;

  /// No description provided for @ecHelper.
  ///
  /// In en, this message translates to:
  /// **'A verification link will be sent to the new email.'**
  String get ecHelper;

  /// No description provided for @ecGoogle.
  ///
  /// In en, this message translates to:
  /// **'Your email comes from Google and cannot be changed here.'**
  String get ecGoogle;

  /// No description provided for @ecSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {email}. Open it to finish changing your email.'**
  String ecSent(String email);

  /// No description provided for @ecWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password.'**
  String get ecWrongPassword;

  /// No description provided for @ecInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already used by another account.'**
  String get ecInUse;

  /// No description provided for @ecInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get ecInvalid;

  /// No description provided for @gsTitle.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get gsTitle;

  /// No description provided for @gsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Finish these steps to set up your farm'**
  String get gsSubtitle;

  /// No description provided for @gsFarm.
  ///
  /// In en, this message translates to:
  /// **'Add your farm'**
  String get gsFarm;

  /// No description provided for @gsAnimal.
  ///
  /// In en, this message translates to:
  /// **'Add your first animal'**
  String get gsAnimal;

  /// No description provided for @gsFeed.
  ///
  /// In en, this message translates to:
  /// **'Add your feed'**
  String get gsFeed;

  /// No description provided for @gsVaccine.
  ///
  /// In en, this message translates to:
  /// **'Record a vaccination'**
  String get gsVaccine;

  /// No description provided for @lgTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get lgTitle;

  /// No description provided for @lgBody.
  ///
  /// In en, this message translates to:
  /// **'You will need to log in again.'**
  String get lgBody;

  /// No description provided for @dashOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not load your farm. Check your internet and try again.'**
  String get dashOffline;

  /// No description provided for @dashRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get dashRetry;

  /// No description provided for @locationGpsSaved.
  ///
  /// In en, this message translates to:
  /// **'GPS location saved'**
  String get locationGpsSaved;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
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
