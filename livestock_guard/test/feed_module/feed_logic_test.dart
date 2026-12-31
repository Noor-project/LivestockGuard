// The path works in every app, whatever its name in pubspec.yaml is.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/feed_module/core/prefs.dart';
import '../../lib/feed_module/core/strings.dart';
import '../../lib/feed_module/features/alerts/farm_alert.dart';
import '../../lib/feed_module/features/alerts/reminder_sync.dart';
import '../../lib/feed_module/features/alerts/vaccine_record.dart';
import '../../lib/feed_module/features/feed/alarm_plan.dart';
import '../../lib/feed_module/features/feed/farm_animals.dart';
import '../../lib/feed_module/features/feed/feed_constants.dart';
import '../../lib/feed_module/features/feed/feed_item.dart';
import '../../lib/feed_module/features/feed/animal_kinds.dart';
import '../../lib/feed_module/features/feed/feed_needs.dart';
import '../../lib/feed_module/features/feed/feed_store.dart';
import '../../lib/feed_module/features/feed/feed_text.dart';

final now = DateTime(2026, 12, 23, 8);

FeedItem _feed(double stock, {double daily = 10, int warn = 5, DateTime? date}) =>
    FeedItem(id: 'w', name: 'Wanda', unit: 'kg', currentStock: stock, dailyUse: daily, warnDays: warn, stockDate: date);

const herd = [
  HerdGroup(type: 'sahiwal', count: 5, milkLitres: 10),
  HerdGroup(type: 'nili_ravi', count: 2, milkLitres: 10),
  HerdGroup(type: 'goat', count: 10),
];

void main() {
  test('mann and kg', () {
    S.lang.value = 'en';
    Prefs.mann.value = true;
    expect(fmtQty(284, 'kg'), '7 mann 4 kg');
    expect(fmtQty(80, 'kg'), '2 mann');
    expect(fmtQty(28, 'kg'), '28 kg');
    Prefs.mann.value = false;
    expect(fmtQty(284, 'kg'), '284 kg');
  });

  // 8 bags of 50 kg, 1 bag a day, alert at 5 days.
  FeedItem bags(double stock) =>
      FeedItem(id: 'b', name: 'Wanda', unit: 'bag', currentStock: stock, dailyUse: 1, kgPerUnit: 50, stockDate: now);

  test('only what was bought goes into the stock', () {
    final few = bags(2).afterBuying(1, 50, now); // the suggestion is 13, he took 1
    expect(few.stock, 3);
    expect(few.days, 3); // still low, so the alert goes on
    expect(bags(2).buyAmount(now), 13);
    expect(bags(2).afterBuying(10, 50, now).days, 12);
  });

  test('bags with another weight', () {
    expect(bags(2).afterBuying(5, 40, now).stock, 6); // 200 kg = 4 bags of 50 kg
    expect(bags(2).buyAmount(now, kgOfOne: 25), 26);
    // The same 650 kg, bought in other units.
    expect(bags(2).buyAmount(now, kgOfOne: 1, inUnit: 'kg'), 650);
    expect(bags(2).buyAmount(now, kgOfOne: 40, inUnit: 'mann'), 17);
    expect(bags(2).buyAmount(now, kgOfOne: 1000, inUnit: 'ton'), 0.7);
    expect(bags(2).afterBuying(5, 40, now).stock, 6);
  });

  test('weight of bags is shown', () {
    S.lang.value = 'en';
    expect(fmtStock(bags(8), now), '8 bags (400 kg)');
    final e = FeedEntry(
        id: 'p', feedItemId: 'b', quantity: 4, date: now, isPurchase: true, boughtQty: 5, boughtKg: 40, boughtUnit: 'bag');
    expect(fmtBought(e, bags(8)), '5 bags × 40 kg = 200 kg');
    expect(e.amountIn(bags(8)), 4);
    // Kept as 12 bags of 50 kg, but the farmer bought bags of 25 kg.
    final small = FeedItem(id: 'b', name: 'W', unit: 'bag', currentStock: 12, dailyUse: 1, kgPerUnit: 50, bagKg: 25, stockDate: now);
    expect(fmtStock(small, now), '24 bags (600 kg)');
    expect(fmtQty(1, 'bag'), '1 bag');
    expect(fmtIn(12, small, 40), '15 bags (600 kg)');
    // Never told how heavy a bag is: ask, do not guess.
    const fresh = FeedItem(id: 'n', name: 'W', unit: 'bag', currentStock: 0, dailyUse: 1, kgPerUnit: 50);
    expect(bagKnown(fresh), false);
    expect(bagKnown(small), true);
    expect(bagKnown(bags(8)), true);
  });

  test('stock question once a week', () {
    FeedItem f(DateTime? d) => FeedItem(id: 'a', name: 'x', unit: 'kg', currentStock: 100, dailyUse: 1, checkedDate: d);
    expect(f(DateTime(2026, 12, 17)).needsCheck(now), false);
    expect(f(DateTime(2026, 12, 16)).needsCheck(now), true);
    expect(f(null).needsCheck(now), true);
  });

  test('feed names follow the language, own names stay', () {
    const ready = FeedItem(id: 'a', name: 'Bhoosa', unit: 'kg', currentStock: 1, kind: 'wheat_straw');
    const own = FeedItem(id: 'b', name: 'Mera chokar', unit: 'kg', currentStock: 1);
    S.lang.value = 'ur';
    expect(ready.name, 'بھوسہ');
    S.lang.value = 'en';
    expect(ready.name, 'Wheat straw (Bhusa)');
    expect(own.name, 'Mera chokar');
  });

  test('the same feed is known by every name', () {
    for (final name in ['Wanda', 'wanda (mixed feed)', 'Mixed feed']) {
      expect(FeedItem.guessKind(name), 'wanda');
    }
    expect(FeedItem.guessKind('wheat straw'), 'wheat_straw');
    expect(FeedItem.guessKind('Bhusa'), 'wheat_straw');
    expect(FeedItem.guessKind('Choker'), '');
  });

  test('a feed that was saved twice is found', () {
    FeedItem f(String id, String name, String kind) => FeedItem(id: id, name: name, unit: 'kg', currentStock: 1, kind: kind);
    final store = FeedStore.instance;
    store.feeds = [f('a', 'Wanda', 'wanda'), f('b', 'Khal', 'cotton_cake'), f('c', 'Wanda', 'wanda')];
    expect([for (final x in store.savedTwice) x.id], ['a', 'c']);
    store.feeds = [f('a', 'Wanda', 'wanda'), f('b', 'Choker', ''), f('c', 'Dana', '')];
    expect(store.savedTwice, isEmpty);
    store.feeds = [];
  });

  test('need of one Sahiwal cow with 10 litres', () {
    final n = FeedNeeds.one(const HerdGroup(type: 'sahiwal', count: 1, milkLitres: 10));
    expect(n['wanda']! + n['cotton_cake']!, closeTo(4, 0.01)); // 10 / 2.5
    expect(n['green_fodder'], closeTo(31.5, 0.1));
    expect(n['wheat_straw'], closeTo(2.33, 0.02));
  });

  test('the photo of an animal comes from the Animals page', () {
    expect(FarmAnimal.fromMap({'species': 'Cattle', 'imageUrl': 'https://x/a.jpg'}).photo, 'https://x/a.jpg');
    expect(FarmAnimal.fromMap({'species': 'Cattle', 'imageUrl': null}).photo, '');
  });

  test('what each animal gets adds up to the daily amounts', () {
    FeedItem f(String kind, double daily, {String like = ''}) =>
        FeedItem(id: '$kind-$like', name: kind, unit: 'kg', currentStock: 1, kind: kind, like: like, dailyUse: daily);
    final feeds = [f('silage', 67), f('wheat_straw', 17), f('wanda', 18), f('', 9, like: 'wanda'), f('', 4)];
    final each = FeedNeeds.share(herd, feeds);
    var total = 0.0;
    for (final (i, g) in herd.indexed) {
      total += g.count * each[i].values.fold<double>(0, (kg, v) => kg + v);
    }
    expect(total, closeTo(115, 0.001));
    expect(each[0]['wanda-']!, greaterThan(each[2]['wanda-']!)); // a cow with milk, a goat
    // Every kind of animal has a word for one and for many.
    for (final k in kAnimalKinds) {
      expect(S.all(k.key).length, 3);
      expect(S.all('${k.key}_many').length, 3);
    }
  });

  test('a cow without milk needs less wanda and no khal', () {
    final dry = FeedNeeds.one(const HerdGroup(type: 'sahiwal', count: 1));
    expect(dry['wanda'], 1);
    expect(dry['cotton_cake'], 0);
  });

  test('buffaloes and their calves', () {
    final kundi = FeedNeeds.one(const HerdGroup(type: 'kundi', count: 1, milkLitres: 8));
    final nili = FeedNeeds.one(const HerdGroup(type: 'nili_ravi', count: 1, milkLitres: 8));
    expect(kundi['wanda']! + kundi['cotton_cake']!, closeTo(4, 0.01)); // 8 / 2
    expect(kundi['green_fodder']!, lessThan(nili['green_fodder']!)); // smaller animal
    for (final type in ['bull', 'buffalo_bull']) {
      expect(animalKindOf(type).givesMilk, false);
      final male = FeedNeeds.one(HerdGroup(type: type, count: 1));
      expect(male['wanda'], 2);
      expect(male['cotton_cake'], 0);
    }
    for (final type in ['calf', 'buffalo_calf']) {
      expect(FeedNeeds.one(HerdGroup(type: type, count: 1))['wanda'], 1.5);
    }
  });

  test('need of the whole farm', () {
    final n = FeedNeeds.farm(herd);
    expect(n['green_fodder']!.round(), 284);
    expect(n['wanda']!.round(), 28);
    expect(n['wheat_straw']!.round(), 21);
    expect(n['cotton_cake'], closeTo(4.5, 0.01));
  });

  test('missing feeds are covered by the nearest one', () {
    final n = FeedNeeds.farm(herd);
    final fit = FeedNeeds.fit(n, {'silage', 'wanda'});
    expect(fit.keys.toSet(), {'silage', 'wanda'});
    expect(fit['silage']! * 0.35, closeTo(n['green_fodder']! * 0.2 + n['wheat_straw']! * 0.9, 0.01));
  });

  test('daily amounts follow the animals by themselves', () {
    expect(followNeed(8.5, 8.5, 12), 12); // one more buffalo
    expect(followNeed(8.5, 8.5, 0), 0); // no milk any more: no khal
    expect(followNeed(0, 0, 3), 3); // needed for the first time
    expect(followNeed(7, null, 9), 9); // old record
    expect(followNeed(11, 10, 20), 22); // he gives a tenth more, also now
    expect(followNeed(0, 5, 8), 0); // he does not give it at all
    expect(followNeed(2, 0, 3), 3); // it was an extra, now it is part of the ration
  });

  test('days left and low', () {
    expect(_feed(50).daysLeft(now), 5);
    expect(_feed(50).isLow(now), true);
    expect(_feed(60).isLow(now), false);
    expect(_feed(60, warn: 7).isLow(now), true); // farmer chose more days
    expect(_feed(50, warn: 3).isLow(now), false); // farmer chose fewer days
  });

  test('stock goes down by itself every day', () {
    final f = _feed(100, date: DateTime(2026, 12, 20));
    expect(f.daysPassed(now), 3); // 20, 21 and 22 December
    expect(f.stockNow(now), 70);
    expect(f.eatenDays(now).map((e) => e.day.day), [20, 21, 22]);
    expect(_feed(100, date: DateTime(2026, 12, 23)).stockNow(now), 100); // same day
  });

  test('without animals the stock stays the same', () {
    final f = _feed(100, date: DateTime(2026, 12, 20)).countedFrom(now);
    expect(f.stockNow(now), 100);
    expect(f.eatenDays(now), isEmpty);
    expect(f.dailyUse, 10);
  });

  /// Dry weight of all feeds together.
  double dryOf(Map<String, double> kg) =>
      kg.entries.fold(0, (sum, e) => sum + e.value * feedKindOf(e.key)!.dry);

  test('one more feed makes the others less, the whole stays the same', () {
    final need = FeedNeeds.farm(herd);
    const four = {'green_fodder', 'wanda', 'wheat_straw', 'cotton_cake'};
    final before = FeedNeeds.fit(need, four);
    final maize = FeedNeeds.fit(need, {...four, 'maize'});
    expect(maize['maize']!, greaterThan(0));
    expect(maize['wanda']!, lessThan(before['wanda']!));
    expect(maize['cotton_cake']!, lessThan(before['cotton_cake']!));
    expect(maize['green_fodder'], closeTo(before['green_fodder']!, 0.01)); // another kind of feed
    final silage = FeedNeeds.fit(need, {...four, 'silage'});
    expect(silage['green_fodder'], closeTo(before['green_fodder']! / 2, 0.01));
    for (final have in [four, {...four, 'maize'}, {...four, 'silage'}, {'wheat_straw', 'maize'}, {'green_fodder'}, {'silage', 'cotton_cake'}]) {
      expect(dryOf(FeedNeeds.fit(need, have)), closeTo(dryOf(need), 0.01));
    }
  });

  test('his own feed counts too', () {
    final need = FeedNeeds.farm(herd);
    const have = {'green_fodder', 'wanda', 'wheat_straw'};
    final before = FeedNeeds.fit(need, have);
    final bran = FeedNeeds.fit(need, have, own: {'wanda': 5}); // 5 kg of bran
    expect(bran['wanda'], closeTo(before['wanda']! - 5, 0.01));
    expect(bran['green_fodder'], closeTo(before['green_fodder']!, 0.01));
    final grass = FeedNeeds.fit(need, have, own: {'green_fodder': 100});
    expect(grass['green_fodder'], closeTo(before['green_fodder']! - 100, 0.01));
    final much = FeedNeeds.fit(need, have, own: {'wanda': 999});
    expect(much['wanda'], 0); // never below zero
  });

  test('strong feeds help the milk more than straw', () {
    double power(String kind) => feedKindOf(kind)!.milkPower;
    expect(power('maize'), 1);
    expect(power('wanda') > power('green_fodder'), true);
    expect(power('green_fodder') > power('wheat_straw'), true);
  });

  test('stock never goes below zero', () {
    final f = _feed(25, date: DateTime(2026, 12, 1));
    expect(f.stockNow(now), 0);
    expect(f.daysLeft(now), 0);
    expect(f.eatenDays(now).map((e) => e.quantity), [10, 10, 5]);
  });

  test('phone alert starts on the chosen day', () {
    expect(firstAlertDay(_feed(200), now), DateTime(2027, 1, 7)); // 20 days left, alert at 5
    expect(emptyDay(_feed(200), now), DateTime(2027, 1, 12));
    expect(firstAlertDay(_feed(20), now), DateTime(2026, 12, 23));
    final plan = jsonDecode(buildAlarmPlan([_feed(200), _feed(5, daily: 0)], now)) as Map<String, dynamic>;
    expect((plan['alarms'] as List).length, 1);
  });

  VaccineRecord dose(String id, {DateTime? due, bool done = false, String tag = 'C12', String name = 'FMD'}) =>
      VaccineRecord(
          id: id,
          animalTag: tag,
          vaccineName: name,
          dateGiven: DateTime(2026, 6, 1),
          nextDueDate: due,
          courseCompleted: done);

  test('vaccination alert starts 5 days before and goes on until it is given', () {
    List<String> at(DateTime day, List<VaccineRecord> all) => [for (final r in dueVaccines(all, day)) r.id];
    final r = dose('a', due: DateTime(2026, 12, 28));
    expect(at(DateTime(2026, 12, 22), [r]), isEmpty); // 6 days before
    expect(at(DateTime(2026, 12, 23), [r]), ['a']); // 5 days before
    expect(at(DateTime(2026, 12, 28), [r]), ['a']); // the day itself
    expect(at(DateTime(2027, 1, 10), [r]), ['a']); // late, still not given
    expect(at(DateTime(2026, 12, 28), [dose('a', due: DateTime(2026, 12, 28), done: true)]), isEmpty);
    expect(at(DateTime(2026, 12, 28), [dose('a')]), isEmpty); // no next dose
  });

  test('the card counts vaccines as the Home page does: late, today and the next 3 days', () {
    int count(DateTime due, {bool done = false}) => countDue([dose('a', due: due, done: done)], now);
    expect(count(DateTime(2026, 12, 20)), 1);
    expect(count(DateTime(2026, 12, 23)), 1);
    expect(count(DateTime(2026, 12, 26)), 1);
    expect(count(DateTime(2026, 12, 27)), 0);
    expect(count(DateTime(2026, 12, 20), done: true), 0);
  });

  FarmAnimal animal(String species, {String sex = 'Female', String breed = '', DateTime? birth}) =>
      FarmAnimal(species: species, sex: sex, breed: breed, birth: birth);

  test('animals of the Animals page become the right kind', () {
    expect(animal('Cattle').feedKind(now), 'sahiwal');
    expect(animal('Cattle', breed: 'Holstein Friesian').feedKind(now), 'crossbred');
    expect(animal('Cattle', sex: 'Male').feedKind(now), 'bull');
    expect(animal('Buffalo').feedKind(now), 'nili_ravi');
    expect(animal('Buffalo', breed: 'Kundi').feedKind(now), 'kundi');
    expect(animal('Buffalo', birth: DateTime(2026, 3, 1)).feedKind(now), 'buffalo_calf');
    expect(animal('Cattle', birth: DateTime(2026, 10, 1)).feedKind(now), isNull); // lives on milk
    expect(animal('Cattle', birth: DateTime(2025, 12, 23)).feedKind(now), 'sahiwal'); // one year old today
    expect(animal('Goat', sex: 'Male').feedKind(now), 'goat');
    expect(animal('').feedKind(now), isNull);
  });

  List<(String, int, double)> herdOf(List<FarmAnimal> animals, List<MilkInfo> milk) =>
      [for (final g in buildHerd(animals, milk, now)) (g.type, g.count, g.milkLitres)];
  FarmAnimal buffalo(String id, {String sex = 'Female'}) => FarmAnimal(id: id, name: id, species: 'Buffalo', sex: sex);
  MilkInfo gives(String id, double litres) =>
      MilkInfo(animalId: id, type: 'nili_ravi', milking: litres > 0 ? 1 : 0, litres: litres);

  test('every animal has its own milk', () {
    final farm = [buffalo('a'), buffalo('b'), buffalo('c'), animal('Goat')];
    expect(herdOf(farm, const []), [('nili_ravi', 3, 0.0), ('goat', 1, 0.0)]);
    expect(herdOf(farm, [gives('a', 10), gives('b', 8), gives('c', 0)]),
        [('nili_ravi', 1, 10.0), ('nili_ravi', 1, 8.0), ('nili_ravi', 1, 0.0), ('goat', 1, 0.0)]);
    // The page shows who is in each group.
    expect([for (final g in buildHerd(farm.take(3).toList(), [gives('a', 10), gives('c', 10)], now)) g.ids], [['a', 'c'], ['b']]);
    // The same milk is one group; a sold animal does not count any more.
    expect(herdOf([buffalo('a'), buffalo('b')], [gives('a', 9), gives('b', 9), gives('sold', 9)]), [('nili_ravi', 2, 9.0)]);
  });

  test('males and calves are not asked for milk', () {
    final farm = [buffalo('b'), buffalo('a'), buffalo('m', sex: 'Male'), animal('Goat'), animal('Buffalo', birth: DateTime(2026, 3, 1))];
    expect([for (final a in milkAnimals(farm, now)) a.id], ['a', 'b']);
    // Females come in when they are 2 years old. Before that they eat, but
    // nobody asks for milk, and an old "2 give milk" is never put on them.
    FarmAnimal born(DateTime d) => animal('Buffalo', birth: d);
    expect(milkAnimals([born(DateTime(2026, 7, 10)), born(DateTime(2026, 1, 10))], now), isEmpty);
    expect(milkAnimals([born(DateTime(2025, 1, 10))], now), isEmpty);
    expect(milkAnimals([born(DateTime(2024, 12, 10))], now).length, 1);
    const old = MilkInfo(type: 'nili_ravi', milking: 2, litres: 10);
    expect([for (final g in buildHerd([buffalo('a'), born(DateTime(2025, 1, 10))], const [old], now)) (g.count, g.milkLitres)],
        [(1, 10.0), (1, 0.0)]);
  });

  test('old records per kind count until every animal is told', () {
    final old = MilkInfo.fromMap('x', {'type': 'nili_ravi', 'milking': 2, 'milkLitres': 10});
    final farm = [buffalo('a'), buffalo('b'), buffalo('c')];
    expect(herdOf(farm, [old]), [('nili_ravi', 2, 10.0), ('nili_ravi', 1, 0.0)]);
    expect(herdOf(farm, [old, gives('a', 12)]), [('nili_ravi', 1, 12.0), ('nili_ravi', 1, 10.0), ('nili_ravi', 1, 0.0)]);
    expect(herdOf(farm, [old, gives('a', 12), gives('b', 10), gives('c', 5)]),
        [('nili_ravi', 1, 12.0), ('nili_ravi', 1, 10.0), ('nili_ravi', 1, 5.0)]);
    expect(herdOf([buffalo('a')], [old]), [('nili_ravi', 1, 10.0)]); // never more than there are
    final oldest = MilkInfo.fromMap('y', {'type': 'sahiwal', 'count': 5, 'milkLitres': 10});
    expect((oldest.milking, oldest.litres), (5, 10.0));
    expect(MilkInfo.fromMap('y', {'type': 'sahiwal', 'count': 5, 'milkLitres': 0}).milking, 0);
    final both = MilkInfo.ofKind('sahiwal', [oldest, const MilkInfo(type: 'sahiwal', milking: 5, litres: 6)])!;
    expect((both.milking, both.litres), (10, 8.0));
  });

  test('fodder from the own field has no stock, no days left and no alert', () {
    final f = FeedItem(
        id: 'g', name: 'Chara', unit: 'mann', currentStock: 0, dailyUse: 2, stockDate: DateTime(2026, 12, 1), fromField: true);
    expect(f.daysLeft(now), isNull);
    expect(f.isLow(now), isFalse);
    expect(f.needsCheck(now), isFalse);
    expect(f.eatenDays(now), isEmpty);
    expect(f.canGive(now), isTrue);
  });

  test('done reminders, the newest first', () {
    ReminderRow row(String title, bool active, int day) =>
        ReminderRow(title: title, dueDate: null, active: active, doneAt: DateTime(2026, 12, day));
    expect([for (final r in doneRows([row('a', false, 1), row('b', true, 2), row('c', false, 3)])) r.title], ['c', 'a']);
  });

  test('a deleted feed is not shown as done', () {
    ReminderRow row(String id) => ReminderRow(title: id, dueDate: null, active: false, sourceId: id);
    expect([for (final r in doneRows([row('gone'), row('w')], exists: (r) => r.sourceId == 'w')) r.title], ['w']);
    expect(doneRows([row('gone')], exists: (_) => false), isEmpty);
  });

  test('no alert for the vaccination of a removed animal', () {
    final all = [
      dose('a', due: DateTime(2026, 12, 23)),
      dose('b', due: DateTime(2026, 12, 23), tag: 'G7'),
    ];
    expect([for (final r in vaccinesOfHerd(all, ['G7'])) r.id], ['b']);
    expect(vaccinesOfHerd(all, const []), isEmpty);
  });

  test('home page shows both kinds, the most urgent first', () {
    final list = buildAlerts(
        feeds: [_feed(30), _feed(200)],
        vaccines: [dose('a', due: DateTime(2026, 12, 20)), dose('b', due: DateTime(2026, 12, 28), tag: 'G7')],
        animalNames: {'C12': 'Cow 12'},
        now: now);
    expect(list.map((a) => a.type), ['vaccination', 'feed', 'vaccination']);
    expect(list[0].title('en'), 'Cow 12 - FMD');
    expect(list[0].subtitle('en'), 'Overdue by 3 days');
    expect(list[1].subtitle('en'), 'Only 3 days left');
    expect(list[2].title('en'), 'G7 - FMD'); // no name known: the tag
    expect(list[2].subtitle('en'), 'Due in 5 days');
  });

  test('reminders are opened once and closed when done', () {
    final a = buildAlerts(feeds: [_feed(30)], vaccines: const [], animalNames: const {}, now: now).single;
    final open = reminderChanges({}, [a], feedsIn: true, vaccinesIn: true);
    expect(open.open.length, 1);
    final row = ReminderRow(title: a.title('en'), dueDate: a.dueDate, active: true);
    final same = reminderChanges({'feed_w': row}, [a], feedsIn: true, vaccinesIn: true);
    expect(same.open.length + same.close.length, 0);
    expect(reminderChanges({'feed_w': row}, [], feedsIn: true, vaccinesIn: true).close, ['feed_w']);
    expect(reminderChanges({'vaccination_a': row}, [], feedsIn: true, vaccinesIn: false).close, isEmpty);
  });

  test('phone also rings for vaccinations', () {
    final plan = jsonDecode(buildAlarmPlan([], now, vaccines: [dose('a', due: DateTime(2027, 1, 10))])) as Map<String, dynamic>;
    final alarm = (plan['alarms'] as List).single as Map<String, dynamic>;
    expect(DateTime.fromMillisecondsSinceEpoch(alarm['from'] as int), DateTime(2027, 1, 5));
    expect(DateTime.fromMillisecondsSinceEpoch(alarm['empty'] as int), DateTime(2027, 1, 10));
  });

  test('numbers', () {
    expect(parseNum('1,000'), 1000);
    expect(parseNum('۲۵'), 25);
    expect(fmtNum(2.5), '2.5');
    expect(fmtNum(39.2), '39');
    expect(_feed(50).buyAmount(now), 100);
  });
}
