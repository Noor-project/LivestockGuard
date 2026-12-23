import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../feed/feed_service.dart';
import '../feed/feed_store.dart';
import 'farm_alert.dart';
import 'reminder_sync.dart';
import 'vaccine_record.dart';

/// Puts low feed and due vaccinations together. The vaccinations are Minahal's:
/// they are only read here, never changed.
///
/// If Firestore refuses one of these collections the feed part still works.
class AlertStore extends ChangeNotifier {
  AlertStore._();
  static final AlertStore instance = AlertStore._();

  List<VaccineRecord> vaccines = [];
  Map<String, String> _names = {};
  bool _vaccinesIn = false;

  Map<String, ReminderRow> _saved = {};
  bool _savedIn = false;

  final List<StreamSubscription<Object?>> _subs = [];

  bool get vaccinesReady => _vaccinesIn;

  /// The vaccinations have arrived, or Firestore has refused them.
  bool settled = false;

  Query<Map<String, dynamic>> _mine(String collection) =>
      FirebaseFirestore.instance.collection(collection).where('farmId', isEqualTo: FeedService.instance.farmId);

  void start() {
    if (_subs.isNotEmpty) return;
    FeedStore.instance.addListener(_changed);
    _listen(VaccineNames.collection, (docs) {
      vaccines = docs.map(VaccineRecord.fromDoc).toList();
      _vaccinesIn = true;
    });
    _listen(VaccineNames.animals, (docs) {
      _names = {
        for (final d in docs)
          if ('${d.data()[VaccineNames.name] ?? ''}'.isNotEmpty)
            '${d.data()[VaccineNames.tag] ?? d.id}': '${d.data()[VaccineNames.name]}',
      };
    });
    _listen('reminders', (docs) {
      _saved = {
        for (final d in docs)
          d.id: ReminderRow(
            title: '${d.data()['title'] ?? ''}',
            dueDate: VaccineRecord.readDate(d.data()['dueDate']),
            active: d.data()['status'] == 'active',
          ),
      };
      _savedIn = true;
    });
  }

  void _listen(String collection, void Function(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) save) {
    _subs.add(_mine(collection).snapshots().listen((s) {
      save(s.docs);
      if (collection == VaccineNames.collection) settled = true;
      _changed();
    }, onError: (Object e) {
      debugPrint('$collection: $e');
      if (collection != VaccineNames.collection) return;
      settled = true;
      notifyListeners();
    }));
  }

  /// Another farm, or logout: nothing of the old one may stay.
  Future<void> stop() async {
    FeedStore.instance.removeListener(_changed);
    final old = [..._subs];
    _subs.clear();
    vaccines = [];
    _names = {};
    _saved = {};
    _vaccinesIn = false;
    _savedIn = false;
    _refused = false;
    settled = false;
    for (final s in old) {
      await s.cancel();
    }
    notifyListeners();
  }

  void _changed() {
    notifyListeners();
    _syncReminders();
  }

  /// Everything that needs attention now, the most urgent first.
  List<FarmAlert> get alerts => buildAlerts(
      feeds: FeedStore.instance.feeds, vaccines: vaccines, animalNames: _names, now: DateTime.now());

  List<FarmAlert> get vaccineAlerts => alerts.where((a) => a.isVaccine).toList();

  /// The name of the animal, or its tag when the name is not known.
  String animalOf(VaccineRecord r) => _names[r.animalTag] ?? r.animalTag;

  // ---------- Collection "reminders" ----------

  bool _writing = false;
  bool _refused = false; // do not ask again and again when the rules say no

  Future<void> _syncReminders() async {
    if (!_savedIn || _writing || _refused || _sample) return;
    final change = reminderChanges(_saved, alerts, feedsIn: FeedStore.instance.ready, vaccinesIn: _vaccinesIn);
    if (change.open.isEmpty && change.close.isEmpty) return;
    _writing = true;
    final col = FirebaseFirestore.instance.collection('reminders');
    final farmId = FeedService.instance.farmId;
    final batch = FirebaseFirestore.instance.batch();
    for (final a in change.open) {
      batch.set(col.doc(reminderId(a)), {
        'farmId': farmId,
        'type': a.type,
        'sourceId': a.sourceId,
        'title': a.title('en'),
        'dueDate': Timestamp.fromDate(a.dueDate),
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    for (final id in change.close) {
      batch.update(col.doc(id), {'status': 'done'});
    }
    try {
      await batch.commit();
    } catch (e) {
      _refused = true;
      debugPrint('reminders: $e');
    }
    _writing = false;
  }

  bool _sample = false;

  /// Only for the test app: shows how vaccination alerts look, saves nothing.
  void showSample(List<VaccineRecord> sample, Map<String, String> names) {
    _sample = sample.isNotEmpty;
    vaccines = sample;
    _names = names;
    notifyListeners();
  }
}
