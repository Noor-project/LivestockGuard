import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tiny translator. Starts in English; the farmer taps اردو on the header and
/// the choice is remembered on that device.
/// S.t('key') gives the text, S.f('key', {'n': 5}) also fills in {n}.
class S {
  static const languages = {'ur': 'اردو', 'en': 'English', 'ro': 'Roman Urdu'};
  static final ValueNotifier<String> lang = ValueNotifier<String>('en');

  /// Set by FeedModule.shareLanguage when the team app keeps the language.
  static void Function(String code)? onChange;

  static Future<void> load() async {
    if (onChange != null) return;
    try {
      final p = await SharedPreferences.getInstance();
      final saved = p.getString('feed_lang');
      if (saved == 'ur' || saved == 'en') lang.value = saved!;
    } catch (_) {}
  }

  static Future<void> setLang(String code) async {
    lang.value = code;
    final share = onChange;
    if (share != null) return share(code);
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString('feed_lang', code);
    } catch (_) {}
  }

  static int get _i => lang.value == 'ur' ? 1 : (lang.value == 'en' ? 2 : 0);
  static String t(String key) => _t[key]?[_i] ?? key;

  /// The text in one given language ('ur' or 'en').
  static String tIn(String code, String key) => _t[key]?[code == 'en' ? 2 : 1] ?? key;
  static String fIn(String code, String key, Map<String, Object> values) => _fill(tIn(code, key), values);

  static String f(String key, Map<String, Object> values) => _fill(t(key), values);

  static String _fill(String text, Map<String, Object> values) {
    var out = text;
    values.forEach((k, v) => out = out.replaceAll('{$k}', '$v'));
    return out;
  }

  /// The text in every language.
  static List<String> all(String key) => _t[key] ?? const [];

  /// key: [Roman Urdu, Urdu, English]
  static const Map<String, List<String>> _t = {
    // General
    'stock_of': ['{f} ka stock', '{f} کا اسٹاک', '{f} stock'],
    'only_days_left': ['Sirf {d} din baqi', 'صرف {d} دن باقی', 'Only {d} days left'],
    'one_day_left': ['Sirf 1 din baqi', 'صرف ایک دن باقی', 'Only 1 day left'],
    'low_stock': ['Stock kam', 'اسٹاک کم', 'Low stock'],
    'today_tab': ['Aaj', 'آج', 'Today'],
    'stock_tab': ['Stock', 'اسٹاک', 'Stock'],
    'feed_title': ['Feed', 'فیڈ', 'Feed'],
    'back': ['Wapas', 'واپس', 'Back'],
    'animals': ['Janwar', 'جانور', 'Animals'],
    'alerts': ['Alert', 'الرٹ', 'Alerts'],
    'settings': ['Settings', 'سیٹنگز', 'Settings'],
    'today': ['Aaj', 'آج', 'Today'],
    'yesterday': ['Kal', 'کل', 'Yesterday'],
    'save': ['Save karein', 'محفوظ کریں', 'Save'],
    'cancel': ['Rehne dein', 'رہنے دیں', 'Cancel'],
    'edit': ['Badlein', 'تبدیل کریں', 'Edit'],
    'delete_word': ['Hata dein', 'ہٹا دیں', 'Delete'],
    'ok': ['Theek hai', 'ٹھیک ہے', 'OK'],
    'yes': ['Haan', 'ہاں', 'Yes'],
    'no': ['Nahi', 'نہیں', 'No'],
    'saved': ['Save ho gaya', 'محفوظ ہو گیا', 'Saved'],
    'saved_offline': ['Phone mein save ho gaya. Internet aane par bhej diya jayega.', 'فون میں محفوظ ہو گیا۔ انٹرنیٹ آنے پر بھیج دیا جائے گا۔', 'Saved on this phone. It will be sent when internet is back.'],
    'error': ['Kuch ghalat ho gaya. Internet check kar ke dobara koshish karein.', 'کچھ غلط ہو گیا۔ انٹرنیٹ چیک کر کے دوبارہ کوشش کریں۔', 'Something went wrong. Check internet and try again.'],
    'try_again': ['Dobara koshish karein', 'دوبارہ کوشش کریں', 'Try again'],
    'blocked': ['Firestore rules data rok rahe hain. Firebase Console > Firestore > Rules mein firestore.rules paste kar ke Publish karein.', 'فائر اسٹور رولز ڈیٹا روک رہے ہیں۔ Firebase Console میں Firestore کے Rules میں firestore.rules پیسٹ کر کے Publish کریں۔', 'Firestore rules are blocking data. In Firebase Console > Firestore > Rules paste firestore.rules and press Publish.'],
    'setup_needed': ['Is phone ke liye Firebase set nahi hai. Terminal mein flutterfire configure chalayein, android chunein, phir app dobara chalayein.', 'اس فون کے لیے Firebase سیٹ نہیں ہے۔ ٹرمینل میں flutterfire configure چلائیں، android چنیں، پھر ایپ دوبارہ چلائیں۔', 'Firebase is not set up for this device. Run flutterfire configure, choose android, then run the app again.'],
    'rs': ['Rs', 'روپے', 'Rs'],
    'kg': ['kg', 'کلو', 'kg'],
    'bag': ['bori', 'بوری', 'bag'],
    'bale': ['gaanth', 'گانٹھ', 'bale'],
    'mann': ['mann', 'من', 'mann'],
    'ton': ['ton', 'ٹن', 'ton'],

    // Feeds
    'green_fodder': ['Sabz chara', 'سبز چارہ', 'Green fodder (Chara)'],
    'wanda': ['Wanda', 'ونڈا', 'Wanda (mixed feed)'],
    'wheat_straw': ['Bhoosa', 'بھوسہ', 'Wheat straw (Bhusa)'],
    'cotton_cake': ['Khal', 'کھل', 'Cottonseed cake (Khal)'],
    'maize': ['Makai', 'مکئی', 'Maize (Makai)'],
    'silage': ['Silage', 'سائیلیج', 'Silage'],
    'other_feed': ['Koi aur', 'کوئی اور', 'Other'],
    'why_green_fodder': ['Pait bharta hai, taqat deta hai', 'پیٹ بھرتا ہے، طاقت دیتا ہے', 'Fills the stomach, gives energy'],
    'why_wanda': ['Doodh ke liye taqat', 'دودھ کے لیے طاقت', 'Energy for milk'],
    'why_wheat_straw': ['Hazma theek rakhta hai', 'ہاضمہ ٹھیک رکھتا ہے', 'Keeps digestion healthy'],
    'why_cotton_cake': ['Doodh ke liye protein', 'دودھ کے لیے پروٹین', 'Protein for milk'],
    'why_maize': ['Sab se zyada taqat', 'سب سے زیادہ طاقت', 'Most energy'],
    'why_silage': ['Pait bharta hai, achi taqat', 'پیٹ بھرتا ہے، اچھی طاقت', 'Fills the stomach, good energy'],

    // Animals
    'sahiwal': ['Sahiwal gaye', 'ساہیوال گائے', 'Sahiwal cow'],
    'crossbred': ['Cross-bred gaye', 'کراس نسل گائے', 'Cross-bred cow'],
    'nili_ravi': ['Nili-Ravi bhains', 'نیلی راوی بھینس', 'Nili-Ravi buffalo'],
    'calf': ['Bachra / bachri', 'بچھڑا / بچھڑی', 'Cow calf'],
    'kundi': ['Kundi bhains', 'کنڈی بھینس', 'Kundi buffalo'],
    'buffalo_calf': ['Katra / katri', 'کٹڑا / کٹڑی', 'Buffalo calf'],
    'g_cow': ['Gaye', 'گائے', 'Cows'],
    'g_buffalo': ['Bhains', 'بھینس', 'Buffaloes'],
    'g_small': ['Bakri aur bher', 'بکری اور بھیڑ', 'Goats and sheep'],
    'bull': ['Bail / sand (nar)', 'بیل / سانڈ (نر)', 'Bull (male)'],
    'buffalo_bull': ['Bhainsa (nar)', 'بھینسا (نر)', 'Buffalo bull (male)'],
    'calf_note': ['Ye miqdar taqreeban 6 mahine se bare bache ki hai. Doodh peete bache ko shamil na karein.', 'یہ مقدار تقریباً 6 مہینے سے بڑے بچے کی ہے۔ دودھ پیتے بچے کو شامل نہ کریں۔', 'These amounts are for a calf older than about 6 months. Do not add calves that still live on milk.'],
    'male_note': ['Nar janwar doodh nahi deta. Ye miqdar bare size ke janwar ki hai.', 'نر جانور دودھ نہیں دیتا۔ یہ مقدار بڑے سائز کے جانور کی ہے۔', 'Males give no milk. These amounts are for a big, full-grown animal.'],
    'goat': ['Bakri', 'بکری', 'Goat'],
    'sheep': ['Bher', 'بھیڑ', 'Sheep'],
    'add_animals': ['Janwar shamil karein', 'جانور شامل کریں', 'Add animals'],
    'no_animals_title': ['Abhi koi janwar nahi', 'ابھی کوئی جانور نہیں', 'No animals yet'],
    'no_animals_text': ['Sirf tadaad aur doodh likhein. Wazan ki zaroorat nahi.', 'صرف تعداد اور دودھ لکھیں۔ وزن کی ضرورت نہیں۔', 'Just the number and the milk. No weight needed.'],
    'q_animal': ['Kaunsa janwar?', 'کون سا جانور؟', 'Which animal?'],
    'q_count': ['Kitne hain?', 'کتنے ہیں؟', 'How many?'],
    'q_milking': ['Doodh deti hai?', 'دودھ دیتی ہے؟', 'Does it give milk?'],
    'milk_yes': ['Haan, deti hai', 'ہاں، دیتی ہے', 'Yes'],
    'milk_no': ['Nahi deti', 'نہیں دیتی', 'No'],
    'one_needs': ['Ek {a} ko rozana', 'ایک {a} کو روزانہ', 'One {a} needs per day'],
    'group_needs': ['{n} {a} ko rozana', '{n} {a} کو روزانہ', '{n} {a} need per day'],
    'farm_needs': ['Poore farm ko rozana', 'پورے فارم کو روزانہ', 'Whole farm per day'],
    'not_needed': ['zaroori nahi', 'ضروری نہیں', 'not needed'],
    'next_stock': ['Aage: apna stock likhein', 'آگے: اپنا اسٹاک لکھیں', 'Next: write your stock'],
    'new_amount_q': ['Janwar badal gaye. Rozana ki nayi miqdar laga dein?', 'جانور بدل گئے۔ روزانہ کی نئی مقدار لگا دیں؟', 'The animals changed. Use the new daily amounts?'],
    'setup_title': ['Aapke paas kitni feed hai?', 'آپ کے پاس کتنی فیڈ ہے؟', 'How much feed do you have?'],
    'setup_hint': ['Rozana ki zaroorat app ne nikal li hai. Aap sirf apna stock likhein. Jo nahi hai us mein 0 rehne dein.', 'روزانہ کی ضرورت ایپ نے نکال لی ہے۔ آپ صرف اپنا اسٹاک لکھیں۔ جو نہیں ہے اس میں 0 رہنے دیں۔', 'The app has worked out the daily need. Just write your stock. Leave 0 for what you do not have.'],
    'need_line': ['Rozana {q} chahiye', 'روزانہ {q} چاہیے', 'Needs {q} per day'],
    'must_buy': ['Stock nahi, khareedna hoga', 'اسٹاک نہیں، خریدنا ہو گا', 'No stock, you need to buy it'],
    'warn_later': ['Baad mein Alert tab mein har feed ke din alag kar sakte hain.', 'بعد میں الرٹ ٹیب میں ہر فیڈ کے دن الگ کر سکتے ہیں۔', 'Later you can set different days for each feed in the Alerts tab.'],
    'finish_setup': ['Mukammal karein', 'مکمل کریں', 'Finish'],
    'q_milk': ['Ek janwar ka rozana doodh', 'ایک جانور کا روزانہ دودھ', 'Milk from one animal per day'],
    'milk_each': ['{m} litre doodh, har ek', '{m} لیٹر دودھ، ہر ایک', '{m} litres of milk each'],
    'no_milk': ['Doodh nahi', 'دودھ نہیں', 'No milk'],
    'remove_animals_q': ['Ye janwar hata dein?', 'یہ جانور ہٹا دیں؟', 'Remove these animals?'],
    'average_note': ['App har qisam ke aam janwar ka andaza istemal karti hai. Aapke janwar chote ya bare hon to "Aaj ki feed" mein miqdar badal dein.', 'ایپ ہر قسم کے عام جانور کا اندازہ استعمال کرتی ہے۔ آپ کے جانور چھوٹے یا بڑے ہوں تو "آج کی فیڈ" میں مقدار بدل دیں۔', 'The app uses an average animal of each kind. If yours are smaller or bigger, change the amount in "Today\'s feed".'],

    // Home
    'n_days': ['{d} din', '{d} دن', '{d} days'],
    'todays_feed': ['Aaj ki feed', 'آج کی فیڈ', "Today's feed"],
    'start_animals_text': ['Phir app batayegi ke unhein rozana kitni feed chahiye.', 'پھر ایپ بتائے گی کہ انہیں روزانہ کتنی فیڈ چاہیے۔', 'The app then tells you how much feed they need each day.'],
    'start_stock_text': ['Phir app batayegi ke kitne din chalegi, aur kam hone par alert degi.', 'پھر ایپ بتائے گی کہ کتنے دن چلے گی، اور کم ہونے پر الرٹ دے گی۔', 'The app then shows how long it lasts and alerts you when it is low.'],
    'stock_now': ['Abhi stock mein', 'ابھی اسٹاک میں', 'In stock now'],
    'need_today': ['Aaj lagegi', 'آج لگے گی', 'Needed today'],
    'each_feed': ['Har feed ka hisaab', 'ہر فیڈ کا حساب', 'Each feed'],
    'add_stock': ['Stock shamil karein', 'اسٹاک شامل کریں', 'Add stock'],
    'n_animals': ['Kul {n} janwar', 'کل {n} جانور', '{n} in total'],
    'my_animals': ['Mere janwar', 'میرے جانور', 'My animals'],

    // Stock
    'add_feed': ['Feed shamil karein', 'فیڈ شامل کریں', 'Add feed'],
    'edit_feed': ['Feed badlein', 'فیڈ تبدیل کریں', 'Edit feed'],
    'no_feed_title': ['Abhi koi feed nahi', 'ابھی کوئی فیڈ نہیں', 'No feed yet'],
    'no_feed_text': ['Jo feed aapke paas hai wo shamil karein. App batayegi ke kitne din chalegi.', 'جو فیڈ آپ کے پاس ہے وہ شامل کریں۔ ایپ بتائے گی کہ کتنے دن چلے گی۔', 'Add the feed you have. The app tells you how many days it lasts.'],
    'in_stock': ['Stock mein', 'اسٹاک میں', 'In stock'],
    'left_days': ['{d} din baqi', '{d} دن باقی', '{d} days left'],
    'finished': ['Khatam', 'ختم', 'Finished'],
    'no_daily': ['Rozana miqdar nahi lagi', 'روزانہ مقدار نہیں لگی', 'No daily amount yet'],
    'daily_line': ['Rozana {q}', 'روزانہ {q}', '{q} per day'],
    'bought_btn': ['Khareedari likhein', 'خریداری لکھیں', 'Write what you bought'],
    'history': ['Record', 'ریکارڈ', 'History'],
    'no_history': ['Abhi koi record nahi', 'ابھی کوئی ریکارڈ نہیں', 'No record yet'],
    'bought_word': ['Khareeda', 'خریدا', 'Bought'],
    'given_word': ['Diya', 'دیا', 'Given'],
    'undo_q': ['Ye record hata dein?', 'یہ ریکارڈ ہٹا دیں؟', 'Remove this record?'],
    'undo_text': ['Stock bhi theek ho jayega.', 'اسٹاک بھی ٹھیک ہو جائے گا۔', 'The stock will be corrected too.'],
    'undo_blocked': ['Ye feed istemal ho chuki hai, is liye khareedari nahi hat sakti.', 'یہ فیڈ استعمال ہو چکی ہے، اس لیے خریداری نہیں ہٹ سکتی۔', 'This feed was already used, so the purchase cannot be removed.'],
    'delete_q': ['Ye feed hata dein?', 'یہ فیڈ ہٹا دیں؟', 'Delete this feed?'],
    'delete_text': ['Feed stock se hat jayegi. Purana kharcha report mein rahega.', 'فیڈ اسٹاک سے ہٹ جائے گی۔ پرانا خرچ رپورٹ میں رہے گا۔', 'The feed leaves your stock. Past costs stay in the report.'],

    // Feed form
    'q_which': ['Kaunsi feed?', 'کون سی فیڈ؟', 'Which feed?'],
    'feed_name': ['Feed ka naam', 'فیڈ کا نام', 'Feed name'],
    'name_needed': ['Feed chunein ya naam likhein.', 'فیڈ چنیں یا نام لکھیں۔', 'Choose a feed or write its name.'],
    'q_have': ['Abhi kitni hai?', 'ابھی کتنی ہے؟', 'How much do you have now?'],
    'weight_of_one': ['1 {u} mein kitne kg hain?', 'ایک {u} میں کتنے کلو ہیں؟', 'How many kg are in 1 {u}?'],
    'q_daily': ['Rozana poore farm ko kitni?', 'روزانہ پورے فارم کو کتنی؟', 'How much per day for the whole farm?'],
    'daily_hint': ['Khali chor dein to app khud hisab lagayegi', 'خالی چھوڑ دیں تو ایپ خود حساب لگائے گی', 'Leave empty and the app works it out'],
    'daily_own': ['Apni feed ki miqdar khud likhein', 'اپنی فیڈ کی مقدار خود لکھیں', 'Write the amount for your own feed'],
    'daily_needed': ['Rozana ki miqdar likhein.', 'روزانہ کی مقدار لکھیں۔', 'Write the daily amount.'],
    'q_warn': ['Kitne din pehle alert aaye?', 'کتنے دن پہلے الرٹ آئے؟', 'How many days before should the alert come?'],
    'warn_tip': ['Feed aane mein jitne din lagte hain, us se 2 din zyada rakhein.', 'فیڈ آنے میں جتنے دن لگتے ہیں، اس سے 2 دن زیادہ رکھیں۔', 'Use the days the feed takes to arrive, plus 2.'],

    // Buy
    'how_much': ['Kitni khareedi?', 'کتنی خریدی؟', 'How much did you buy?'],
    'price_of_one': ['1 {u} ki qeemat (zaroori nahi)', 'ایک {u} کی قیمت (ضروری نہیں)', 'Price of 1 {u} (optional)'],
    'enter_number': ['0 se bara number likhein.', '0 سے بڑا نمبر لکھیں۔', 'Enter a number above 0.'],
    'weight_tip': ['Wazan bori par likha hota hai.', 'وزن بوری پر لکھا ہوتا ہے۔', 'The weight is printed on the bag.'],
    'other_weight': ['Aur wazan', 'اور وزن', 'Other weight'],
    'write_weight': ['Wazan kg mein likhein.', 'وزن کلو میں لکھیں۔', 'Write the weight in kg.'],
    'one_less': ['Ek kam', 'ایک کم', 'One less'],
    'one_more': ['Ek zyada', 'ایک زیادہ', 'One more'],
    'buy_tip': ['Jitni asal mein li, wohi likhein. (Mashwara: {q} se {d} din chalega)', 'جتنی اصل میں لی، وہی لکھیں۔ (مشورہ: {q} سے {d} دن چلے گا)', 'Write only what you really bought. (Suggestion: {q} lasts {d} days)'],
    'buy_save': ['{q} stock mein dalein', '{q} اسٹاک میں ڈالیں', 'Add {q} to stock'],
    'buy_saved': ['{f}: {q} stock mein aa gayi.', '{f}: {q} اسٹاک میں آ گئی۔', '{f}: {q} added to stock.'],
    'still_low': ['Ye kam hai, alert aata rahega.', 'یہ کم ہے، الرٹ آتا رہے گا۔', 'This is still low, so the alert keeps coming.'],
    'next_alert': ['Alert band. Dobara {d} din baad aayega.', 'الرٹ بند۔ دوبارہ {d} دن بعد آئے گا۔', 'Alert is off. It comes again in {d} days.'],
    'last_buys': ['Pichli khareedariyan', 'پچھلی خریداریاں', 'What you bought'],
    'after_buy': ['Is ke baad stock: {q}', 'اس کے بعد اسٹاک: {q}', 'Stock after this: {q}'],
    'after_days': ['{d} din chalega', '{d} دن چلے گا', 'Lasts {d} days'],
    'total': ['Kul', 'کل', 'Total'],

    // Today's feed
    'plan_title': ['Aaj poore farm ki feed', 'آج پورے فارم کی فیڈ', "Today's feed for the whole farm"],
    'plan_sub': ['Aapke stock ki {n} feeds dekh kar', 'آپ کے اسٹاک کی {n} فیڈز دیکھ کر', 'Based on the {n} feeds you have'],
    'auto_note': ['Stock har din khud kam hota hai. Kuch dabane ki zaroorat nahi.', 'اسٹاک ہر دن خود کم ہوتا ہے۔ کچھ دبانے کی ضرورت نہیں۔', 'The stock goes down by itself every day. Nothing to press.'],
    'stock_fix': ['Asal stock alag hai? Feed par dabayein, phir pencil se theek karein.', 'اصل اسٹاک الگ ہے؟ فیڈ پر دبائیں، پھر پنسل سے ٹھیک کریں۔', 'Real stock is different? Tap the feed, then the pencil, and correct it.'],
    'change_amount': ['Miqdar badlein', 'مقدار بدلیں', 'Change amounts'],
    'use_amount': ['Ye miqdar lagayein', 'یہ مقدار لگائیں', 'Use these amounts'],
    'one_gets': ['Ek janwar ko kitna', 'ایک جانور کو کتنا', 'What one animal gets'],
    'estimate': ['Ye andaza hai. Nayi feed ya miqdar 7 se 10 din mein aahista badlein. Hamal ya bimari mein doctor se poochein.', 'یہ اندازہ ہے۔ نئی فیڈ یا مقدار 7 سے 10 دن میں آہستہ بدلیں۔ حمل یا بیماری میں ڈاکٹر سے پوچھیں۔', 'This is an estimate. Change feed or amounts slowly over 7 to 10 days. Ask a vet for pregnant or sick animals.'],
    'no_rough': ['Sirf wanda, khal ya makai dena khatarnak hai. Pehle chara, silage ya bhoosa shamil karein.', 'صرف ونڈا، کھل یا مکئی دینا خطرناک ہے۔ پہلے چارہ، سائیلیج یا بھوسہ شامل کریں۔', 'Feeding only wanda, cake or maize is dangerous. Add fodder, silage or straw first.'],
    'need_animals': ['App ko hisab ke liye aapke janwar chahiye.', 'ایپ کو حساب کے لیے آپ کے جانور چاہییں۔', 'The app needs your animals to work this out.'],

    // Milk
    'milk_title': ['Doodh kaise barhega', 'دودھ کیسے بڑھے گا', 'How to get more milk'],
    'now': ['Abhi', 'ابھی', 'Now'],
    'possible': ['Ho sakta hai', 'ہو سکتا ہے', 'Possible'],
    'up_to': ['{n} litre tak', '{n} لیٹر تک', 'up to {n} litres'],
    'n_litre': ['{n} litre', '{n} لیٹر', '{n} litres'],
    'change_this': ['Poore farm mein ye badlein', 'پورے فارم میں یہ بدلیں', 'Change this for the whole farm'],
    'from_to': ['{a} se', '{a} سے', 'from {a} to'],
    'use_mix': ['Ye mix lagayein', 'یہ مکس لگائیں', 'Use this mix'],
    'mix_good': ['Aapka mix pehle se behtareen hai.', 'آپ کا مکس پہلے سے بہترین ہے۔', 'Your mix is already the best one.'],
    'which_more': ['Kaunsi feed doodh zyada barhati hai', 'کون سی فیڈ دودھ زیادہ بڑھاتی ہے', 'Which feed raises milk most'],
    'p_top': ['Sab se zyada', 'سب سے زیادہ', 'Most'],
    'p_high': ['Zyada', 'زیادہ', 'High'],
    'p_mid': ['Darmiyana', 'درمیانہ', 'Medium'],
    'p_low': ['Bohat kam', 'بہت کم', 'Very low'],
    'not_have': ['aapke paas nahi', 'آپ کے پاس نہیں', 'not in stock'],
    'buy_this': ['{f} khareedein to doodh {n} litre aur barh sakta hai.', '{f} خریدیں تو دودھ {n} لیٹر اور بڑھ سکتا ہے۔', 'Buying {f} could add {n} litres more.'],
    'mix_needed': ['Akeli ek feed kafi nahi. Doodh ke liye taqat aur protein dono chahiye.', 'اکیلی ایک فیڈ کافی نہیں۔ دودھ کے لیے طاقت اور پروٹین دونوں چاہییں۔', 'One feed alone is not enough. Milk needs both energy and protein.'],
    'milk_note': ['Andaza hai. Nasal, sehat aur mausam se farq parta hai.', 'اندازہ ہے۔ نسل، صحت اور موسم سے فرق پڑتا ہے۔', 'An estimate. Breed, health and weather make a difference.'],
    'need_milk': ['Doodh dene wale janwar aur feed shamil karein, phir yahan hisab aayega.', 'دودھ دینے والے جانور اور فیڈ شامل کریں، پھر یہاں حساب آئے گا۔', 'Add milk animals and feed to see this.'],

    // Vaccination alerts
    'vac_in_days': ['{d} din baad lagni hai', '{d} دن بعد لگنی ہے', 'Due in {d} days'],
    'vac_tomorrow': ['Kal lagni hai', 'کل لگنی ہے', 'Due tomorrow'],
    'vac_today': ['Aaj lagni hai', 'آج لگنی ہے', 'Due today'],
    'vac_late_one': ['1 din late hai', 'ایک دن لیٹ ہے', 'Overdue by 1 day'],
    'vac_late': ['{d} din late hai', '{d} دن لیٹ ہے', 'Overdue by {d} days'],
    'vac_chip_late': ['Late', 'لیٹ', 'Overdue'],
    'vac_chip_today': ['Aaj', 'آج', 'Today'],
    'vac_chip_soon': ['Jald', 'جلد', 'Due soon'],
    'vac_alerts': ['Vaccination alert', 'ویکسین الرٹ', 'Vaccination alerts'],
    'vac_none': ['Agle 5 din mein koi vaccine nahi lagni.', 'اگلے 5 دن میں کوئی ویکسین نہیں لگنی۔', 'No vaccination is due in the next 5 days.'],
    'vac_daily': ['Rozana alert aayega, jab tak vaccine lagne ka record na likha jaye.', 'روزانہ الرٹ آئے گا، جب تک ویکسین لگنے کا ریکارڈ نہ لکھا جائے۔', 'You get an alert every day until the vaccination is recorded as given.'],
    'all_fine': ['Aaj sab theek hai', 'آج سب ٹھیک ہے', 'Nothing needs attention today'],
    'phone_vac_left': ['{d} din baad vaccine lagni hai.', '{d} دن بعد ویکسین لگنی ہے۔', 'Vaccination due in {d} days.'],
    'phone_vac_last': ['Kal vaccine lagni hai.', 'کل ویکسین لگنی ہے۔', 'Vaccination due tomorrow.'],
    'phone_vac_today': ['Aaj vaccine lagni hai. Lag jaye to record likh dein.', 'آج ویکسین لگنی ہے۔ لگ جائے تو ریکارڈ لکھ دیں۔', 'Vaccination due today. Record it once it is given.'],
    'phone_vac_late': ['Vaccine {d} din late hai. Lag jaye to record likh dein.', 'ویکسین {d} دن لیٹ ہے۔ لگ جائے تو ریکارڈ لکھ دیں۔', 'Vaccination is {d} days late. Record it once it is given.'],

    // Alerts
    'stock_alert': ['Stock alert', 'اسٹاک الرٹ', 'Stock alerts'],
    'stock_left': ['{q} bacha hai.', '{q} بچا ہے۔', '{q} left.'],
    'buy_advice': ['{q} bacha hai. {b} khareedein to {d} din chalega.', '{q} بچا ہے۔ {b} خریدیں تو {d} دن چلے گا۔', '{q} left. Buy {b} to last {d} days.'],
    'alert_from': ['Alert {d} din baqi par shuru hoga', 'الرٹ {d} دن باقی پر شروع ہو گا', 'Alert starts at {d} days left'],
    'alert_daily': ['Rozana alert aayega, jab tak khareed kar stock update na ho', 'روزانہ الرٹ آئے گا، جب تک خرید کر اسٹاک اپڈیٹ نہ ہو', 'You get an alert every day until you buy it and update the stock'],
    'no_alert_feed': ['Feed shamil karein, phir yahan alert ke din chunein.', 'فیڈ شامل کریں، پھر یہاں الرٹ کے دن چنیں۔', 'Add feed, then choose the alert days here.'],
    'web_note': ['Web par alert app ke andar nazar aata hai. Android app mein app band ho to bhi subah 9 baje aata hai.', 'ویب پر الرٹ ایپ کے اندر نظر آتا ہے۔ اینڈرائیڈ ایپ میں ایپ بند ہو تو بھی صبح 9 بجے آتا ہے۔', 'On the web, alerts show inside the app. The Android app also alerts at 9 am when it is closed.'],
    'phone_ok': ['App band ho to bhi alert subah 9 baje aayega.', 'ایپ بند ہو تو بھی الرٹ صبح 9 بجے آئے گا۔', 'Alerts come at 9 am even when the app is closed.'],
    'alarm_off': ['Phone par alert abhi band hain', 'فون پر الرٹ ابھی بند ہیں', 'Phone alerts are off'],
    'alarm_allow': ['Alert ki ijazat dein', 'الرٹ کی اجازت دیں', 'Allow alerts'],
    'battery_tip': ['Ye phone battery bachane ke liye alert rok sakta hai. Phone settings > Battery mein "No restrictions" chunein, aur Autostart on karein.', 'یہ فون بیٹری بچانے کے لیے الرٹ روک سکتا ہے۔ فون سیٹنگز کی Battery میں "No restrictions" چنیں اور Autostart آن کریں۔', 'This phone may stop alerts to save battery. In phone settings > Battery choose "No restrictions" and turn on Autostart.'],
    'phone_settings': ['Phone settings kholein', 'فون سیٹنگز کھولیں', 'Open phone settings'],
    'test_btn': ['Test: 10 second baad alert', 'ٹیسٹ: 10 سیکنڈ بعد الرٹ', 'Test: alert after 10 seconds'],
    'test_started': ['Ab app band kar dein. 10 second mein alert aayega.', 'اب ایپ بند کر دیں۔ 10 سیکنڈ میں الرٹ آئے گا۔', 'Now close the app. The alert comes in 10 seconds.'],
    'test_title': ['Alert kaam kar rahe hain', 'الرٹ کام کر رہے ہیں', 'Alerts are working'],
    'phone_left': ['Sirf {d} din ki feed baqi hai. Khareed kar stock update karein.', 'صرف {d} دن کی فیڈ باقی ہے۔ خرید کر اسٹاک اپڈیٹ کریں۔', 'Only {d} days of feed left. Buy it and update the stock.'],
    'phone_last': ['Kal feed khatam ho jayegi. Aaj hi khareedein.', 'کل فیڈ ختم ہو جائے گی۔ آج ہی خریدیں۔', 'The feed finishes tomorrow. Buy it today.'],
    'phone_empty': ['Feed khatam ho gayi hai. Foran khareedein.', 'فیڈ ختم ہو گئی ہے۔ فوراً خریدیں۔', 'The feed is finished. Buy it now.'],

    // Weekly check
    'check_q': ['Zara dekh kar batayein: {f} taqreeban {q} bacha hai?', 'ذرا دیکھ کر بتائیں: {f} تقریباً {q} بچا ہے؟', 'Please check: is about {q} of {f} left?'],
    'write_stock': ['Jitna bacha hai wo likhein. Kuch nahi to 0.', 'جتنا بچا ہے وہ لکھیں۔ کچھ نہیں تو 0۔', 'Write what is left. Write 0 if nothing.'],

    'alert_days': ['Alert ke din', 'الرٹ کے دن', 'Alert days'],
    'measure': ['Naap', 'ناپ', 'Weights'],
    'm_mann': ['Mann aur kg', 'من اور کلو', 'Mann and kg'],
    'm_kg': ['Sirf kg', 'صرف کلو', 'Only kg'],
    'm_note': ['1 mann = 40 kg', 'ایک من = 40 کلو', '1 mann = 40 kg'],

    // Cost report
    'reports': ['Kharcha', 'خرچ', 'Cost'],
    'month_cost': ['Is mahine feed ka kharcha', 'اس مہینے فیڈ کا خرچ', 'Feed cost this month'],
    'last_month': ['Pichla mahina', 'پچھلا مہینہ', 'Last month'],
    'cost_by_feed': ['Har feed ka kharcha', 'ہر فیڈ کا خرچ', 'Cost by feed'],
    'no_cost': ['Abhi koi qeemat nahi. Khareedte waqt qeemat likhein.', 'ابھی کوئی قیمت نہیں۔ خریدتے وقت قیمت لکھیں۔', 'No prices yet. Write the price when you buy.'],
    'no_price_n': ['{n} khareedariyon ki qeemat nahi likhi, wo shamil nahi.', '{n} خریداریوں کی قیمت نہیں لکھی، وہ شامل نہیں۔', '{n} purchases have no price and are not counted.'],
    'removed_feed': ['Hatayi gayi feed', 'ہٹائی گئی فیڈ', 'Removed feed'],
    'last_7': ['Pichle 7 din mein di', 'پچھلے 7 دن میں دی', 'Given in the last 7 days'],
    'plan_line': ['Lakeer = rozana ki miqdar ({q})', 'لکیر = روزانہ کی مقدار ({q})', 'Line = daily amount ({q})'],
    'd1': ['Pir', 'پیر', 'Mon'],
    'd2': ['Mangal', 'منگل', 'Tue'],
    'd3': ['Budh', 'بدھ', 'Wed'],
    'd4': ['Jumrat', 'جمعرات', 'Thu'],
    'd5': ['Juma', 'جمعہ', 'Fri'],
    'd6': ['Hafta', 'ہفتہ', 'Sat'],
    'd7': ['Itwar', 'اتوار', 'Sun'],

    // Settings
    'language': ['Zaban', 'زبان', 'Language'],
    'farm': ['Farm', 'فارم', 'Farm'],
    'sample': ['Demo data', 'ڈیمو ڈیٹا', 'Demo data'],
    'sample_text': ['Presentation ke liye: 4 feeds, 17 janwar aur ek hafte ka record.', 'پریزنٹیشن کے لیے: 4 فیڈز، 17 جانور اور ایک ہفتے کا ریکارڈ۔', 'For a presentation: 4 feeds, 17 animals and a week of records.'],
    'sample_add': ['Demo data shamil karein', 'ڈیمو ڈیٹا شامل کریں', 'Add demo data'],
    'sample_remove': ['Demo data hatayein', 'ڈیمو ڈیٹا ہٹائیں', 'Remove demo data'],
    'sample_remove_q': ['Sara demo data hata dein?', 'سارا ڈیمو ڈیٹا ہٹا دیں؟', 'Remove all demo data?'],
    'sample_remove_text': ['Sirf demo ka record hatega. Aapki apni feed rahegi.', 'صرف ڈیمو کا ریکارڈ ہٹے گا۔ آپ کی اپنی فیڈ رہے گی۔', 'Only the demo records go. Your own feed stays.'],
  };
}
