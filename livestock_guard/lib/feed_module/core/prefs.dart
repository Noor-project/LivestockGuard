import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Choices kept on this phone.
class Prefs {
  /// Big amounts in mann (1 mann = 40 kg) or in kg.
  static final ValueNotifier<bool> mann = ValueNotifier<bool>(true);

  /// The herd for which the farmer has chosen his own daily amounts.
  static final ValueNotifier<String> herdSeen = ValueNotifier<String>('');

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      mann.value = p.getBool('feed_mann') ?? true;
      herdSeen.value = p.getString('feed_herd_seen') ?? '';
    } catch (_) {}
  }

  static Future<void> setHerdSeen(String key) async {
    herdSeen.value = key;
    try {
      await (await SharedPreferences.getInstance()).setString('feed_herd_seen', key);
    } catch (_) {}
  }
}
