import 'package:flutter/foundation.dart';

/// Tiny translator. It follows the language chosen on the Profile page.
/// S.t('key') gives the text, S.f('key', {'n': 5}) also fills in {n}.
class S {
  static final ValueNotifier<String> lang = ValueNotifier<String>('en');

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
    'feed_title': ['Feed', 'چارہ', 'Feed'],
    'back': ['Wapas', 'واپس', 'Back'],
    'alerts': ['Alert', 'الرٹ', 'Alerts'],
    'date': ['Tareekh', 'تاریخ', 'Date'],
    'added_on': ['Stock ki tareekh: {d}', 'اسٹاک کی تاریخ: {d}', 'Stock added: {d}'],
    'q_field': ['Kya ye roz apne khet se aata hai?', 'کیا یہ روز اپنے کھیت سے آتا ہے؟', 'Does it come from your own field every day?'],
    'field_hint': ['Phir stock likhne ki zaroorat nahi, aur khatam hone ka alert nahi aayega.', 'پھر اسٹاک لکھنے کی ضرورت نہیں، اور ختم ہونے کا الرٹ نہیں آئے گا۔', 'Then you write no stock and get no low stock alert.'],
    'from_field': ['Roz khet se', 'روز کھیت سے', 'Fresh from your field'],
    'field_clear': ['Likha hua stock ({q}) hat jayega, kyun ke ye roz taza aata hai.', 'لکھا ہوا اسٹاک ({q}) ہٹ جائے گا، کیونکہ یہ روز تازہ آتا ہے۔', 'The written stock ({q}) will be removed, because this comes fresh every day.'],
    'sure_q': ['Kya miqdar theek hai?', 'کیا مقدار ٹھیک ہے؟', 'Is the amount right?'],
    'sure_text': ['{f} {d} din chalega. Ye bohat zyada hai.', '{f} {d} دن چلے گا۔ یہ بہت زیادہ ہے۔', '{f} would last {d} days. That is very long.'],
    'sure_yes': ['Haan, theek hai', 'ہاں، ٹھیک ہے', 'Yes, it is right'],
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
    'slow_net': ['Internet slow hai. Thora intezar karein.', 'انٹرنیٹ سست ہے۔ تھوڑا انتظار کریں۔', 'The internet is slow. Please wait a little.'],
    'blocked': ['Firestore rules data rok rahe hain. Firebase Console > Firestore > Rules mein firestore.rules paste kar ke Publish karein.', 'فائر اسٹور رولز ڈیٹا روک رہے ہیں۔ Firebase Console میں Firestore کے Rules میں firestore.rules پیسٹ کر کے Publish کریں۔', 'Firestore rules are blocking data. In Firebase Console > Firestore > Rules paste firestore.rules and press Publish.'],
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

    // Animals
    'sahiwal': ['Gaye', 'گائے', 'Cow'],
    'crossbred': ['Cross-bred gaye', 'کراس نسل گائے', 'Cross-bred cow'],
    'nili_ravi': ['Bhains', 'بھینس', 'Buffalo'],
    'calf': ['Bachra / bachri', 'بچھڑا / بچھڑی', 'Cow calf'],
    'kundi': ['Kundi bhains', 'کنڈی بھینس', 'Kundi buffalo'],
    'buffalo_calf': ['Katra / katri', 'کٹڑا / کٹڑی', 'Buffalo calf'],
    'bull': ['Bail / sand (nar)', 'بیل / سانڈ (نر)', 'Bull (male)'],
    'buffalo_bull': ['Bhainsa (nar)', 'بھینسا (نر)', 'Buffalo bull (male)'],
    'goat': ['Bakri', 'بکری', 'Goat'],
    'sheep': ['Bher', 'بھیڑ', 'Sheep'],
    'add_animals': ['Janwar shamil karein', 'جانور شامل کریں', 'Add animals'],
    'no_animals_title': ['Abhi koi janwar nahi', 'ابھی کوئی جانور نہیں', 'No animals yet'],
    'no_animals_text': ['Neeche Janwar wale page par shamil karein. Chare ka hisaab khud ban jayega.', 'نیچے جانوروں والے صفحے پر شامل کریں۔ چارے کا حساب خود بن جائے گا۔', 'Add them on the Animals page below. The feed is then worked out by itself.'],
    'farm_needs': ['Poore farm ko rozana', 'پورے فارم کو روزانہ', 'Whole farm per day'],
    'not_needed': ['zaroori nahi', 'ضروری نہیں', 'not needed'],
    'next_stock': ['Aage: apna stock likhein', 'آگے: اپنا اسٹاک لکھیں', 'Next: write your stock'],
    'new_amount_q': ['Janwar badal gaye. Rozana ki nayi miqdar laga dein?', 'جانور بدل گئے۔ روزانہ کی نئی مقدار لگا دیں؟', 'The animals changed. Use the new daily amounts?'],
    'setup_title': ['Aapke paas kitni feed hai?', 'آپ کے پاس کتنا چارہ ہے؟', 'How much feed do you have?'],
    'setup_hint': ['Rozana ki zaroorat app ne nikal li hai. Aap sirf apna stock likhein. Jo nahi hai us mein 0 rehne dein.', 'روزانہ کی ضرورت ایپ نے نکال لی ہے۔ آپ صرف اپنا اسٹاک لکھیں۔ جو نہیں ہے اس میں 0 رہنے دیں۔', 'The app has worked out the daily need. Just write your stock. Leave 0 for what you do not have.'],
    'need_line': ['Rozana {q} chahiye', 'روزانہ {q} چاہیے', 'Needs {q} per day'],
    'must_buy': ['Stock nahi, khareedna hoga', 'اسٹاک نہیں، خریدنا ہو گا', 'No stock, you need to buy it'],
    'finish_setup': ['Mukammal karein', 'مکمل کریں', 'Finish'],
    'q_milk': ['Ek janwar ka rozana doodh', 'ایک جانور کا روزانہ دودھ', 'Milk from one animal per day'],
    'no_milk': ['Doodh nahi', 'دودھ نہیں', 'No milk'],
    'average_note': ['App har qisam ke aam janwar ka andaza istemal karti hai. Aapke janwar chote ya bare hon to "Rozana ki miqdar" mein miqdar badal dein.', 'ایپ ہر قسم کے عام جانور کا اندازہ استعمال کرتی ہے۔ آپ کے جانور چھوٹے یا بڑے ہوں تو "روزانہ کی مقدار" میں مقدار بدل دیں۔', 'The app uses an average animal of each kind. If yours are smaller or bigger, change the amount in "Daily amounts".'],

    'herd': ['Doodh', 'دودھ', 'Milk'],
    'herd_note': ['Ye ginti Janwar wali list se khud aati hai. Yahan sirf doodh batayein, chare ke hisaab ke liye.', 'یہ گنتی جانوروں کی فہرست سے خود آتی ہے۔ یہاں صرف دودھ بتائیں، چارے کے حساب کے لیے۔', 'These numbers come from your Animals list. Here you only tell the milk, for the feed.'],
    'too_young': ['{n} chote bache {m} mahine se kam ke hain. Wo doodh par hain, is liye shamil nahi.', '{n} چھوٹے بچے {m} مہینے سے کم کے ہیں۔ وہ دودھ پر ہیں، اس لیے شامل نہیں۔', 'Calves under {m} months: {n}. They live on milk, so they are not counted.'],
    'milk_line': ['{n} doodh dete hain, {m} litre har ek', '{n} دودھ دیتے ہیں، {m} لیٹر ہر ایک', '{n} giving milk, {m} litres each'],
    'change_milk': ['Doodh badlein', 'دودھ تبدیل کریں', 'Change milk'],
    'q_how_many_milk': ['In mein se kitne doodh dete hain?', 'ان میں سے کتنے دودھ دیتے ہیں؟', 'How many of them give milk?'],
    'these_need': ['In sab ko rozana', 'ان سب کو روزانہ', 'All of them need per day'],

    'job_milk': ['Batayein kaun se janwar doodh dete hain', 'بتائیں کون سے جانور دودھ دیتے ہیں', 'Tell us which animals give milk'],

    // Reminders
    'reminders': ['Yaad dehaniyan', 'یاد دہانیاں', 'Reminders'],
    'waiting': ['Baqi kaam', 'باقی کام', 'To do'],
    'done_word': ['Ho gaya', 'ہو گیا', 'Done'],

    // Home
    'n_days': ['{d} din', '{d} دن', '{d} days'],
    'todays_feed': ['Rozana ki miqdar', 'روزانہ کی مقدار', 'Daily amounts'],
    'start_animals_text': ['Phir app batayegi ke unhein rozana kitni feed chahiye.', 'پھر ایپ بتائے گی کہ انہیں روزانہ کتنا چارہ چاہیے۔', 'The app then tells you how much feed they need each day.'],
    'start_stock_text': ['Phir app batayegi ke kitne din chalegi, aur kam hone par alert degi.', 'پھر ایپ بتائے گی کہ کتنے دن چلے گا، اور کم ہونے پر الرٹ دے گی۔', 'The app then shows how long it lasts and alerts you when it is low.'],
    'stock_now': ['Abhi stock mein', 'ابھی اسٹاک میں', 'In stock now'],
    'need_today': ['Aaj lagega', 'آج لگے گا', 'Needed today'],
    'need_all': ['Aaj sara chara', 'آج سارا چارہ', 'All feed for today'],
    'each_feed': ['Har feed ka hisaab', 'ہر چارے کا حساب', 'Each feed'],
    'add_stock': ['Stock shamil karein', 'اسٹاک شامل کریں', 'Add stock'],

    // Stock
    'add_feed': ['Feed shamil karein', 'چارہ شامل کریں', 'Add feed'],
    'edit_feed': ['Feed badlein', 'چارہ تبدیل کریں', 'Edit feed'],
    'no_feed_title': ['Abhi koi feed nahi', 'ابھی کوئی چارہ نہیں', 'No feed yet'],
    'no_feed_text': ['Jo feed aapke paas hai wo shamil karein. App batayegi ke kitne din chalegi.', 'جو چارہ آپ کے پاس ہے وہ شامل کریں۔ ایپ بتائے گی کہ کتنے دن چلے گا۔', 'Add the feed you have. The app tells you how many days it lasts.'],
    'in_stock': ['Stock mein', 'اسٹاک میں', 'In stock'],
    'left_days': ['{d} din baqi', '{d} دن باقی', '{d} days left'],
    'finished': ['Khatam', 'ختم', 'Finished'],
    'no_daily': ['Rozana miqdar nahi lagi', 'روزانہ مقدار نہیں لگی', 'No daily amount yet'],
    'daily_line': ['Rozana {q}', 'روزانہ {q}', '{q} per day'],
    'bought_btn': ['Khareed liya', 'خرید لیا', 'I bought it'],
    'history': ['Record', 'ریکارڈ', 'History'],
    'no_history': ['Abhi koi record nahi', 'ابھی کوئی ریکارڈ نہیں', 'No record yet'],
    'bought_word': ['Khareeda', 'خریدا', 'Bought'],
    'given_word': ['Diya', 'دیا', 'Given'],
    'undo_q': ['Ye record hata dein?', 'یہ ریکارڈ ہٹا دیں؟', 'Remove this record?'],
    'undo_text': ['Stock bhi theek ho jayega.', 'اسٹاک بھی ٹھیک ہو جائے گا۔', 'The stock will be corrected too.'],
    'undo_blocked': ['Ye feed istemal ho chuki hai, is liye khareedari nahi hat sakti.', 'یہ چارہ استعمال ہو چکا ہے، اس لیے خریداری نہیں ہٹ سکتی۔', 'This feed was already used, so the purchase cannot be removed.'],
    'delete_q': ['Ye feed hata dein?', 'یہ چارہ ہٹا دیں؟', 'Delete this feed?'],
    'delete_text': ['Feed stock se hat jayegi. Purana kharcha report mein rahega.', 'چارہ اسٹاک سے ہٹ جائے گا۔ پرانا خرچ رپورٹ میں رہے گا۔', 'The feed leaves your stock. Past costs stay in the report.'],

    // Feed form
    'q_which': ['Kaunsi feed?', 'کون سا چارہ؟', 'Which feed?'],
    'feed_name': ['Feed ka naam', 'چارے کا نام', 'Feed name'],
    'name_needed': ['Feed chunein ya naam likhein.', 'چارہ چنیں یا نام لکھیں۔', 'Choose a feed or write its name.'],
    'q_have': ['Abhi kitni hai?', 'ابھی کتنا ہے؟', 'How much do you have now?'],
    'weight_of_one': ['1 {u} mein kitne kg hain?', 'ایک {u} میں کتنے کلو ہیں؟', 'How many kg are in 1 {u}?'],
    'q_daily': ['Rozana poore farm ko kitni?', 'روزانہ پورے فارم کو کتنا؟', 'How much per day for the whole farm?'],
    'daily_hint': ['Khali chor dein to app khud hisab lagayegi', 'خالی چھوڑ دیں تو ایپ خود حساب لگائے گی', 'Leave empty and the app works it out'],
    'daily_own': ['Apni feed ki miqdar khud likhein', 'اپنے چارے کی مقدار خود لکھیں', 'Write the amount for your own feed'],
    'daily_needed': ['Rozana ki miqdar likhein.', 'روزانہ کی مقدار لکھیں۔', 'Write the daily amount.'],

    // Buy
    'how_much': ['Kitni khareedi?', 'کتنا خریدا؟', 'How much did you buy?'],
    'price_of_one': ['1 {u} ki qeemat (zaroori nahi)', 'ایک {u} کی قیمت (ضروری نہیں)', 'Price of 1 {u} (optional)'],
    'enter_number': ['0 se bara number likhein.', '0 سے بڑا نمبر لکھیں۔', 'Enter a number above 0.'],
    'weight_tip': ['Wazan bori par likha hota hai.', 'وزن بوری پر لکھا ہوتا ہے۔', 'The weight is printed on the bag.'],
    'other_weight': ['Aur wazan', 'اور وزن', 'Other weight'],
    'write_weight': ['Wazan kg mein likhein.', 'وزن کلو میں لکھیں۔', 'Write the weight in kg.'],
    'one_less': ['Ek kam', 'ایک کم', 'One less'],
    'one_more': ['Ek zyada', 'ایک زیادہ', 'One more'],
    'buy_tip': ['Jitni asal mein li, wohi likhein. (Mashwara: {q} se {d} din chalega)', 'جتنی اصل میں لی، وہی لکھیں۔ (مشورہ: {q} سے {d} دن چلے گا)', 'Write only what you really bought. (Suggestion: {q} lasts {d} days)'],
    'buy_save': ['{q} stock mein dalein', '{q} اسٹاک میں ڈالیں', 'Add {q} to stock'],
    'buy_saved': ['{f}: {q} stock mein aa gayi.', '{f}: {q} اسٹاک میں آ گیا۔', '{f}: {q} added to stock.'],
    'still_low': ['Ye kam hai, alert aata rahega.', 'یہ کم ہے، الرٹ آتا رہے گا۔', 'This is still low, so the alert keeps coming.'],
    'next_alert': ['Alert band. Dobara {d} din baad aayega.', 'الرٹ بند۔ دوبارہ {d} دن بعد آئے گا۔', 'Alert is off. It comes again in {d} days.'],
    'last_buys': ['Pichli khareedariyan', 'پچھلی خریداریاں', 'What you bought'],
    'after_buy': ['Is ke baad stock: {q}', 'اس کے بعد اسٹاک: {q}', 'Stock after this: {q}'],
    'after_days': ['{d} din chalega', '{d} دن چلے گا', 'Lasts {d} days'],
    'total': ['Kul', 'کل', 'Total'],

    // Daily amounts
    'plan_title': ['Aaj poore farm ki feed', 'آج پورے فارم کا چارہ', "Daily amounts for the whole farm"],
    'plan_sub': ['Aapke stock ki {n} feeds dekh kar', 'آپ کے اسٹاک کے {n} چارے دیکھ کر', 'Based on the {n} feeds you have'],
    'auto_note': ['Stock har din khud kam hota hai. Kuch dabane ki zaroorat nahi.', 'اسٹاک ہر دن خود کم ہوتا ہے۔ کچھ دبانے کی ضرورت نہیں۔', 'The stock goes down by itself every day. Nothing to press.'],
    'stock_fix': ['Asal stock alag hai? Feed par dabayein, phir pencil se theek karein.', 'اصل اسٹاک الگ ہے؟ چارے پر دبائیں، پھر پنسل سے ٹھیک کریں۔', 'Real stock is different? Tap the feed, then the pencil, and correct it.'],
    'change_amount': ['Miqdar badlein', 'مقدار بدلیں', 'Change amounts'],
    'use_amount': ['Ye miqdar lagayein', 'یہ مقدار لگائیں', 'Use these amounts'],
    'estimate': ['Ye andaza hai. Nayi feed ya miqdar 7 se 10 din mein aahista badlein. Hamal ya bimari mein doctor se poochein.', 'یہ اندازہ ہے۔ نیا چارہ یا مقدار 7 سے 10 دن میں آہستہ بدلیں۔ حمل یا بیماری میں ڈاکٹر سے پوچھیں۔', 'This is an estimate. Change feed or amounts slowly over 7 to 10 days. Ask a vet for pregnant or sick animals.'],
    'no_rough': ['Sirf wanda, khal ya makai dena khatarnak hai. Pehle chara, silage ya bhoosa shamil karein.', 'صرف ونڈا، کھل یا مکئی دینا خطرناک ہے۔ پہلے چارہ، سائیلیج یا بھوسہ شامل کریں۔', 'Feeding only wanda, cake or maize is dangerous. Add fodder, silage or straw first.'],
    'need_animals': ['App ko hisab ke liye aapke janwar chahiye.', 'ایپ کو حساب کے لیے آپ کے جانور چاہییں۔', 'The app needs your animals to work this out.'],

    // Milk
    'n_litre': ['{n} litre', '{n} لیٹر', '{n} litres'],

    // Vaccination alerts
    'vac_in_days': ['{d} din baad lagni hai', '{d} دن بعد لگنی ہے', 'Due in {d} days'],
    'vac_tomorrow': ['Kal lagni hai', 'کل لگنی ہے', 'Due tomorrow'],
    'vac_today': ['Aaj lagni hai', 'آج لگنی ہے', 'Due today'],
    'vac_late_one': ['1 din late hai', 'ایک دن لیٹ ہے', 'Overdue by 1 day'],
    'vac_late': ['{d} din late hai', '{d} دن لیٹ ہے', 'Overdue by {d} days'],
    'vac_chip_late': ['Late', 'لیٹ', 'Overdue'],
    'vac_chip_today': ['Aaj', 'آج', 'Today'],
    'vac_chip_soon': ['Jald', 'جلد', 'Due soon'],
    'all_fine': ['Aaj sab theek hai', 'آج سب ٹھیک ہے', 'Nothing needs attention today'],
    'phone_vac_left': ['{d} din baad vaccine lagni hai.', '{d} دن بعد ویکسین لگنی ہے۔', 'Vaccination due in {d} days.'],
    'phone_vac_last': ['Kal vaccine lagni hai.', 'کل ویکسین لگنی ہے۔', 'Vaccination due tomorrow.'],
    'phone_vac_today': ['Aaj vaccine lagni hai. Lag jaye to record likh dein.', 'آج ویکسین لگنی ہے۔ لگ جائے تو ریکارڈ لکھ دیں۔', 'Vaccination due today. Record it once it is given.'],
    'phone_vac_late': ['Vaccine {d} din late hai. Lag jaye to record likh dein.', 'ویکسین {d} دن لیٹ ہے۔ لگ جائے تو ریکارڈ لکھ دیں۔', 'Vaccination is {d} days late. Record it once it is given.'],

    // Alerts
    'stock_left': ['{q} bacha hai.', '{q} بچا ہے۔', '{q} left.'],
    'buy_advice': ['{q} bacha hai. {b} khareedein to {d} din chalega.', '{q} بچا ہے۔ {b} خریدیں تو {d} دن چلے گا۔', '{q} left. Buy {b} to last {d} days.'],
    'phone_ok': ['App band ho to bhi alert subah 9 baje aayega.', 'ایپ بند ہو تو بھی الرٹ صبح 9 بجے آئے گا۔', 'Alerts come at 9 am even when the app is closed.'],
    'alarm_off': ['Phone par alert abhi band hain', 'فون پر الرٹ ابھی بند ہیں', 'Phone alerts are off'],
    'alarm_allow': ['Alert ki ijazat dein', 'الرٹ کی اجازت دیں', 'Allow alerts'],
    'battery_tip': ['Ye phone battery bachane ke liye alert rok sakta hai. Phone settings > Battery mein "No restrictions" chunein, aur Autostart on karein.', 'یہ فون بیٹری بچانے کے لیے الرٹ روک سکتا ہے۔ فون سیٹنگز کی Battery میں "No restrictions" چنیں اور Autostart آن کریں۔', 'This phone may stop alerts to save battery. In phone settings > Battery choose "No restrictions" and turn on Autostart.'],
    'phone_settings': ['Phone settings kholein', 'فون سیٹنگز کھولیں', 'Open phone settings'],
    'test_btn': ['Test: 10 second baad alert', 'ٹیسٹ: 10 سیکنڈ بعد الرٹ', 'Test: alert after 10 seconds'],
    'test_started': ['Ab app band kar dein. 10 second mein alert aayega.', 'اب ایپ بند کر دیں۔ 10 سیکنڈ میں الرٹ آئے گا۔', 'Now close the app. The alert comes in 10 seconds.'],
    'test_title': ['Alert kaam kar rahe hain', 'الرٹ کام کر رہے ہیں', 'Alerts are working'],
    'phone_left': ['Sirf {d} din ki feed baqi hai. Khareed kar stock update karein.', 'صرف {d} دن کا چارہ باقی ہے۔ خرید کر اسٹاک اپڈیٹ کریں۔', 'Only {d} days of feed left. Buy it and update the stock.'],
    'phone_last': ['Kal feed khatam ho jayegi. Aaj hi khareedein.', 'کل چارہ ختم ہو جائے گا۔ آج ہی خریدیں۔', 'The feed finishes tomorrow. Buy it today.'],
    'phone_empty': ['Feed khatam ho gayi hai. Foran khareedein.', 'چارہ ختم ہو گیا ہے۔ فوراً خریدیں۔', 'The feed is finished. Buy it now.'],

    // Weekly check
    'check_q': ['Zara dekh kar batayein: {f} taqreeban {q} bacha hai?', 'ذرا دیکھ کر بتائیں: {f} تقریباً {q} بچا ہے؟', 'Please check: is about {q} of {f} left?'],
    'write_stock': ['Jitna bacha hai wo likhein. Kuch nahi to 0.', 'جتنا بچا ہے وہ لکھیں۔ کچھ نہیں تو 0۔', 'Write what is left. Write 0 if nothing.'],
  };
}
