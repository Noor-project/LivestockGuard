import 'package:flutter/material.dart';

/// The brand colours. Screens do not use them directly: they ask
/// `context.colors`, which also knows dark mode.
class AppColors {
  static const primary = Color(0xFF0B5F6B);
  static const primaryDark = Color(0xFF073B40);
  static const mist = Color(0xFFD9EBEC);
  static const accent = Color(0xFFE46C1C);
  static const border = Color(0xFFB7C5C8);
  static const riskText = Color.fromARGB(255, 79, 5, 1);
}

/// Every colour the feed screens need, taken from the theme of the app, so the
/// feed turns dark together with the other pages.
class FeedColors {
  final ColorScheme _scheme;
  const FeedColors(this._scheme);

  bool get _dark => _scheme.brightness == Brightness.dark;

  Color get primary => _scheme.primary;
  Color get onPrimary => _scheme.onPrimary;
  Color get page => _scheme.surface;
  Color get card => _dark ? _scheme.surfaceContainerHigh : Colors.white;
  Color get text => _scheme.onSurface;
  Color get muted => _scheme.onSurfaceVariant;
  Color get border => _dark ? _scheme.outline : AppColors.border;
  Color get accent => AppColors.accent;

  /// Soft box, and the text on it.
  Color get mist => _dark ? _scheme.surfaceContainerHighest : AppColors.mist;
  Color get onMist => _dark ? _scheme.onSurface : AppColors.primaryDark;

  /// The coloured top of the page.
  Color get header => _dark ? _scheme.surfaceContainerHigh : AppColors.primary;
  Color get onHeader => _dark ? _scheme.onSurface : Colors.white;
  Color get chosenTab => _dark ? _scheme.primary : Colors.white;
  Color get onChosenTab => _dark ? _scheme.onPrimary : AppColors.primary;

  // Status colours: always use with an icon and a word.
  Color get good => _dark ? const Color(0xFF9AD9B1) : const Color(0xFF2D6044);
  Color get goodTint => _dark ? const Color(0xFF1F3D2C) : const Color(0xFFE3F0E8);
  Color get caution => _dark ? const Color(0xFFF2C879) : const Color.fromARGB(255, 103, 67, 1);
  Color get cautionTint => _dark ? const Color(0xFF4A3610) : const Color.fromARGB(255, 203, 154, 56);
  Color get risk => _dark ? const Color(0xFFFFB4AB) : AppColors.riskText;
  Color get riskTint => _dark ? const Color(0xFF5A211C) : const Color.fromARGB(255, 219, 148, 142);
}

extension FeedColorsOf on BuildContext {
  FeedColors get colors => FeedColors(Theme.of(this).colorScheme);
}
