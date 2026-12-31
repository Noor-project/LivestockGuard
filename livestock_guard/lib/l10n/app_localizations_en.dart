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
  String get myAnimals => 'My Animals';

  @override
  String get addAnimal => 'Add Animal';

  @override
  String get vaccines => 'Vaccines';

  @override
  String get feedStock => 'Feed stock';

  @override
  String get health => 'Health';

  @override
  String get vaccinesDue => 'Vaccines due';

  @override
  String get lowFeed => 'Feed alerts';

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

  @override
  String get animalDetails => 'Animal Details';

  @override
  String get animalName => 'Animal Name';

  @override
  String get tagNumber => 'Tag Number';

  @override
  String get tagLabel => 'Tag';

  @override
  String get species => 'Species';

  @override
  String get animalType => 'Animal Type';

  @override
  String get cattle => 'Cattle';

  @override
  String get buffaloes => 'Buffaloes';

  @override
  String get goats => 'Goats';

  @override
  String get breed => 'Breed';

  @override
  String get sex => 'Sex';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get dateOfBirth => 'Date of Birth';

  @override
  String get age => 'Age';

  @override
  String get notProvided => 'Not provided';

  @override
  String get invalidDate => 'Invalid date';

  @override
  String get lessThanOneMonth => 'Less than 1 month';

  @override
  String get month => 'month';

  @override
  String get months => 'months';

  @override
  String get year => 'year';

  @override
  String get years => 'years';

  @override
  String get deleteAnimalQuestion => 'Delete Animal?';

  @override
  String deleteAnimalPrompt(String name) {
    return 'Are you sure you want to delete $name from your animal records?';
  }

  @override
  String get searchAnimals => 'Search animals';

  @override
  String get allAnimals => 'All';

  @override
  String get noAnimalsYet => 'No animals added yet';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAnimal => 'Delete Animal';

  @override
  String get deleteAnimalConfirmation =>
      'Are you sure you want to delete this animal?';

  @override
  String get animalAdded => 'Animal added successfully';

  @override
  String get animalUpdated => 'Animal updated successfully';

  @override
  String get animalDeleted => 'Animal deleted successfully';

  @override
  String get requiredField => 'This field is required';

  @override
  String get manageLivestock => 'Manage your livestock with ease';

  @override
  String animalsOnFarm(int count) {
    return '$count animals on your farm';
  }

  @override
  String animalOnFarm(int count) {
    return '$count animal on your farm';
  }

  @override
  String get searchNameOrTag => 'Search name or tag number...';

  @override
  String get yourAnimals => 'Your Animals';

  @override
  String get found => 'found';

  @override
  String get allCategories => 'All animals';

  @override
  String get noAnimalsFound => 'No animals found';

  @override
  String get tryAnotherSearch => 'Try another name, tag number, or category.';

  @override
  String get addFirstAnimalDescription =>
      'Add your first animal to start managing its health, vaccinations and more.';

  @override
  String tagWithNumber(String tag) {
    return 'Tag $tag';
  }

  @override
  String get animalInformation => 'Animal Information';

  @override
  String get addAnimalDescription => 'Enter the details of your new animal.';

  @override
  String get addPhoto => 'Add Photo';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String unableToSelectPhoto(String error) {
    return 'Unable to select photo: $error';
  }

  @override
  String get selectDateOfBirth => 'Select date of birth';

  @override
  String get selectAnimalType => 'Select animal type';

  @override
  String get selectSex => 'Select sex';

  @override
  String get enterAnimalName => 'Enter animal name';

  @override
  String get animalNameHint => 'e.g. Bella';

  @override
  String get tagNumberHint => 'e.g. COW-001';

  @override
  String get enterIdentificationNumber => 'Enter an identification number';

  @override
  String get chooseDateOfBirth => 'Choose date of birth';

  @override
  String get enterBreed => 'Enter breed';

  @override
  String get selectAnimalTypeAndSex => 'Please select animal type and sex.';

  @override
  String get saving => 'Saving...';

  @override
  String get saveAnimal => 'Save Animal';

  @override
  String get vaccinesDueTitle => 'Vaccines Due';

  @override
  String get vaccinationSubtitle => 'Keep your animals protected';

  @override
  String get vaccinationViewStatusFor => 'View vaccination status for';

  @override
  String get vaccinationAllAnimals => 'All animals';

  @override
  String get vaccinationOverdue => 'Overdue';

  @override
  String get vaccinationCompleted => 'Completed';

  @override
  String get vaccinationExtraDoses => 'Extra Doses';

  @override
  String get vaccinationRecords => 'Vaccination Records';

  @override
  String get vaccinationOverdueRecords => 'Overdue Records';

  @override
  String get vaccinationCompletedRecords => 'Completed Records';

  @override
  String get vaccinationExtraDoseRecords => 'Extra Dose Records';

  @override
  String vaccinationRecordCount(int count) {
    return '$count records';
  }

  @override
  String get vaccinationAdd => 'Add Vaccination';

  @override
  String get vaccinationAddAnimalFirst =>
      'Please add an animal before recording a vaccination.';

  @override
  String get vaccinationSaved => 'Vaccination record saved successfully.';

  @override
  String vaccinationSaveError(Object error) {
    return 'Unable to save vaccination: $error';
  }

  @override
  String get vaccinationMarkCompletedQuestion => 'Mark course as completed?';

  @override
  String vaccinationMarkCompletedConfirm(Object vaccine, Object tag) {
    return 'Mark $vaccine for $tag as completed? Only do this when the required course has actually been completed.';
  }

  @override
  String get vaccinationMarkCompleted => 'Mark completed';

  @override
  String get vaccinationCourseMarkedCompleted =>
      'Vaccination course marked completed.';

  @override
  String get vaccinationDeleteQuestion => 'Delete vaccination record?';

  @override
  String get vaccinationDeleteConfirm =>
      'This record will be removed from your vaccination history.';

  @override
  String get vaccinationDelete => 'Delete';

  @override
  String get vaccinationDeleted => 'Vaccination record deleted.';

  @override
  String get vaccinationCancel => 'Cancel';

  @override
  String get vaccinationSave => 'Save';

  @override
  String get vaccinationNotSet => 'Not set';

  @override
  String get vaccinationNoNextDose => 'No next dose';

  @override
  String get vaccinationDueToday => 'Due today';

  @override
  String get vaccinationUpcoming => 'Upcoming';

  @override
  String get vaccinationExtraDose => 'Extra dose';

  @override
  String vaccinationGivenDate(Object date) {
    return 'Given: $date';
  }

  @override
  String vaccinationNextDate(Object date) {
    return 'Next: $date';
  }

  @override
  String vaccinationGivenBy(Object name) {
    return 'Given by: $name';
  }

  @override
  String get vaccinationCourseCompleted => 'Course completed';

  @override
  String get vaccinationLoading => 'Loading vaccination records...';

  @override
  String get vaccinationLoadError => 'Could not load vaccination records.';

  @override
  String get vaccinationTryAgain => 'Please try again.';

  @override
  String get vaccinationRetry => 'Retry';

  @override
  String get vaccinationNoOverdue =>
      'No overdue vaccinations for this selection.';

  @override
  String get vaccinationNoCompleted =>
      'No completed vaccinations for this selection.';

  @override
  String get vaccinationNoExtraDoses =>
      'No extra or booster doses for this selection.';

  @override
  String get vaccinationEmpty => 'Vaccination records will appear here.';

  @override
  String get vaccinationShowAll => 'Show all records';

  @override
  String get vaccinationSelectDate => 'Select date';

  @override
  String get vaccinationSelectNextDoseDate => 'Select next dose date';

  @override
  String get vaccinationSelectDateGiven => 'Select date given';

  @override
  String get vaccinationVaccineDisease => 'Vaccine / disease';

  @override
  String get vaccinationVetAdvice => 'Confirm vaccine and timing with a vet.';

  @override
  String get vaccinationSelectVaccine => 'Select a vaccine';

  @override
  String get vaccinationSelectAnimal => 'Select animal';

  @override
  String get vaccinationEnterVaccineName => 'Enter vaccine name';

  @override
  String get vaccinationVetRecommended => 'As recommended by your veterinarian';

  @override
  String get vaccinationEnterVaccineError => 'Enter the vaccine name';

  @override
  String get vaccinationDateGiven => 'Date given';

  @override
  String get vaccinationNextDoseOptional => 'Next dose (optional)';

  @override
  String get vaccinationExtraBooster => 'Extra / booster dose';

  @override
  String get vaccinationGivenByOptional => 'Given by (optional)';

  @override
  String get vaccinationDisclaimer =>
      'This is a record-keeping tool, not a diagnosis. Ask a veterinarian to confirm vaccine choice and timing.';

  @override
  String get vaccinationNextDateError =>
      'Next dose date cannot be before the date given.';

  @override
  String get vaccinationFormSelectAnimalError => 'Select an animal';

  @override
  String get vaccinationEmptyDueTitle => 'No due or upcoming vaccines';

  @override
  String get vaccinationEmptyDueDescription =>
      'Vaccines with a next due date will appear here.';

  @override
  String get vaccinationDueSubtitle =>
      'Keep track of your animals’ next vaccinations.';

  @override
  String vaccinationNextDoseLabel(Object date) {
    return 'Next dose: $date';
  }

  @override
  String vaccinationOverdueBy(int days, Object unit) {
    return 'Overdue by $days $unit';
  }

  @override
  String get vaccinationDueTomorrow => 'Due tomorrow';

  @override
  String vaccinationDueInDays(int days) {
    return 'Due in $days days';
  }

  @override
  String get vaccinationDay => 'day';

  @override
  String get vaccinationDays => 'days';

  @override
  String vaccinationAnimalTag(Object tag) {
    return 'Tag: $tag';
  }

  @override
  String get optional => 'Optional';

  @override
  String get animalWeight => 'Weight';

  @override
  String get animalWeightHint => 'Enter weight in kilograms';

  @override
  String get invalidAnimalWeight => 'Enter a weight greater than 0 kg.';

  @override
  String get duplicateAnimalTag =>
      'This animal tag already exists on your farm. Please enter a different tag.';

  @override
  String get animalSaveFailed => 'Could not save the animal. Please try again.';

  @override
  String get photoSelectionFailed =>
      'Unable to select the photo. Please try again.';

  @override
  String get ecDialogTitle => 'Confirm your password';

  @override
  String get ecPasswordLabel => 'Password';

  @override
  String get ecCancel => 'Cancel';

  @override
  String get ecConfirm => 'Confirm';

  @override
  String get ecHelper => 'A verification link will be sent to the new email.';

  @override
  String get ecGoogle =>
      'Your email comes from Google and cannot be changed here.';

  @override
  String ecSent(String email) {
    return 'We sent a link to $email. Open it to finish changing your email.';
  }

  @override
  String get ecWrongPassword => 'Wrong password.';

  @override
  String get ecInUse => 'This email is already used by another account.';

  @override
  String get ecInvalid => 'Enter a valid email address.';

  @override
  String get gsTitle => 'Getting started';

  @override
  String get gsSubtitle => 'Finish these steps to set up your farm';

  @override
  String get gsFarm => 'Add your farm';

  @override
  String get gsAnimal => 'Add your first animal';

  @override
  String get gsFeed => 'Add your feed';

  @override
  String get gsVaccine => 'Record a vaccination';

  @override
  String get lgTitle => 'Log out?';

  @override
  String get lgBody => 'You will need to log in again.';

  @override
  String get dashOffline =>
      'Could not load your farm. Check your internet and try again.';

  @override
  String get dashRetry => 'Retry';

  @override
  String get locationGpsSaved => 'GPS location saved';
}
