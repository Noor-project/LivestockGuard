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

  /// Whether the farmer of this farm was already asked about phone alerts.
  static Future<bool> askedAlerts(String farmId) async {
    try {
      return (await SharedPreferences.getInstance()).getBool('feed_asked_$farmId') ?? false;
    } catch (_) {
      return true; // cannot be remembered: better not to ask every time
    }
  }

  static Future<void> setAskedAlerts(String farmId) async {
    try {
      await (await SharedPreferences.getInstance()).setBool('feed_asked_$farmId', true);
    } catch (_) {}
  }
}
