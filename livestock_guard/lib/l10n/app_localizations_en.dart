// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LivestockGuard';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get loginSubtitle => 'Log in to manage your farm';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get login => 'Login';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get createNewAccount => 'Create new account';

  @override
  String get or => 'or';

  @override
  String get enterValidEmail => 'Enter a valid email';

  @override
  String get passwordMin => 'Password must be at least 6 characters';

  @override
  String get home => 'Home';

  @override
  String get animals => 'Animals';

  @override
  String get reminders => 'Reminders';

  @override
  String get schedule => 'Schedule';

  @override
  String get feed => 'Feed';

  @override
  String get profile => 'Profile';

  @override
  String get farm => 'Farm';

  @override
  String get location => 'Location';

  @override
  String get notSet => 'Not set';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get logout => 'Logout';

  @override
  String get createAccountTitle => 'Create account';

  @override
  String get registerSubtitle => 'Register to start protecting your livestock';

  @override
  String get fullName => 'Full name';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get enterName => 'Enter your name';

  @override
  String get passwordsMismatch => 'Passwords do not match';

  @override
  String get createAccount => 'Create account';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get enterValidPhone => 'Enter a valid phone number';

  @override
  String get verifyPhoneTitle => 'Verify your phone';

  @override
  String verifyPhoneSubtitle(String phone) {
    return 'We sent a 6-digit code to $phone';
  }

  @override
  String get verificationCode => 'Verification code';

  @override
  String get enterValidCode => 'Enter the 6-digit code';

  @override
  String get verifyContinue => 'Verify and continue';

  @override
  String get resendCode => 'Resend code';

  @override
  String get changeNumber => 'Change number';

  @override
  String get forgotSubtitle => 'Enter your email and we will send a reset link';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get firebaseNotConnected => 'Firebase not connected yet';

  @override
  String get farmSetupTitle => 'Set up your farm';

  @override
  String get farmSetupSubtitle =>
      'Tell us about your farm. You can edit this later.';

  @override
  String get farmName => 'Farm name';

  @override
  String get locationField => 'Location (city / village)';

  @override
  String get enterFarmName => 'Enter your farm name';

  @override
  String get enterLocation => 'Enter your location';

  @override
  String get addFarmPhoto => 'Add farm photo';

  @override
  String get useGps => 'Use my GPS location';

  @override
  String get saveFarm => 'Save farm';

  @override
  String get photoSoon => 'Photo upload coming soon';

  @override
  String get gpsSoon => 'GPS location coming soon';

  @override
  String get greeting => 'Assalam o Alaikum';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get needsAttention => 'Needs attention today';

  @override
  String get myAnimals => 'My animals';

  @override
  String get addAnimal => 'Add animal';

  @override
  String get vaccines => 'Vaccines';

  @override
  String get feedStock => 'Feed stock';

  @override
  String get health => 'Health';

  @override
  String get vaccinesDue => 'Vaccines due';

  @override
  String get lowFeed => 'Low feed';

  @override
  String get overdue => 'Overdue';

  @override
  String get lowStock => 'Low stock';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String soonMessage(String name) {
    return '$name is coming soon';
  }

  @override
  String get notifications => 'Notifications';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get locationNotSet => 'Location not set';

  @override
  String get sampleVaccineTitle => 'Cow #12 - FMD vaccine';

  @override
  String get sampleVaccineSub => 'Overdue by 3 days';

  @override
  String get sampleFeedTitle => 'Wheat bran stock';

  @override
  String get sampleFeedSub => 'Only 2 bags left';

  @override
  String get splashTagline => 'Healthy animals. Prosperous farmers.';

  @override
  String get authWrongCredentials => 'Wrong email or password';

  @override
  String get authInvalidEmail => 'This email is not valid';

  @override
  String get authEmailInUse => 'An account with this email already exists';

  @override
  String get authWeakPassword => 'Password must be at least 6 characters';

  @override
  String get authNoInternet => 'No internet connection';

  @override
  String get authTooManyTries => 'Too many tries. Please wait and try again';

  @override
  String get authGenericError => 'Something went wrong. Please try again';

  @override
  String get farmerDefault => 'Farmer';

  @override
  String get myFarmDefault => 'My Farm';

  @override
  String get farmProfile => 'Farm profile';

  @override
  String get editFarm => 'Edit farm';

  @override
  String get farmType => 'Farm type';

  @override
  String get selectFarmType => 'Select your farm type';

  @override
  String get farmTypeDairy => 'Dairy';

  @override
  String get farmTypeBeef => 'Beef';

  @override
  String get farmTypePoultry => 'Poultry';

  @override
  String get farmTypeMixed => 'Mixed';

  @override
  String get farmTypeOther => 'Other';

  @override
  String get farmSize => 'Farm size in acres (optional)';

  @override
  String get enterValidSize => 'Enter a valid size';

  @override
  String farmSizeValue(String size) {
    return '$size acres';
  }

  @override
  String get changePhoto => 'Change photo';

  @override
  String get photoGallery => 'Choose from gallery';

  @override
  String get photoCamera => 'Take a photo';

  @override
  String get photoTooLarge =>
      'This photo is too large. Please choose a smaller one';

  @override
  String get gpsFound => 'Location found';

  @override
  String get gpsDenied => 'Location permission was denied';

  @override
  String get gpsOff => 'Could not get your location. Turn on GPS and try again';

  @override
  String get owner => 'Owner';

  @override
  String get createdOn => 'Created on';

  @override
  String get noFarmYet => 'No farm yet';

  @override
  String get noFarmSub => 'Add your farm to get started';

  @override
  String get addYourFarm => 'Add your farm';

  @override
  String get preferences => 'Preferences';

  @override
  String get checkEmailTitle => 'Check your email';

  @override
  String checkEmailBody(String email) {
    return 'We sent a password reset link to $email. Open it to choose a new password.';
  }

  @override
  String get backToLogin => 'Back to login';

  @override
  String get sendAgain => 'Send again';

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String verifyEmailBody(String email) {
    return 'We sent a link to $email. Open it to verify your account.';
  }

  @override
  String get resendEmail => 'Resend email';

  @override
  String get iHaveVerified => 'I have verified';

  @override
  String get verificationSent => 'Verification email sent';

  @override
  String get emailVerified => 'Email verified. Thank you!';

  @override
  String get notVerifiedYet =>
      'Not verified yet. Open the link in your email first.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get profileEditSubtitle => 'Update your name and phone number';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get profileSaved => 'Profile updated';

  @override
  String get emailReadOnly => 'Email is your login and cannot be changed here';
}
