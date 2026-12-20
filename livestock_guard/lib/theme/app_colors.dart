import 'package:flutter/material.dart';

class AppColors {
  // Dark glass login screen
  static const authBottom = Color(0xFF031F22);
  static const authCard = Color(0xFF042A2E);
  static const authLight = Color(0xFF9FE6F2);
  static const authGlowTeal = Color(0xFF2FB5C7);
  static const authError = Color(0xFFFFB4AB);
  static const onAccent = Color(0xFF1B1B1B); // text on the orange button
  // Brand: change these values to re-colour the whole app
  static const primary = Color(0xFF0B5F6B); // buttons, headings, header
  static const primaryDark = Color(0xFF073B40); // gradients, text on soft teal
  static const mist = Color(0xFFD9EBEC); // soft teal circles behind icons
  static const ivory = Color(0xFFF8F6ED); // page background (light mode)
  static const accent = Color(0xFFE46C1C); // logo orange, accents only
  static const charcoal = Color(0xFF1F2D33); // body text (light mode)
  static const muted = Color(0xFF4A5A5E); // secondary text (light mode)
  static const border = Color(0xFFB7C5C8); // card and field borders

  // Status colours: always use with an icon and a word
  static const healthyText = Color(0xFF2D6044);
  static const healthyTint = Color(0xFFE3F0E8);
  static const cautionText = Color.fromARGB(255, 103, 67, 1);
  static const cautionTint = Color.fromARGB(255, 203, 154, 56);
  static const riskText = Color.fromARGB(255, 79, 5, 1);
  static const riskTint = Color.fromARGB(255, 219, 148, 142);

  // Solid circles behind status icons (use with a white icon)
  static const riskSolid = Color(0xFF9B332D);
  static const cautionSolid = Color(0xFFA86400);
}
