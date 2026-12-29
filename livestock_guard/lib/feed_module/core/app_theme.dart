import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Urdu letters come with the app (assets/feed/urdu_400.ttf and urdu_700.ttf),
/// so the browser does not have to download them first.
const List<String> kFeedFont = ['FeedUrdu'];

ColorScheme? _lastScheme;
ThemeData? _lastTheme;

/// Buttons of the feed screens in the colours of the app. The text sizes are
/// those of AppText (lib/theme/app_text.dart), so every tab looks the same.
/// It is built once, and again only when the app changes to light or dark.
ThemeData feedThemeOf(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  if (_lastTheme == null || _lastScheme != scheme) {
    _lastScheme = scheme;
    _lastTheme = _buildTheme(scheme);
  }
  return _lastTheme!;
}

ThemeData _buildTheme(ColorScheme scheme) {
  final c = FeedColors(scheme);
  final radius = BorderRadius.circular(14);
  OutlineInputBorder line(Color color, [double width = 1]) =>
      OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: color, width: width));
  return ThemeData(
    useMaterial3: true,
    fontFamilyFallback: kFeedFont,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.page,
    textTheme: TextTheme(
      headlineSmall: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: c.text),
      titleLarge: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text),
      titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.text),
      bodyLarge: TextStyle(fontSize: 15, color: c.text),
      bodyMedium: TextStyle(fontSize: 15, color: c.text),
      bodySmall: TextStyle(fontSize: 13, color: c.muted),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.header,
      foregroundColor: c.onHeader,
      elevation: 0,
      titleTextStyle:
          TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.onHeader, fontFamilyFallback: kFeedFont),
    ),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: c.border)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.button,
        foregroundColor: c.onButton,
        minimumSize: const Size(64, 52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamilyFallback: kFeedFont),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.primary,
        minimumSize: const Size(64, 52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamilyFallback: kFeedFont),
        side: BorderSide(color: c.primary, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
      labelStyle: TextStyle(fontSize: 15, color: c.muted),
      border: line(c.border),
      enabledBorder: line(c.border),
      focusedBorder: line(c.primary, 2),
    ),
  );
}
