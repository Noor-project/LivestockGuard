import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController {
  LocaleController._();

  static const _key = 'language';

  // The app listens to this and redraws when the language changes
  static final ValueNotifier<Locale> locale = ValueNotifier(const Locale('en'));

  // true once the farmer has chosen a language (saved on the phone)
  static bool hasSavedChoice = false;

  // Call once at app start: reads the saved language
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    if (code != null) {
      locale.value = Locale(code);
      hasSavedChoice = true;
    }
  }

  // Changes the language and saves it
  static Future<void> set(String code) async {
    locale.value = Locale(code);
    hasSavedChoice = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
  }

  // English <-> Urdu (used by the small language chip)
  static void toggle() {
    set(locale.value.languageCode == 'ur' ? 'en' : 'ur');
  }
}
