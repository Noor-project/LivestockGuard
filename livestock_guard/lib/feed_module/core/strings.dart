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

  static String f(String key, Map<String, Object> values) => line(_fill(t(key), values));

  /// Keeps an Urdu line with numbers in it in the right order, also on a page
  /// that runs from left to right (Unicode: right-to-left isolate).
  static String line(String text) => lang.value == 'ur' ? '\u2067$text\u2069' : text;

  /// The same for a date or an English part inside an Urdu line.
  static String latin(String text) => lang.value == 'ur' ? '\u2066$text\u2069' : text;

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
    'no_farm_title': ['Abhi koi farm nahi', 'ابھی کوئی فارم نہیں', 'No farm yet'],
    'no_farm_text': ['Feed ka hisab farm ke sath chalta hai. Pehle apna farm banayein.', 'چارے کا حساب فارم کے ساتھ چلتا ہے۔ پہلے اپنا فارم بنائیں۔', 'The feed belongs to a farm. Set up your farm first.'],
    'make_farm': ['Farm banayein', 'فارم بنائیں', 'Set up farm'],
    'slow_net': ['Internet slow hai. Thora intezar karein.', 'انٹرنیٹ سست ہے۔ تھوڑا انتظار کریں۔', 'The internet is slow. Please wait a little.'],
    'blocked': ['Data nahi khul saka. Profile se logout kar ke dobara login karein.', 'ڈیٹا نہیں کھل سکا۔ پروفائل سے لاگ آؤٹ کر کے دوبارہ لاگ ان کریں۔', 'Your data could not be opened. Log out on the Profile page and log in again.'],
    'undo': ['Wapas lein', 'واپس لیں', 'Undo'],
    'undone': ['Khareedari hata di gayi.', 'خریداری ہٹا دی گئی۔', 'The purchase was removed.'],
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
    'sahiwal_many': ['Gayen', 'گائیں', 'Cows'],
    'crossbred_many': ['Cross-bred gayen', 'کراس نسل گائیں', 'Cross-bred cows'],
    'nili_ravi_many': ['Bhainsein', 'بھینسیں', 'Buffaloes'],
    'calf_many': ['Bachre / bachriyan', 'بچھڑے / بچھڑیاں', 'Cow calves'],
    'kundi_many': ['Kundi bhainsein', 'کنڈی بھینسیں', 'Kundi buffaloes'],
    'buffalo_calf_many': ['Katre / katriyan', 'کٹڑے / کٹڑیاں', 'Buffalo calves'],
    'bull_many': ['Bail / sand (nar)', 'بیل / سانڈ (نر)', 'Bulls (male)'],
    'buffalo_bull_many': ['Bhainse (nar)', 'بھینسے (نر)', 'Buffalo bulls (male)'],
    'goat_many': ['Bakriyan', 'بکریاں', 'Goats'],
    'sheep_many': ['Bherein', 'بھیڑیں', 'Sheep'],
    'add_animals': ['Janwar shamil karein', 'جانور شامل کریں', 'Add animals'],
    'no_animals_title': ['Abhi koi janwar nahi', 'ابھی کوئی جانور نہیں', 'No animals yet'],
    'no_animals_text': ['Neeche Janwar wale page par shamil karein. Chare ka hisaab khud ban jayega.', 'نیچے جانوروں والے صفحے پر شامل کریں۔ چارے کا حساب خود بن جائے گا۔', 'Add them on the Animals page below. The feed is then worked out by itself.'],
    'setup_title': ['Aapke paas kitni feed hai?', 'آپ کے پاس کتنا چارہ ہے؟', 'How much feed do you have?'],
    'setup_hint': ['Rozana ki zaroorat app ne nikal li hai. Aap sirf apna stock likhein. Jo nahi hai us mein 0 rehne dein.', 'روزانہ کی ضرورت ایپ نے نکال لی ہے۔ آپ صرف اپنا اسٹاک لکھیں۔ جو نہیں ہے اس میں 0 رہنے دیں۔', 'The app has worked out the daily need. Just write your stock. Leave 0 for what you do not have.'],
    'need_line': ['Rozana {q} chahiye', 'روزانہ {q} چاہیے', 'Needs {q} per day'],
    'not_kept': ['Aap ke paas nahi, is liye save nahi hogi', 'آپ کے پاس نہیں، اس لیے محفوظ نہیں ہو گا', 'You have none, so it will not be saved'],
    'none_written': ['Kam az kam ek feed ka stock likhein', 'کم از کم ایک چارے کا اسٹاک لکھیں', 'Write the stock of at least one feed'],
    'must_buy': ['Stock nahi, khareedna hoga', 'اسٹاک نہیں، خریدنا ہو گا', 'No stock, you need to buy it'],
    'finish_setup': ['Mukammal karein', 'مکمل کریں', 'Finish'],
    'q_milk': ['Rozana kitna doodh deti hai?', 'روزانہ کتنا دودھ دیتی ہے؟', 'How much milk does it give per day?'],
    'q_gives_milk': ['Kya ye doodh deti hai?', 'کیا یہ دودھ دیتی ہے؟', 'Does it give milk?'],
    'no_birth': ['Paidaish ki tareekh nahi likhi. Bacha hai to Janwar mein likhein, phir ye yahan nahi aayega.', 'پیدائش کی تاریخ نہیں لکھی۔ بچہ ہے تو جانوروں میں لکھیں، پھر یہ یہاں نہیں آئے گا۔', 'No date of birth. If it is a calf, write the date in Animals and it will not come here.'],
    'gives_none': ['Ab doodh nahi deti', 'اب دودھ نہیں دیتی', 'It gives no milk now'],
    'no_milk': ['Doodh nahi', 'دودھ نہیں', 'No milk'],

    'herd': ['Doodh', 'دودھ', 'Milk'],
    'no_milky_title': ['Doodh wala koi janwar nahi', 'دودھ والا کوئی جانور نہیں', 'No milk animals'],
    'no_milky_text': ['Gaye ya bhains shamil karein to wo yahan nazar aayegi.', 'گائے یا بھینس شامل کریں تو وہ یہاں نظر آئے گی۔', 'Cows and buffaloes you add will show here.'],
    'herd_note': ['Aapki gaye aur bhainsein yahan khud aa jati hain. Batayein kaun kitna doodh deti hai, taake chara sahi bane.', 'آپ کی گائیں اور بھینسیں یہاں خود آ جاتی ہیں۔ بتائیں کون کتنا دودھ دیتی ہے، تاکہ چارہ صحیح بنے۔', 'Your cows and buffaloes come here by themselves. Tell how much milk each one gives, so the feed is right.'],
    'too_young': ['{n} chote bache {m} mahine se kam ke hain. Wo doodh par hain, is liye shamil nahi.', '{n} چھوٹے بچے {m} مہینے سے کم کے ہیں۔ وہ دودھ پر ہیں، اس لیے شامل نہیں۔', 'Calves under {m} months: {n}. They live on milk, so they are not counted.'],


    // Reminders
    'reminders': ['Yaad dehaniyan', 'یاد دہانیاں', 'Reminders'],
    'waiting': ['Baqi kaam', 'باقی کام', 'To do'],
    'done_word': ['Ho gaya', 'ہو گیا', 'Done'],

    // Home
    'todays_feed': ['Rozana ki miqdar', 'روزانہ کی مقدار', 'Daily amounts'],
    'feed_stock': ['Feed ka stock', 'چارے کا اسٹاک', 'Feed stock'],
    'stock_now': ['Abhi stock mein', 'ابھی اسٹاک میں', 'In stock now'],
    'need_all': ['Aaj ka zaroori chara', 'آج کا ضروری چارہ', 'Required feed for today'],
    'each_title': ['Har janwar ka chara', 'ہر جانور کا چارہ', 'Feed for each animal'],
    'kg_each': ['{q} har ek ko', 'ہر ایک کو {q}', '{q} each'],
    'milk_each': ['{n} litre doodh har ek ka', 'ہر ایک کا {n} لیٹر دودھ', '{n} litres of milk each'],
    'milk_one': ['{n} litre doodh', '{n} لیٹر دودھ', '{n} litres of milk'],
    'total_today': ['Aaj ka kul', 'آج کا کل', 'Total for today'],
    'change_daily': ['Rozana ki miqdar badlein', 'روزانہ کی مقدار بدلیں', 'Change daily amounts'],
    'add_stock': ['Stock shamil karein', 'اسٹاک شامل کریں', 'Add stock'],

    // Stock
    'add_feed': ['Feed shamil karein', 'چارہ شامل کریں', 'Add feed'],
    'edit_feed': ['Feed badlein', 'چارہ تبدیل کریں', 'Edit feed'],
    'no_low': ['Kisi feed ka stock kam nahi', 'کسی چارے کا اسٹاک کم نہیں', 'No feed is running low'],
    'no_feed_title': ['Abhi koi feed nahi', 'ابھی کوئی چارہ نہیں', 'No feed yet'],
    'no_feed_text': ['Jo feed aapke paas hai wo shamil karein. App batayegi ke kitne din chalegi.', 'جو چارہ آپ کے پاس ہے وہ شامل کریں۔ ایپ بتائے گی کہ کتنے دن چلے گا۔', 'Add the feed you have. The app tells you how many days it lasts.'],
    'give_today': ['Aaj kitna dalna hai', 'آج کتنا ڈالنا ہے', 'Give today'],
    'in_stock': ['Stock mein', 'اسٹاک میں', 'In stock'],
    'left_days': ['{d} din baqi', '{d} دن باقی', '{d} days left'],
    'finished': ['Khatam', 'ختم', 'Finished'],
    'not_needed': ['Hisab mein zaroorat nahi. Dete hain to rozana ki miqdar likhein.', 'حساب میں ضرورت نہیں۔ دیتے ہیں تو روزانہ کی مقدار لکھیں۔', 'Your animals do not need it. If you give it, write the daily amount.'],
    'write_daily': ['Rozana ki miqdar likhein', 'روزانہ کی مقدار لکھیں', 'Write the daily amount'],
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
    'delete_text': ['Feed aur us ka stock hat jayega. Ye wapas nahi aa sakta.', 'چارہ اور اس کا اسٹاک ہٹ جائے گا۔ یہ واپس نہیں آ سکتا۔', 'The feed and its stock will be removed. This cannot be undone.'],

    // Feed form
    'q_which': ['Kaunsi feed?', 'کون سا چارہ؟', 'Which feed?'],
    'feed_name': ['Feed ka naam', 'چارے کا نام', 'Feed name'],
    'have_feed': ['{f} pehle se maujood hai', '{f} پہلے سے موجود ہے', 'You already have {f}'],
    'added_already': ['Shamil hai', 'شامل ہے', 'Added'],
    'join_q': ['{f} {n} dafa likhi hai. Ek bana dein?', '{f} {n} بار لکھا ہے۔ ایک بنا دیں؟', '{f} is here {n} times. Make it one?'],
    'join_text': ['Dono ka stock aur rozana ki miqdar jama ho jayegi.', 'ان کا اسٹاک اور روزانہ کی مقدار جمع ہو جائے گی۔', 'The stock and the daily amounts are added up.'],
    'join_yes': ['Ek bana dein', 'ایک بنا دیں', 'Make it one'],
    'have_feed_text': ['Nayi khareedi hai to usi mein likhein.', 'نیا خریدا ہے تو اسی میں لکھیں۔', 'If you bought more, add it to that one.'],
    'own_title': ['Apni feed ka naam likhein', 'اپنے چارے کا نام لکھیں', 'Write the name of your feed'],
    'own_hint': ['Phir unit aur rozana ki miqdar likhein, aur Save dabayein.', 'پھر یونٹ اور روزانہ کی مقدار لکھیں، اور محفوظ کریں دبائیں۔', 'Then fill in the unit and the daily amount, and press Save.'],
    'own_example': ['Jaise: Choker', 'جیسے: چوکر', 'For example: Bran'],
    'q_like': ['Ye kis tarah ki feed hai?', 'یہ کس طرح کا چارہ ہے؟', 'What kind of feed is it?'],
    'like_hint': ['Phir baqi feeds ki miqdar is ke hisaab se kam ho jayegi.', 'پھر باقی چاروں کی مقدار اس کے حساب سے کم ہو جائے گی۔', 'The other feeds then go down to match it.'],
    'like_strong': ['Dana ya choker (wanda jaisi)', 'دانہ یا چوکر (ونڈے جیسا)', 'Grain or bran (like wanda)'],
    'like_green': ['Hara chara', 'ہرا چارہ', 'Green fodder'],
    'like_dry': ['Khushk (bhoosa jaisi)', 'خشک (بھوسے جیسا)', 'Dry (like straw)'],
    'like_needed': ['Pehle chunein ke ye kis tarah ki feed hai.', 'پہلے چنیں کہ یہ کس طرح کا چارہ ہے۔', 'First choose what kind of feed it is.'],
    'back_to_list': ['Feeds ki list par wapas', 'چاروں کی فہرست پر واپس', 'Back to feed list'],
    'name_needed': ['Feed chunein ya naam likhein.', 'چارہ چنیں یا نام لکھیں۔', 'Choose a feed or write its name.'],
    'choose_unit': ['Unit chunein', 'یونٹ چنیں', 'Choose the unit'],
    'unit_needed': ['Pehle unit chunein: kg, mann, bori…', 'پہلے یونٹ چنیں: کلو، من، بوری…', 'Choose the unit first: kg, mann, bag…'],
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
    'choose_weight': ['Pehle bori ka wazan chunein.', 'پہلے بوری کا وزن چنیں۔', 'Choose the weight first.'],
    'write_weight': ['Wazan kg mein likhein.', 'وزن کلو میں لکھیں۔', 'Write the weight in kg.'],
    'one_less': ['Ek kam', 'ایک کم', 'One less'],
    'one_more': ['Ek zyada', 'ایک زیادہ', 'One more'],
    'buy_tip': ['Jitni asal mein li, wohi likhein. (Mashwara: {q} se {d} din chalega)', 'جتنی اصل میں لی، وہی لکھیں۔ (مشورہ: {q} سے {d} دن چلے گا)', 'Write only what you really bought. (Suggestion: {q} lasts {d} days)'],
    'buy_save': ['{q} stock mein dalein', '{q} اسٹاک میں ڈالیں', 'Add {q} to stock'],
    'buy_saved': ['{f}: {q} stock mein aa gayi.', '{f}: {q} اسٹاک میں آ گیا۔', '{f}: {q} added to stock.'],
    'still_low': ['Ye kam hai, alert aata rahega.', 'یہ کم ہے، الرٹ آتا رہے گا۔', 'This is still low, so the alert keeps coming.'],
    'next_alert': ['Alert band. Dobara {d} din baad aayega.', 'الرٹ بند۔ دوبارہ {d} دن بعد آئے گا۔', 'Alert is off. It comes again in {d} days.'],
    'after_buy': ['Is ke baad stock: {q}', 'اس کے بعد اسٹاک: {q}', 'Stock after this: {q}'],
    'after_days': ['{d} din chalega', '{d} دن چلے گا', 'Lasts {d} days'],
    'total': ['Kul', 'کل', 'Total'],

    // Daily amounts
    'plan_title': ['Aaj poore farm ki feed', 'آج پورے فارم کا چارہ', "Daily amounts for the whole farm"],
    'plan_sub': ['Aapki {n} feeds mila kar, janwaron ki zaroorat ke mutabiq', 'آپ کے {n} چارے ملا کر، جانوروں کی ضرورت کے مطابق', 'Your {n} feeds together, to match what your animals need'],
    'auto_note': ['Janwar, doodh ya feed badle to ye miqdar khud badal jati hai. Stock bhi har din khud kam hota hai.', 'جانور، دودھ یا چارہ بدلے تو یہ مقدار خود بدل جاتی ہے۔ اسٹاک بھی ہر دن خود کم ہوتا ہے۔', 'These amounts change by themselves when your animals, milk or feeds change. The stock also goes down by itself every day.'],
    'use_need': ['Mere janwaron ki miqdar lagayein', 'میرے جانوروں کی مقدار لگائیں', 'Use the amounts for my animals'],
    'change_amount': ['Miqdar badlein', 'مقدار بدلیں', 'Change amounts'],
    'use_amount': ['Ye miqdar lagayein', 'یہ مقدار لگائیں', 'Use these amounts'],
    'estimate': ['Ye andaza hai. Nayi feed ya miqdar 7 se 10 din mein aahista badlein. Hamal ya bimari mein doctor se poochein.', 'یہ اندازہ ہے۔ نیا چارہ یا مقدار 7 سے 10 دن میں آہستہ بدلیں۔ حمل یا بیماری میں ڈاکٹر سے پوچھیں۔', 'This is an estimate. Change feed or amounts slowly over 7 to 10 days. Ask a vet for pregnant or sick animals.'],
    'no_rough': ['Sirf wanda, khal ya makai dena khatarnak hai. Pehle chara, silage ya bhoosa shamil karein.', 'صرف ونڈا، کھل یا مکئی دینا خطرناک ہے۔ پہلے چارہ، سائیلیج یا بھوسہ شامل کریں۔', 'Feeding only wanda, cake or maize is dangerous. Add fodder, silage or straw first.'],
    'need_animals': ['App ko hisab ke liye aapke janwar chahiye.', 'ایپ کو حساب کے لیے آپ کے جانور چاہییں۔', 'The app needs your animals to work this out.'],

    // Milk
    'milk_feed_title': ['Doodh ke liye feed', 'دودھ کے لیے چارہ', 'Feed for milk'],
    'which_more': ['Kaunsi feed doodh zyada barhati hai', 'کون سا چارہ دودھ زیادہ بڑھاتا ہے', 'Which feed raises milk most'],
    'p_top': ['Sab se zyada', 'سب سے زیادہ', 'Most'],
    'p_high': ['Zyada', 'زیادہ', 'High'],
    'p_mid': ['Darmiyana', 'درمیانہ', 'Medium'],
    'p_low': ['Kam', 'کم', 'Low'],
    'not_have': ['aap ke stock mein nahi', 'آپ کے اسٹاک میں نہیں', 'not in your stock'],
    'mix_needed': ['Sirf taaqatwar feed na dein. Kam az kam aadhi khushk khuraak chara, silage ya bhoosa ho, warna janwar beemar ho sakta hai.', 'صرف طاقتور چارہ نہ دیں۔ کم از کم آدھی خشک خوراک سبز چارہ، سائیلیج یا بھوسہ ہو، ورنہ جانور بیمار ہو سکتا ہے۔', 'Never give strong feed alone. At least half of the dry feed must be fodder, silage or straw, or the animal can get ill.'],
    'milk_note': ['Ye taaqat ke hisab se aam andaza hai. Khal protein bhi deti hai. Nasal, sehat aur mausam se farq parta hai. Feed aahista badlein aur doctor se poochein.', 'یہ طاقت کے حساب سے عام اندازہ ہے۔ کھل پروٹین بھی دیتی ہے۔ نسل، صحت اور موسم سے فرق پڑتا ہے۔ چارہ آہستہ بدلیں اور ڈاکٹر سے پوچھیں۔', 'A general estimate by energy. Khal also gives protein. Breed, health and weather make a difference. Change feed slowly and ask a vet.'],

    // Alert days
    'q_warn': ['Kitne din pehle alert aaye?', 'کتنے دن پہلے الرٹ آئے؟', 'How many days before should the alert come?'],
    'warn_tip': ['Ye sari feeds ke liye hai.', 'یہ سارے چاروں کے لیے ہے۔', 'This is for all your feeds.'],
    'n_days': ['{d} din', '{d} دن', '{d} days'],
    'one_day': ['1 din', 'ایک دن', '1 day'],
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
    'ask_alerts': ['Notification aur alert ki ijazat dein?', 'نوٹیفکیشن اور الرٹ کی اجازت دیں؟', 'Allow notifications and alerts?'],
    'ask_alerts_text': [
      'Feed khatam hone se pehle aur vaccine ke din phone aapko batayega, app band ho to bhi.',
      'چارہ ختم ہونے سے پہلے اور ویکسین کے دن فون آپ کو بتائے گا، ایپ بند ہو تو بھی۔',
      'Your phone tells you before feed runs out and when a vaccination is due, even when the app is closed.'
    ],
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
