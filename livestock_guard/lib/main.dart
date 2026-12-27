import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'l10n/locale_controller.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/farm/farm_setup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/language_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';
import 'widgets/app_frame.dart';
import 'screens/farm/farm_profile_screen.dart';
import 'screens/profile/edit_profile_screen.dart';

/// true  = only the text changes language, the layout stays as in English.
/// false = Urdu flips the whole layout right-to-left.
const bool keepLayoutLeftToRight = true;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await LocaleController.load(); // the saved language, if there is one
  runApp(const LivestockGuardApp());
}

class LivestockGuardApp extends StatelessWidget {
  const LivestockGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.mode,
      builder: (context, themeMode, _) => ValueListenableBuilder<Locale>(
        valueListenable: LocaleController.locale,
        builder: (context, locale, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'LivestockGuard',
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) {
            final app = AppFrame(child: child ?? const SizedBox());
            return keepLayoutLeftToRight
                ? Directionality(textDirection: TextDirection.ltr, child: app)
                : app;
          },
          initialRoute: '/',
          onGenerateInitialRoutes: (String initialRoute) => [
            MaterialPageRoute(builder: (_) => const SplashScreen()),
          ],
          routes: {
            '/': (_) => const SplashScreen(),
            '/language': (_) => const LanguageScreen(),
            // Login and Register are one screen with a sliding switch
            '/login': (_) => const AuthScreen(),
            '/register': (_) => const AuthScreen(startOnRegister: true),
            '/forgot-password': (_) => const ForgotPasswordScreen(),
            '/farm-setup': (_) => const FarmSetupScreen(),
            '/farm-profile': (_) => const FarmProfileScreen(),
            '/edit-profile': (_) => const EditProfileScreen(),
            '/dashboard': (_) => const DashboardScreen(),
          },
        ),
      ),
    );
  }
}
