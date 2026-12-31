import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Choices kept on this phone.
class Prefs {
  /// Big amounts in mann (1 mann = 40 kg) or in kg.
  static final ValueNotifier<bool> mann = ValueNotifier<bool>(true);

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      mann.value = p.getBool('feed_mann') ?? true;
    } catch (_) {}
  }
}
