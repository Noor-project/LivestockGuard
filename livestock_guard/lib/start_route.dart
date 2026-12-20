import 'package:firebase_auth/firebase_auth.dart';

import 'l10n/locale_controller.dart';

// Where the app goes after the splash screen
String startRoute() {
  // First time on this phone: choose a language
  if (!LocaleController.hasSavedChoice) return '/language';
  // Already logged in: straight to the dashboard
  if (FirebaseAuth.instance.currentUser != null) return '/dashboard';
  return '/login';
}
