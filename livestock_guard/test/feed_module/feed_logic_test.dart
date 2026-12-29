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

  test('need of one Sahiwal cow with 10 litres', () {
    final n = FeedNeeds.one(const HerdGroup(type: 'sahiwal', count: 1, milkLitres: 10));
    expect(n['wanda']! + n['cotton_cake']!, closeTo(4, 0.01)); // 10 / 2.5
    expect(n['green_fodder'], closeTo(31.5, 0.1));
    expect(n['wheat_straw'], closeTo(2.33, 0.02));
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

  test('one list of animals: the count comes from there, the milk from here', () {
    final counts = countAnimals([for (var i = 0; i < 3; i++) animal('Buffalo'), animal('Goat')], now);
    expect(counts, {'nili_ravi': 3, 'goat': 1});

    final untold = buildHerd(counts, const []);
    expect([for (final g in untold) (g.type, g.count, g.milkLitres)], [('nili_ravi', 3, 0.0), ('goat', 1, 0.0)]);

    final told = buildHerd(counts, const [MilkInfo(type: 'nili_ravi', milking: 2, litres: 8)]);
    expect([for (final g in told) (g.type, g.count, g.milkLitres)],
        [('nili_ravi', 2, 8.0), ('nili_ravi', 1, 0.0), ('goat', 1, 0.0)]);

    // An animal was sold: never more milking animals than there are.
    final sold = buildHerd({'nili_ravi': 1}, const [MilkInfo(type: 'nili_ravi', milking: 2, litres: 8)]);
    expect(sold.single.count, 1);
  });

  test('old herd records still tell the milk', () {
    final old = MilkInfo.fromMap('x', {'type': 'sahiwal', 'count': 5, 'milkLitres': 10});
    expect((old.milking, old.litres), (5, 10.0));
    expect(MilkInfo.fromMap('x', {'type': 'sahiwal', 'count': 5, 'milkLitres': 0}).milking, 0);
    final both = MilkInfo.of('sahiwal', [old, const MilkInfo(type: 'sahiwal', milking: 5, litres: 6)])!;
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
