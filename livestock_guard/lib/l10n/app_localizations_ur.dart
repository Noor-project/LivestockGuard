// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'لائیو اسٹاک گارڈ';

  @override
  String get welcomeBack => 'خوش آمدید';

  @override
  String get loginSubtitle => 'اپنے فارم کا نظم کرنے کے لیے لاگ اِن کریں';

  @override
  String get email => 'ای میل';

  @override
  String get password => 'پاس ورڈ';

  @override
  String get login => 'لاگ اِن';

  @override
  String get forgotPassword => 'پاس ورڈ بھول گئے؟';

  @override
  String get createNewAccount => 'نیا اکاؤنٹ بنائیں';

  @override
  String get or => 'یا';

  @override
  String get enterValidEmail => 'درست ای میل درج کریں';

  @override
  String get passwordMin => 'پاس ورڈ کم از کم 6 حروف کا ہونا چاہیے';

  @override
  String get home => 'ہوم';

  @override
  String get animals => 'جانور';

  @override
  String get reminders => 'یاد دہانیاں';

  @override
  String get schedule => 'شیڈول';

  @override
  String get feed => 'چارہ';

  @override
  String get profile => 'پروفائل';

  @override
  String get farm => 'فارم';

  @override
  String get location => 'مقام';

  @override
  String get notSet => 'مقرر نہیں';

  @override
  String get settings => 'سیٹنگز';

  @override
  String get language => 'زبان';

  @override
  String get logout => 'لاگ آؤٹ';

  @override
  String get createAccountTitle => 'اکاؤنٹ بنائیں';

  @override
  String get registerSubtitle =>
      'اپنے مویشیوں کی حفاظت شروع کرنے کے لیے رجسٹر کریں';

  @override
  String get fullName => 'پورا نام';

  @override
  String get confirmPassword => 'پاس ورڈ کی تصدیق کریں';

  @override
  String get enterName => 'اپنا نام درج کریں';

  @override
  String get passwordsMismatch => 'پاس ورڈ میل نہیں کھاتے';

  @override
  String get createAccount => 'اکاؤنٹ بنائیں';

  @override
  String get alreadyHaveAccount => 'پہلے سے اکاؤنٹ ہے؟';

  @override
  String get phoneNumber => 'فون نمبر';

  @override
  String get enterValidPhone => 'درست فون نمبر درج کریں';

  @override
  String get verifyPhoneTitle => 'اپنے فون کی تصدیق کریں';

  @override
  String verifyPhoneSubtitle(String phone) {
    return 'ہم نے $phone پر 6 ہندسوں کا کوڈ بھیجا ہے';
  }

  @override
  String get verificationCode => 'تصدیقی کوڈ';

  @override
  String get enterValidCode => '6 ہندسوں کا کوڈ درج کریں';

  @override
  String get verifyContinue => 'تصدیق کریں اور جاری رکھیں';

  @override
  String get resendCode => 'کوڈ دوبارہ بھیجیں';

  @override
  String get changeNumber => 'نمبر تبدیل کریں';

  @override
  String get forgotSubtitle =>
      'اپنی ای میل درج کریں، ہم ری سیٹ لنک بھیج دیں گے';

  @override
  String get sendResetLink => 'ری سیٹ لنک بھیجیں';

  @override
  String get firebaseNotConnected => 'فائر بیس ابھی منسلک نہیں ہے';

  @override
  String get farmSetupTitle => 'اپنا فارم ترتیب دیں';

  @override
  String get farmSetupSubtitle =>
      'ہمیں اپنے فارم کے بارے میں بتائیں۔ آپ اسے بعد میں تبدیل کر سکتے ہیں۔';

  @override
  String get farmName => 'فارم کا نام';

  @override
  String get locationField => 'مقام (شہر / گاؤں)';

  @override
  String get enterFarmName => 'اپنے فارم کا نام درج کریں';

  @override
  String get enterLocation => 'اپنا مقام درج کریں';

  @override
  String get addFarmPhoto => 'فارم کی تصویر شامل کریں';

  @override
  String get useGps => 'میری جی پی ایس لوکیشن استعمال کریں';

  @override
  String get saveFarm => 'فارم محفوظ کریں';

  @override
  String get photoSoon => 'تصویر اپ لوڈ جلد آ رہی ہے';

  @override
  String get gpsSoon => 'جی پی ایس لوکیشن جلد آ رہی ہے';

  @override
  String get greeting => 'السلام علیکم';

  @override
  String get quickActions => 'فوری اقدامات';

  @override
  String get needsAttention => 'آج توجہ درکار ہے';

  @override
  String get myAnimals => 'میرے جانور';

  @override
  String get addAnimal => 'جانور شامل کریں';

  @override
  String get vaccines => 'ویکسین';

  @override
  String get feedStock => 'چارے کا ذخیرہ';

  @override
  String get health => 'صحت';

  @override
  String get vaccinesDue => 'ویکسین باقی';

  @override
  String get lowFeed => 'چارہ کم';

  @override
  String get overdue => 'تاخیر';

  @override
  String get lowStock => 'ذخیرہ کم';

  @override
  String get comingSoon => 'جلد آ رہا ہے';

  @override
  String soonMessage(String name) {
    return '$name جلد آ رہا ہے';
  }

  @override
  String get notifications => 'اطلاعات';

  @override
  String get darkMode => 'ڈارک موڈ';

  @override
  String get locationNotSet => 'مقام مقرر نہیں';

  @override
  String get sampleVaccineTitle => 'گائے #12 - منہ کھر ویکسین';

  @override
  String get sampleVaccineSub => '3 دن کی تاخیر';

  @override
  String get sampleFeedTitle => 'گندم کا چوکر';

  @override
  String get sampleFeedSub => 'صرف 2 بوریاں باقی';

  @override
  String get splashTagline => 'صحت مند جانور، خوشحال کسان';

  @override
  String get authWrongCredentials => 'ای میل یا پاس ورڈ غلط ہے';

  @override
  String get authInvalidEmail => 'ای میل درست نہیں ہے';

  @override
  String get authEmailInUse => 'اس ای میل سے اکاؤنٹ پہلے سے موجود ہے';

  @override
  String get authWeakPassword => 'پاس ورڈ کم از کم 6 حروف کا ہونا چاہیے';

  @override
  String get authNoInternet => 'انٹرنیٹ کنکشن نہیں ہے';

  @override
  String get authTooManyTries =>
      'بہت زیادہ کوششیں۔ کچھ دیر بعد دوبارہ کوشش کریں';

  @override
  String get authGenericError => 'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں';

  @override
  String get farmerDefault => 'کسان';

  @override
  String get myFarmDefault => 'میرا فارم';

  @override
  String get farmProfile => 'فارم پروفائل';

  @override
  String get editFarm => 'فارم میں ترمیم کریں';

  @override
  String get farmType => 'فارم کی قسم';

  @override
  String get selectFarmType => 'اپنے فارم کی قسم منتخب کریں';

  @override
  String get farmTypeDairy => 'ڈیری';

  @override
  String get farmTypeBeef => 'گوشت';

  @override
  String get farmTypePoultry => 'پولٹری';

  @override
  String get farmTypeMixed => 'مخلوط';

  @override
  String get farmTypeOther => 'دیگر';

  @override
  String get farmSize => 'فارم کا رقبہ ایکڑ میں (اختیاری)';

  @override
  String get enterValidSize => 'درست رقبہ درج کریں';

  @override
  String farmSizeValue(String size) {
    return '$size ایکڑ';
  }

  @override
  String get changePhoto => 'تصویر تبدیل کریں';

  @override
  String get photoGallery => 'گیلری سے منتخب کریں';

  @override
  String get photoCamera => 'تصویر کھینچیں';

  @override
  String get photoTooLarge => 'یہ تصویر بہت بڑی ہے۔ چھوٹی تصویر منتخب کریں';

  @override
  String get gpsFound => 'مقام مل گیا';

  @override
  String get gpsDenied => 'مقام کی اجازت نہیں دی گئی';

  @override
  String get gpsOff =>
      'آپ کا مقام نہیں مل سکا۔ جی پی ایس آن کریں اور دوبارہ کوشش کریں';

  @override
  String get owner => 'مالک';

  @override
  String get createdOn => 'بنانے کی تاریخ';

  @override
  String get noFarmYet => 'ابھی کوئی فارم نہیں';

  @override
  String get noFarmSub => 'شروع کرنے کے لیے اپنا فارم شامل کریں';

  @override
  String get addYourFarm => 'اپنا فارم شامل کریں';

  @override
  String get preferences => 'ترجیحات';

  @override
  String get checkEmailTitle => 'اپنی ای میل چیک کریں';

  @override
  String checkEmailBody(String email) {
    return 'ہم نے $email پر پاس ورڈ ری سیٹ لنک بھیجا ہے۔ نیا پاس ورڈ منتخب کرنے کے لیے اسے کھولیں۔';
  }

  @override
  String get backToLogin => 'لاگ اِن پر واپس جائیں';

  @override
  String get sendAgain => 'دوبارہ بھیجیں';

  @override
  String get verifyEmailTitle => 'اپنی ای میل کی تصدیق کریں';

  @override
  String verifyEmailBody(String email) {
    return 'ہم نے $email پر ایک لنک بھیجا ہے۔ اپنے اکاؤنٹ کی تصدیق کے لیے اسے کھولیں۔';
  }

  @override
  String get resendEmail => 'ای میل دوبارہ بھیجیں';

  @override
  String get iHaveVerified => 'میں نے تصدیق کر لی';

  @override
  String get verificationSent => 'تصدیقی ای میل بھیج دی گئی';

  @override
  String get emailVerified => 'ای میل کی تصدیق ہو گئی۔ شکریہ!';

  @override
  String get notVerifiedYet =>
      'ابھی تصدیق نہیں ہوئی۔ پہلے اپنی ای میل میں لنک کھولیں۔';

  @override
  String get continueWithGoogle => 'گوگل کے ساتھ جاری رکھیں';

  @override
  String get editProfile => 'پروفائل میں ترمیم کریں';

  @override
  String get profileEditSubtitle => 'اپنا نام اور فون نمبر اپ ڈیٹ کریں';

  @override
  String get saveChanges => 'تبدیلیاں محفوظ کریں';

  @override
  String get profileSaved => 'پروفائل اپ ڈیٹ ہو گئی';

  @override
  String get emailReadOnly =>
      'ای میل آپ کا لاگ اِن ہے، یہاں تبدیل نہیں ہو سکتی';

  @override
  String get animalDetails => 'جانور کی تفصیلات';

  @override
  String get animalName => 'جانور کا نام';

  @override
  String get tagNumber => 'ٹیگ نمبر';

  @override
  String get tagLabel => 'ٹیگ نمبر';

  @override
  String get species => 'جانور کی قسم';

  @override
  String get animalType => 'جانور کی قسم';

  @override
  String get cattle => 'گائے';

  @override
  String get buffaloes => 'بھینسیں';

  @override
  String get goats => 'بکریاں';

  @override
  String get breed => 'نسل';

  @override
  String get sex => 'جنس';

  @override
  String get male => 'نر';

  @override
  String get female => 'مادہ';

  @override
  String get dateOfBirth => 'تاریخ پیدائش';

  @override
  String get age => 'عمر';

  @override
  String get notProvided => 'درج نہیں کیا گیا';

  @override
  String get invalidDate => 'غلط تاریخ';

  @override
  String get lessThanOneMonth => 'ایک ماہ سے کم';

  @override
  String get month => 'مہینہ';

  @override
  String get months => 'مہینے';

  @override
  String get year => 'سال';

  @override
  String get years => 'سال';

  @override
  String get deleteAnimalQuestion => 'کیا جانور کو حذف کرنا ہے؟';

  @override
  String deleteAnimalPrompt(String name) {
    return 'کیا آپ واقعی $name کو اپنے جانوروں کے ریکارڈ سے حذف کرنا چاہتے ہیں؟';
  }

  @override
  String get searchAnimals => 'جانور تلاش کریں';

  @override
  String get allAnimals => 'تمام';

  @override
  String get noAnimalsYet => 'ابھی کوئی جانور شامل نہیں کیا گیا';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get edit => 'ترمیم کریں';

  @override
  String get delete => 'حذف کریں';

  @override
  String get deleteAnimal => 'جانور حذف کریں';

  @override
  String get deleteAnimalConfirmation =>
      'کیا آپ واقعی اس جانور کو حذف کرنا چاہتے ہیں؟';

  @override
  String get animalAdded => 'جانور کامیابی سے شامل ہو گیا';

  @override
  String get animalUpdated => 'جانور کی معلومات کامیابی سے تبدیل ہو گئیں';

  @override
  String get animalDeleted => 'جانور کامیابی سے حذف ہو گیا';

  @override
  String get requiredField => 'یہ خانہ پُر کرنا ضروری ہے';

  @override
  String get manageLivestock => 'اپنے مویشیوں کا آسانی سے انتظام کریں';

  @override
  String animalsOnFarm(int count) {
    return 'آپ کے فارم میں $count جانور ہیں';
  }

  @override
  String animalOnFarm(int count) {
    return 'آپ کے فارم میں $count جانور ہے';
  }

  @override
  String get searchNameOrTag => 'نام یا ٹیگ نمبر تلاش کریں...';

  @override
  String get yourAnimals => 'آپ کے جانور';

  @override
  String get found => 'ملے';

  @override
  String get allCategories => 'تمام جانور';

  @override
  String get noAnimalsFound => 'کوئی جانور نہیں ملا';

  @override
  String get tryAnotherSearch => 'کوئی دوسرا نام، ٹیگ نمبر یا قسم تلاش کریں۔';

  @override
  String get addFirstAnimalDescription =>
      'اپنے جانور کی صحت، ویکسین اور دیگر معلومات کا انتظام شروع کرنے کے لیے پہلا جانور شامل کریں۔';

  @override
  String tagWithNumber(String tag) {
    return 'ٹیگ $tag';
  }

  @override
  String get animalInformation => 'جانور کی معلومات';

  @override
  String get addAnimalDescription => 'اپنے نئے جانور کی تفصیلات درج کریں۔';

  @override
  String get addPhoto => 'تصویر شامل کریں';

  @override
  String get takePhoto => 'تصویر لیں';

  @override
  String get chooseFromGallery => 'گیلری سے تصویر منتخب کریں';

  @override
  String get removePhoto => 'تصویر ہٹائیں';

  @override
  String unableToSelectPhoto(String error) {
    return 'تصویر منتخب نہیں ہو سکی: $error';
  }

  @override
  String get selectDateOfBirth => 'تاریخِ پیدائش منتخب کریں';

  @override
  String get selectAnimalType => 'جانور کی قسم منتخب کریں';

  @override
  String get selectSex => 'جنس منتخب کریں';

  @override
  String get enterAnimalName => 'جانور کا نام درج کریں';

  @override
  String get animalNameHint => 'مثلاً بیلا';

  @override
  String get tagNumberHint => 'مثلاً COW-001';

  @override
  String get enterIdentificationNumber => 'شناختی نمبر درج کریں';

  @override
  String get chooseDateOfBirth => 'تاریخِ پیدائش منتخب کریں';

  @override
  String get enterBreed => 'نسل درج کریں';

  @override
  String get selectAnimalTypeAndSex =>
      'براہِ کرم جانور کی قسم اور جنس منتخب کریں۔';

  @override
  String get saving => 'محفوظ کیا جا رہا ہے...';

  @override
  String get saveAnimal => 'جانور محفوظ کریں';

  @override
  String get vaccinesDueTitle => 'واجب الادا ویکسینیشن';

  @override
  String get vaccinationSubtitle => 'اپنے جانوروں کو بیماریوں سے محفوظ رکھیں';

  @override
  String get vaccinationViewStatusFor => 'ویکسینیشن کی صورتحال دیکھیں';

  @override
  String get vaccinationAllAnimals => 'تمام جانور';

  @override
  String get vaccinationOverdue => 'مدت گزر چکی';

  @override
  String get vaccinationCompleted => 'مکمل';

  @override
  String get vaccinationExtraDoses => 'اضافی خوراکیں';

  @override
  String get vaccinationRecords => 'ویکسینیشن کا ریکارڈ';

  @override
  String get vaccinationOverdueRecords => 'مدت گزرنے والی ویکسینیشن';

  @override
  String get vaccinationCompletedRecords => 'مکمل ویکسینیشن کا ریکارڈ';

  @override
  String get vaccinationExtraDoseRecords => 'اضافی خوراکوں کا ریکارڈ';

  @override
  String vaccinationRecordCount(int count) {
    return '$count ریکارڈ';
  }

  @override
  String get vaccinationAdd => 'ویکسینیشن شامل کریں';

  @override
  String get vaccinationAddAnimalFirst =>
      'ویکسینیشن کا ریکارڈ بنانے سے پہلے جانور شامل کریں۔';

  @override
  String get vaccinationSaved => 'ویکسینیشن کا ریکارڈ کامیابی سے محفوظ ہو گیا۔';

  @override
  String vaccinationSaveError(Object error) {
    return 'ویکسینیشن محفوظ نہیں ہو سکی: $error';
  }

  @override
  String get vaccinationMarkCompletedQuestion =>
      'کیا ویکسینیشن کا کورس مکمل نشان زد کرنا ہے؟';

  @override
  String vaccinationMarkCompletedConfirm(Object vaccine, Object tag) {
    return '$tag والے جانور کی $vaccine ویکسینیشن مکمل نشان زد کریں؟ صرف اس وقت کریں جب کورس واقعی مکمل ہو چکا ہو۔';
  }

  @override
  String get vaccinationMarkCompleted => 'مکمل نشان زد کریں';

  @override
  String get vaccinationCourseMarkedCompleted =>
      'ویکسینیشن کا کورس مکمل نشان زد کر دیا گیا۔';

  @override
  String get vaccinationDeleteQuestion => 'ویکسینیشن کا ریکارڈ حذف کریں؟';

  @override
  String get vaccinationDeleteConfirm =>
      'یہ ریکارڈ ویکسینیشن کی تاریخ سے حذف ہو جائے گا۔';

  @override
  String get vaccinationDelete => 'حذف کریں';

  @override
  String get vaccinationDeleted => 'ویکسینیشن کا ریکارڈ حذف کر دیا گیا۔';

  @override
  String get vaccinationCancel => 'منسوخ کریں';

  @override
  String get vaccinationSave => 'محفوظ کریں';

  @override
  String get vaccinationNotSet => 'درج نہیں';

  @override
  String get vaccinationNoNextDose => 'اگلی خوراک درج نہیں';

  @override
  String get vaccinationDueToday => 'آج ویکسین لگنی ہے';

  @override
  String get vaccinationUpcoming => 'آنے والی ویکسینیشن';

  @override
  String get vaccinationExtraDose => 'اضافی خوراک';

  @override
  String vaccinationGivenDate(Object date) {
    return 'لگانے کی تاریخ: $date';
  }

  @override
  String vaccinationNextDate(Object date) {
    return 'اگلی خوراک: $date';
  }

  @override
  String vaccinationGivenBy(Object name) {
    return 'ویکسین لگانے والا: $name';
  }

  @override
  String get vaccinationCourseCompleted => 'کورس مکمل';

  @override
  String get vaccinationLoading => 'ویکسینیشن کا ریکارڈ لوڈ ہو رہا ہے...';

  @override
  String get vaccinationLoadError => 'ویکسینیشن کا ریکارڈ لوڈ نہیں ہو سکا۔';

  @override
  String get vaccinationTryAgain => 'براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get vaccinationRetry => 'دوبارہ کوشش کریں';

  @override
  String get vaccinationNoOverdue =>
      'منتخب جانوروں کے لیے مدت گزری ہوئی ویکسینیشن موجود نہیں۔';

  @override
  String get vaccinationNoCompleted =>
      'منتخب جانوروں کے لیے مکمل ویکسینیشن موجود نہیں۔';

  @override
  String get vaccinationNoExtraDoses =>
      'منتخب جانوروں کے لیے اضافی یا بوسٹر خوراک موجود نہیں۔';

  @override
  String get vaccinationEmpty => 'ویکسینیشن کا ریکارڈ یہاں دکھائی دے گا۔';

  @override
  String get vaccinationShowAll => 'تمام ریکارڈ دکھائیں';

  @override
  String get vaccinationSelectDate => 'تاریخ منتخب کریں';

  @override
  String get vaccinationSelectNextDoseDate => 'اگلی خوراک کی تاریخ منتخب کریں';

  @override
  String get vaccinationSelectDateGiven => 'ویکسین لگانے کی تاریخ منتخب کریں';

  @override
  String get vaccinationVaccineDisease => 'ویکسین / بیماری';

  @override
  String get vaccinationVetAdvice =>
      'ویکسین اور وقت کی تصدیق ویٹرنری ڈاکٹر سے کریں۔';

  @override
  String get vaccinationSelectVaccine => 'ویکسین منتخب کریں';

  @override
  String get vaccinationSelectAnimal => 'جانور منتخب کریں';

  @override
  String get vaccinationEnterVaccineName => 'ویکسین کا نام درج کریں';

  @override
  String get vaccinationVetRecommended => 'ویٹرنری ڈاکٹر کے مشورے کے مطابق';

  @override
  String get vaccinationEnterVaccineError => 'ویکسین کا نام درج کریں';

  @override
  String get vaccinationDateGiven => 'ویکسین لگانے کی تاریخ';

  @override
  String get vaccinationNextDoseOptional => 'اگلی خوراک (اختیاری)';

  @override
  String get vaccinationExtraBooster => 'اضافی / بوسٹر خوراک';

  @override
  String get vaccinationGivenByOptional => 'ویکسین کس نے لگائی؟ (اختیاری)';

  @override
  String get vaccinationDisclaimer =>
      'یہ صرف ریکارڈ رکھنے کا نظام ہے، تشخیص نہیں۔ ویکسین اور وقت کی تصدیق ویٹرنری ڈاکٹر سے کریں۔';

  @override
  String get vaccinationNextDateError =>
      'اگلی خوراک کی تاریخ، ویکسین لگانے کی تاریخ سے پہلے نہیں ہو سکتی۔';

  @override
  String get vaccinationFormSelectAnimalError => 'جانور منتخب کریں';

  @override
  String get vaccinationEmptyDueTitle =>
      'ابھی کوئی واجب یا آنے والی ویکسین نہیں';

  @override
  String get vaccinationEmptyDueDescription =>
      'اگلی خوراک کی تاریخ والی ویکسین یہاں دکھائی دے گی۔';

  @override
  String get vaccinationDueSubtitle =>
      'اپنے جانوروں کی اگلی ویکسینیشن کا خیال رکھیں۔';

  @override
  String vaccinationNextDoseLabel(Object date) {
    return 'اگلی خوراک: $date';
  }

  @override
  String vaccinationOverdueBy(int days, Object unit) {
    return '‏$days $unit سے ویکسینیشن کی مدت گزر چکی ہے';
  }

  @override
  String get vaccinationDueTomorrow => 'کل ویکسین لگنی ہے';

  @override
  String vaccinationDueInDays(int days) {
    return '$days دن بعد ویکسین لگنی ہے';
  }

  @override
  String get vaccinationDay => 'دن';

  @override
  String get vaccinationDays => 'دن';

  @override
  String vaccinationAnimalTag(Object tag) {
    return 'ٹیگ: $tag';
  }

  @override
  String get optional => 'اختیاری';

  @override
  String get animalWeight => 'وزن';

  @override
  String get animalWeightHint => 'وزن کلوگرام میں درج کریں';

  @override
  String get invalidAnimalWeight => 'وزن صفر کلوگرام سے زیادہ درج کریں۔';

  @override
  String get duplicateAnimalTag =>
      'یہ شناختی نمبر آپ کے فارم پر پہلے سے موجود ہے۔ براہِ کرم دوسرا نمبر درج کریں۔';

  @override
  String get animalSaveFailed =>
      'جانور محفوظ نہیں ہو سکا۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get photoSelectionFailed =>
      'تصویر منتخب نہیں ہو سکی۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get ecDialogTitle => 'اپنا پاس ورڈ درج کریں';

  @override
  String get ecPasswordLabel => 'پاس ورڈ';

  @override
  String get ecCancel => 'منسوخ کریں';

  @override
  String get ecConfirm => 'تصدیق کریں';

  @override
  String get ecHelper => 'نئی ای میل پر تصدیقی لنک بھیجا جائے گا۔';

  @override
  String get ecGoogle => 'آپ کی ای میل گوگل سے ہے اور یہاں تبدیل نہیں ہو سکتی۔';

  @override
  String ecSent(String email) {
    return 'ہم نے $email پر ایک لنک بھیجا ہے۔ ای میل تبدیل کرنے کے لیے اسے کھولیں۔';
  }

  @override
  String get ecWrongPassword => 'پاس ورڈ غلط ہے۔';

  @override
  String get ecInUse => 'یہ ای میل کسی اور اکاؤنٹ میں استعمال ہو رہی ہے۔';

  @override
  String get ecInvalid => 'درست ای میل درج کریں۔';

  @override
  String get gsTitle => 'شروع کریں';

  @override
  String get gsSubtitle => 'اپنا فارم ترتیب دینے کے لیے یہ مراحل مکمل کریں';

  @override
  String get gsFarm => 'اپنا فارم شامل کریں';

  @override
  String get gsAnimal => 'اپنا پہلا جانور شامل کریں';

  @override
  String get gsFeed => 'اپنا چارہ شامل کریں';

  @override
  String get gsVaccine => 'ویکسین کا ریکارڈ بنائیں';

  @override
  String get lgTitle => 'لاگ آؤٹ کریں؟';

  @override
  String get lgBody => 'آپ کو دوبارہ لاگ اِن کرنا ہوگا۔';

  @override
  String get dashOffline =>
      'آپ کا فارم لوڈ نہیں ہو سکا۔ انٹرنیٹ چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get dashRetry => 'دوبارہ کوشش کریں';

  @override
  String get locationGpsSaved => 'جی پی ایس مقام محفوظ ہے';
}
