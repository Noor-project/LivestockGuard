import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/prefs.dart';
import 'farm_animals.dart';
import 'feed_item.dart';
import 'feed_needs.dart';
import 'feed_service.dart';
import 'feed_text.dart';

/// Live copy of the farm's feed data. Screens listen to it with
/// ListenableBuilder, so one save updates the whole app at once.
class FeedStore extends ChangeNotifier {
  FeedStore._();
  static final FeedStore instance = FeedStore._();

  List<FeedItem> feeds = [];
  List<FeedEntry> purchases = [];
  List<FeedEntry> usage = [];

  /// From the Animals page, and what the farmer told here about their milk.
  List<FarmAnimal> animals = [];
  List<MilkInfo> milk = [];

  /// Worked out from these two.
  Map<String, int> counts = {};
  List<HerdGroup> herd = [];

  bool _feedsIn = false;
  bool _animalsIn = false;
  bool _milkIn = false;

  /// Feeds AND animals have arrived. With only one of them the first screen
  /// would show "add your animals" for a moment, also on a finished farm.
  bool get ready => _feedsIn && _animalsIn && _milkIn;
  bool blocked = false; // Firestore rules refused one of our collections
  bool failed = false;

  final List<StreamSubscription<Object?>> _subs = [];

  void start() {
    if (_subs.isNotEmpty) return;
    final s = FeedService.instance;
    s.onLateError = _problem;
    _listen(s.watchFeed(), (v) {
      feeds = v;
      _sort();
      _feedsIn = true;
      _settle();
    });
    _listen(s.watchPurchases(), (v) => purchases = v..sort((a, b) => b.date.compareTo(a.date)));
    _listen(s.watchAnimals(), (v) {
      animals = v;
      _animalsIn = true;
      _workOutHerd();
    });
    _listen(s.watchMilk(), (v) {
      milk = v;
      _milkIn = true;
      _workOutHerd();
    });
    if (_usageWanted) _loadUsage();
  }

  bool _usageWanted = false;

  /// The daily record grows every day, so it is loaded only for the screens
  /// that show it. Safe to call again and again.
  void needUsage() {
    if (_usageWanted) return;
    _usageWanted = true;
    if (_subs.isNotEmpty) _loadUsage();
  }

  void _loadUsage() => _listen(
      FeedService.instance.watchUsage(), (v) => usage = v..sort((a, b) => b.date.compareTo(a.date)));

  void _listen<T>(Stream<T> stream, void Function(T) save) {
    _subs.add(stream.listen((v) {
      save(v);
      notifyListeners();
    }, onError: _problem));
  }

  void _problem(Object e) {
    if (e.toString().contains('permission-denied')) {
      blocked = true;
    } else {
      failed = true;
    }
    notifyListeners();
  }

  void _workOutHerd() {
    counts = countAnimals(animals, DateTime.now());
    herd = buildHerd(counts, milk);
  }

  /// Calves that still live on milk; they are not counted.
  int get tooYoung {
    final now = DateTime.now();
    return animals.where((a) => a.feedKind(now) == null && (a.monthsOld(now) ?? 99) < FarmAnimal.milkFedMonths).length;
  }

  /// The feed that finishes first comes first.
  void _sort() {
    final now = DateTime.now();
    feeds.sort((a, b) {
      final d = (a.daysLeft(now) ?? 9999).compareTo(b.daysLeft(now) ?? 9999);
      return d != 0 ? d : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
  }

  /// Called when the app is opened again and every half hour, because the day
  /// may have changed.
  void tick() {
    _workOutHerd(); // calves grow up
    _sort();
    _settle();
    notifyListeners();
  }

  final Set<String> _settling = {};

  /// Brings the stock in Firestore up to today, once per feed.
  void _settle() {
    final now = DateTime.now();
    for (final f in feeds) {
      final due = f.dailyUse > 0 && (f.stockDate == null || f.daysPassed(now) > 0);
      if (!due || !_settling.add(f.id)) continue;
      FeedService.instance
          .settle(f.id)
          .catchError((Object e) => debugPrint('Stock update waits: $e')) // offline: tried again later
          .whenComplete(() => _settling.remove(f.id));
    }
  }

  /// Another farm: nothing of the old one may stay on the screen.
  Future<void> changeFarm() {
    feeds = [];
    purchases = [];
    usage = [];
    animals = [];
    milk = [];
    counts = {};
    herd = [];
    _feedsIn = false;
    _animalsIn = false;
    _milkIn = false;
    return restart();
  }

  int _run = 0;

  /// Used by the "Try again" button.
  Future<void> restart() async {
    final run = ++_run;
    final old = [..._subs];
    _subs.clear();
    blocked = false;
    failed = false;
    for (final s in old) {
      await s.cancel();
    }
    if (run != _run) return; // asked again in the meantime
    notifyListeners();
    if (FeedService.instance.farmId.isNotEmpty) start();
  }

  FeedItem? feedById(String id) {
    for (final f in feeds) {
      if (f.id == id) return f;
    }
    return null;
  }

  // ---------- Numbers the screens show ----------

  List<FeedItem> get lowFeeds {
    final now = DateTime.now();
    return feeds.where((f) => f.isLow(now)).toList();
  }

  /// One feed at a time for the weekly question, longest unchecked first.
  FeedItem? get toCheck {
    final now = DateTime.now();
    final due = feeds.where((f) => f.needsCheck(now)).toList()
      ..sort((a, b) => (a.checkedDate ?? DateTime(2000)).compareTo(b.checkedDate ?? DateTime(2000)));
    return due.isEmpty ? null : due.first;
  }

  double get dailyKg => feeds.fold(0, (s, f) => s + f.dailyKg);

  /// Only wanda, khal or maize is left. Without fodder or straw the animals
  /// get ill, so the farmer is warned. His own feeds may be fodder: no warning.
  bool get noRoughage {
    final now = DateTime.now();
    final left = feeds.where((f) => f.canGive(now));
    return herd.isNotEmpty && left.isNotEmpty && left.every((f) => f.feedKind?.rough == false);
  }

  /// Kind -> kg becomes feed id -> kg. Two entries of the same kind share it.
  Map<String, double> _toFeeds(Map<String, double> byKind, List<FeedItem> from) {
    final out = <String, double>{};
    for (final f in from) {
      if (f.feedKind == null) continue; // the farmer's own feed: only he knows
      final same = from.where((x) => x.kind == f.kind).length;
      out[f.id] = easyKg((byKind[f.kind] ?? 0) / same);
    }
    return out;
  }

  bool _differs(Map<String, double> plan) => plan.entries.any((e) {
        final now = feedById(e.key)?.dailyKg ?? 0;
        final gap = (e.value - now).abs();
        return gap > 0.5 && gap > now * 0.05;
      });

  /// What the animals need, spread over the feeds the farmer keeps.
  Map<String, double> get needKg {
    if (herd.isEmpty) return const {};
    final kinds = {for (final f in feeds) if (f.feedKind != null) f.kind};
    return _toFeeds(FeedNeeds.fit(FeedNeeds.farm(herd), kinds), feeds);
  }

  /// True while the daily amounts are the ones worked out from the animals.
  bool get followsNeed => !_differs(needKg);

  String get _herdKey => [
        FeedService.instance.farmId,
        for (final g in herd) '${g.type}:${g.count}:${g.milkLitres}',
      ].join('|');

  /// The animals or their milk have changed, and the daily amounts have not.
  bool get amountsOutdated =>
      herd.isNotEmpty && dailyKg > 0 && !followsNeed && Prefs.herdSeen.value != _herdKey;

  /// The farmer wants his own amounts for these animals: do not ask again.
  void keepAmounts() {
    Prefs.setHerdSeen(_herdKey);
    notifyListeners();
  }

  List<FeedEntry> historyOf(String feedId) =>
      [...purchases, ...usage].where((e) => e.feedItemId == feedId).toList()..sort((a, b) => b.date.compareTo(a.date));

  FeedEntry? lastPurchase(String feedId) {
    for (final p in purchases) {
      if (p.feedItemId == feedId) return p;
    }
    return null;
  }

  /// The day stock was last added, by a purchase or by hand.
  DateTime? addedOn(FeedItem f) {
    final bought = lastPurchase(f.id)?.date;
    final written = f.addedDate;
    if (bought == null || written == null) return bought ?? written;
    return bought.isAfter(written) ? bought : written;
  }
}
