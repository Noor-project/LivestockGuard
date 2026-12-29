import 'package:flutter/material.dart';

/// The brand colours. Screens do not use them directly: they ask
/// `context.colors`, which also knows dark mode.
class AppColors {
  static const primary = Color(0xFF0B5F6B);
  static const primaryDark = Color(0xFF073B40);
  static const mist = Color(0xFFD9EBEC);
  static const ivory = Color(0xFFF8F6ED);
  static const border = Color(0xFFB7C5C8);
  static const cautionText = Color.fromARGB(255, 103, 67, 1);
  static const cautionTint = Color.fromARGB(255, 203, 154, 56);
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

  /// Filled buttons: the same teal in light and in dark, as on the Animals and
  /// Vaccination pages.
  Color get button => AppColors.primary;
  Color get onButton => Colors.white;

  Color get page => _scheme.surface;
  Color get card => _dark ? _scheme.surfaceContainerHigh : Colors.white;
  Color get text => _scheme.onSurface;
  Color get muted => _scheme.onSurfaceVariant;
  Color get border => _dark ? _scheme.outline : AppColors.border;

  /// Soft box, and the text on it.
  Color get mist => _dark ? _scheme.surfaceContainerHighest : AppColors.mist;
  Color get onMist => _dark ? _scheme.onSurface : AppColors.primaryDark;

  /// The coloured top of the page: teal in light and in dark, as on Home.
  Color get header => AppColors.primary;
  Color get onHeader => AppColors.ivory;
  Color get chosenTab => AppColors.ivory;
  Color get onChosenTab => AppColors.primary;

  // Status colours: always use with an icon and a word.
  Color get good => _dark ? const Color(0xFF9AD9B1) : const Color(0xFF2D6044);
  Color get goodTint => _dark ? const Color(0xFF1F3D2C) : const Color(0xFFE3F0E8);
  Color get caution => AppColors.cautionText;
  Color get cautionTint => AppColors.cautionTint;

  /// Orange: feed that is getting low. Red ([risk]) is for feed that is finished.
  Color get warning => _dark ? const Color(0xFFFFB870) : const Color(0xFFC2540A);
  Color get risk => _dark ? const Color(0xFFFFB4AB) : AppColors.riskText;
  Color get riskTint => _dark ? const Color(0xFF5A211C) : const Color.fromARGB(255, 219, 148, 142);

  /// Red when it is finished, orange when it is low, else [fine].
  Color forStock({required bool low, required int? days, required Color fine}) =>
      !low ? fine : ((days ?? 0) <= 0 ? risk : warning);
}

extension FeedColorsOf on BuildContext {
  FeedColors get colors => FeedColors(Theme.of(this).colorScheme);
}
