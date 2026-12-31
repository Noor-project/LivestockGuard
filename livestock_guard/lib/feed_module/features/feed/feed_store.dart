import 'dart:async';
import 'package:flutter/foundation.dart';
import 'farm_animals.dart';
import 'feed_constants.dart';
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
  List<FeedItem> _saved = []; // as they are in Firestore
  List<FeedEntry> purchases = [];
  List<FeedEntry> usage = [];

  /// From the Animals page, and what the farmer told here about their milk.
  List<FarmAnimal> animals = [];
  List<MilkInfo> milk = [];

  /// Worked out from these two.
  List<HerdGroup> herd = [];

  bool _feedsIn = false;
  bool _animalsIn = false;
  bool _milkIn = false;

  /// Feeds AND animals have arrived. With only one of them the first screen
  /// would show "add your animals" for a moment, also on a finished farm.
  bool get ready => _feedsIn && _animalsIn && _milkIn;
  bool get animalsReady => _animalsIn;

  /// The server itself has told which animals there are.
  bool get animalsSure => _animalsSure;
  bool _animalsSure = false;
  bool _feedsSure = false;
  bool _milkSure = false;

  /// The farm has no animals, so nobody eats and the stock stays as it is.
  bool get _nobodyEats => _animalsSure && animals.isEmpty;

  bool blocked = false; // Firestore rules refused one of our collections
  bool failed = false;

  final List<StreamSubscription<Object?>> _subs = [];

  void start() {
    if (_subs.isNotEmpty) return;
    final s = FeedService.instance;
    s.onLateError = _problem;
    _listen(s.watchFeed(), (v) {
      _saved = v.list;
      _feedsIn = true;
      _feedsSure = v.sure;
      _showFeeds();
      _followSoon();
    });
    _listen(s.watchPurchases(), (v) => purchases = v..sort((a, b) => b.date.compareTo(a.date)));
    _listen(s.watchAnimals(), (v) {
      animals = v.list;
      _animalsIn = true;
      _animalsSure = v.sure;
      _workOutHerd();
      _showFeeds();
      _followSoon();
    });
    _listen(s.watchMilk(), (v) {
      milk = v.list;
      _milkIn = true;
      _milkSure = v.sure;
      _workOutHerd();
      _followSoon();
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
    herd = buildHerd(animals, milk, DateTime.now());
  }

  /// Calves that still live on milk; they are not counted.
  int get tooYoung {
    final now = DateTime.now();
    return animals.where((a) => a.feedKind(now) == null && (a.monthsOld(now) ?? 99) < FarmAnimal.milkFedMonths).length;
  }

  void _showFeeds() {
    final now = DateTime.now();
    feeds = _nobodyEats ? [for (final f in _saved) f.countedFrom(now)] : [..._saved];
    _sort();
    _settle();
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
    _showFeeds();
    _followSoon();
    notifyListeners();
  }

  final Set<String> _settling = {};

  /// Brings the stock in Firestore up to today, once per feed.
  void _settle() {
    // First it must be known whether anybody eats at all.
    if (!_animalsSure) return;
    final eaten = !_nobodyEats;
    final now = DateTime.now();
    for (final f in _saved) {
      final due = f.dailyUse > 0 && (f.stockDate == null || f.daysPassed(now) > 0);
      if (!due || !_settling.add(f.id)) continue;
      FeedService.instance
          .settle(f.id, eaten: eaten)
          .catchError((Object e) => debugPrint('Stock update waits: $e')) // offline: tried again later
          .whenComplete(() => _settling.remove(f.id));
    }
  }

  Timer? _wait;
  final Set<String> _following = {};

  /// A new animal, other milk or another feed: the daily amounts change by
  /// themselves. It waits a moment, because often more than one thing changes.
  void _followSoon() {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 600), _follow);
  }

  void _follow() {
    // Never from half a list, for example while the app is starting.
    if (!_feedsSure || !_animalsSure || !_milkSure) return;
    needKg.forEach((id, kg) {
      final before = feedById(id)?.needKg;
      if (before != null && (before - kg).abs() < 0.05) return;
      if (!_following.add(id)) return;
      FeedService.instance
          .follow(id, kg)
          .catchError((Object e) => debugPrint('Daily amount waits: $e')) // offline: tried again later
          .whenComplete(() => _following.remove(id));
    });
  }

  /// Another farm: nothing of the old one may stay on the screen.
  Future<void> changeFarm() {
    _wait?.cancel();
    feeds = [];
    _saved = [];
    purchases = [];
    usage = [];
    animals = [];
    milk = [];
    herd = [];
    _feedsIn = false;
    _animalsIn = false;
    _animalsSure = false;
    _feedsSure = false;
    _milkSure = false;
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

  /// The feeds that can need an alert. Without animals nothing is eaten, so
  /// nothing has to be bought.
  List<FeedItem> get feedsInUse =>
      _animalsIn && animals.isEmpty ? const [] : [for (final f in feeds) if (!notNeeded(f)) f];

  /// The animals do not need this feed next to the others (his own feeds already
  /// cover it), and the farmer has written no amount of his own.
  bool notNeeded(FeedItem f) =>
      f.dailyUse <= 0 &&
      !f.fromField &&
      f.feedKind != null &&
      herd.isNotEmpty &&
      needWith(f.kind, id: f.id) <= 0;

  /// Days before the end that the alert comes; the same for all feeds.
  int get warnDays => feeds.isEmpty ? kDefaultWarnDays : feeds.map((f) => f.warnDays).reduce((a, b) => a > b ? a : b);

  List<FeedItem> get lowFeeds {
    final now = DateTime.now();
    return feedsInUse.where((f) => f.isLow(now)).toList();
  }

  /// One feed at a time for the weekly question, longest unchecked first.
  FeedItem? get toCheck {
    final now = DateTime.now();
    final due = feeds.where((f) => f.needsCheck(now)).toList()
      ..sort((a, b) => (a.checkedDate ?? DateTime(2000)).compareTo(b.checkedDate ?? DateTime(2000)));
    return due.isEmpty ? null : due.first;
  }

  /// A feed that was saved more than once, with all its entries. Empty: none.
  List<FeedItem> get savedTwice {
    String keyOf(FeedItem f) => f.kind.isNotEmpty ? f.kind : 'own ${f.name.trim().toLowerCase()}';
    for (final f in feeds) {
      final same = [for (final x in feeds) if (keyOf(x) == keyOf(f)) x];
      if (same.length > 1) return same;
    }
    return const [];
  }

  double get dailyKg => feeds.fold(0, (s, f) => s + f.dailyKg);

  /// Only wanda, khal or maize is left. Without fodder or straw the animals
  /// get ill, so the farmer is warned.
  bool get noRoughage {
    final now = DateTime.now();
    final left = feeds.where((f) => f.canGive(now));
    return herd.isNotEmpty && left.isNotEmpty && left.every((f) => (f.feedKind ?? feedKindOf(f.like))?.rough == false);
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

  /// One balanced ration from all feeds, the farmer's own ones too. Kind -> kg.
  Map<String, double> _ration(Iterable<FeedItem> from, [String? extra]) {
    final own = <String, double>{};
    for (final f in from) {
      if (f.feedKind == null && f.like.isNotEmpty) own[f.like] = (own[f.like] ?? 0) + f.dailyKg;
    }
    return FeedNeeds.fit(FeedNeeds.farm(herd), {?extra, for (final f in from) if (f.feedKind != null) f.kind}, own: own);
  }

  /// What the animals need, spread over the feeds the farmer keeps.
  Map<String, double> get needKg => herd.isEmpty ? const {} : _toFeeds(_ration(feeds), feeds);

  /// What the animals need of [kind] next to the other feeds. [id] is the feed
  /// itself when it is already there.
  double needWith(String kind, {String? id}) =>
      herd.isEmpty ? 0 : easyKg(_ration(feeds.where((f) => f.id != id), kind)[kind] ?? 0);

  /// True while the daily amounts are the ones worked out from the animals.
  bool get followsNeed => !_differs(needKg);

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
