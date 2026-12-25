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
}
