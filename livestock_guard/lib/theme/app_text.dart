import 'package:flutter/material.dart';

// Every text size in the app. Add the colour yourself:
// Text('Hi', style: AppText.cardTitle.copyWith(color: scheme.onSurface))
class AppText {
  static const screenTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
  );
  static const sectionTitle = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w800,
  );
  static const cardTitle = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);
  static const body = TextStyle(fontSize: 15);
  static const secondary = TextStyle(fontSize: 14);
  static const caption = TextStyle(fontSize: 13, fontWeight: FontWeight.w500);
  static const button = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
  static const statValue = TextStyle(fontSize: 24, fontWeight: FontWeight.w800);
}
