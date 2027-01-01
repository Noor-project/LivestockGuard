import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Talks to the Android alarm code (android/.../Alarms.kt).
/// On the web nothing here runs; alerts are then seen inside the app.
class PhoneAlarms {
  static const _channel = MethodChannel('livestockguard/alarms');

  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Null until the phone has answered.
  static final ValueNotifier<bool?> allowed = ValueNotifier<bool?>(null);
  static String _maker = '';
  static String _lastSync = '';
  static AppLifecycleListener? _onResume;

  static Future<T?> _call<T>(String method, [Object? value]) async {
    if (!supported) return null;
    try {
      return await _channel.invokeMethod<T>(method, value);
    } catch (e) {
      debugPrint('PhoneAlarms.$method: $e');
      return null;
    }
  }

  static Future<void> refresh() async {
    if (!supported) return;
    // Back in the app after the question of Android: look again.
    _onResume ??= AppLifecycleListener(onResume: refresh);
    final s = await _call<Map<Object?, Object?>>('status');
    if (s == null) return;
    _maker = '${s['maker'] ?? ''}';
    allowed.value = s['allowed'] == true;
  }

  /// Sends the alarms to the phone, only when something changed.
  static Future<void> sync(String json) async {
    if (!supported || json == _lastSync) return;
    _lastSync = json;
    await _call<void>('sync', json);
  }

  static Future<void> ask() => _call<void>('ask');
  static Future<void> openSettings() => _call<void>('settings');
  static Future<void> test() => _call<void>('test');

  /// Id of the feed whose notification opened the app, once.
  static Future<String?> takeOpened() => _call<String>('takeOpened');

  /// Brands that often stop alarms to save battery.
  static bool get strictBattery =>
      const ['xiaomi', 'redmi', 'poco', 'oppo', 'realme', 'vivo', 'infinix', 'tecno', 'itel', 'huawei', 'honor', 'oneplus']
          .any(_maker.contains);
}
