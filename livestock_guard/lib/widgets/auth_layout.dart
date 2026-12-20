import 'dart:ui';

import 'package:flutter/material.dart';

import '../l10n/locale_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

// Shared dark glass layout for login, register, forgot password, farm setup.
// The whole page scrolls, so nothing is ever cut off.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.child,
    this.showBack = false,
    this.blob = 0,
  });

  final Widget child;
  final bool showBack;
  final int blob; // 0 or 1: moves the glowing lights

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final instant = MediaQuery.disableAnimationsOf(context);
    final glowTime = instant
        ? Duration.zero
        : const Duration(milliseconds: 1000);

    return Scaffold(
      backgroundColor: AppColors.authBottom,
      body: Stack(
        children: [
          // Background gradient
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary,
                    AppColors.primaryDark,
                    AppColors.authBottom,
                  ],
                ),
              ),
            ),
          ),
          // Two glowing lights that swap sides
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedAlign(
                duration: glowTime,
                curve: Curves.easeInOutCubic,
                alignment: blob == 0
                    ? const Alignment(1.2, -0.9)
                    : const Alignment(-1.2, -0.6),
                child: const _Glow(size: 340, color: AppColors.accent),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedAlign(
                duration: glowTime,
                curve: Curves.easeInOutCubic,
                alignment: blob == 0
                    ? const Alignment(-1.2, 0.9)
                    : const Alignment(1.2, 0.8),
                child: const _Glow(size: 380, color: AppColors.authGlowTeal),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          // Top bar: back button and language chip
                          SizedBox(
                            height: 52,
                            child: Row(
                              children: [
                                if (showBack)
                                  _GlassButton(
                                    onTap: () => Navigator.maybePop(context),
                                    child: const Icon(
                                      Icons.arrow_back_ios_new,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                const Spacer(),
                                _GlassButton(
                                  wide: true,
                                  onTap: LocaleController.toggle,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.language,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        isUrdu ? 'English' : 'اردو',
                                        style: AppText.button.copyWith(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Logo: same size and place on every screen
                          _FadeIn(
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.ivory,
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.accent.withValues(
                                      alpha: 0.35,
                                    ),
                                    blurRadius: 30,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Image.asset('assets/logo.png', width: 84),
                            ),
                          ),
                          const SizedBox(height: 20),
                          // The glass card (grows with its content)
                          _RiseIn(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 16,
                                  sigmaY: 16,
                                ),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: AppColors.authCard.withValues(
                                      alpha: 0.7,
                                    ),
                                    borderRadius: BorderRadius.circular(28),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.22,
                                      ),
                                    ),
                                  ),
                                  child: Theme(
                                    data: _glassTheme(),
                                    child: Material(
                                      type: MaterialType.transparency,
                                      child: Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: child,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Dark theme for everything inside the card
  static ThemeData _glassTheme() {
    final base = AppTheme.dark;

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c, width: w),
    );

    return base.copyWith(
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        // The selected field gets a clearly brighter fill
        fillColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? Colors.white.withValues(alpha: 0.22)
              : Colors.white.withValues(alpha: 0.10),
        ),
        labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
        floatingLabelStyle: const TextStyle(color: AppColors.authLight),
        // The icon turns light blue when the field is selected
        prefixIconColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? AppColors.authLight
              : Colors.white.withValues(alpha: 0.9),
        ),
        suffixIconColor: Colors.white.withValues(alpha: 0.9),
        prefixStyle: const TextStyle(color: Colors.white),
        errorStyle: const TextStyle(color: AppColors.authError),
        enabledBorder: border(Colors.white.withValues(alpha: 0.35)),
        focusedBorder: border(AppColors.authLight, 2.5),
        errorBorder: border(AppColors.authError),
        focusedErrorBorder: border(AppColors.authError, 2.5),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.onAccent,
          disabledBackgroundColor: AppColors.accent.withValues(alpha: 0.7),
          disabledForegroundColor: AppColors.onAccent,
          minimumSize: const Size.fromHeight(52),
          textStyle: AppText.button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.authLight,
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 44),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
    );
  }
}

// Title + orange bar + subtitle (forgot password, farm setup)
class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppText.screenTitle.copyWith(color: scheme.primary)),
        const SizedBox(height: 8),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          subtitle,
          style: AppText.body.copyWith(
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }
}

// Soft round light
class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.38), color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

// Round glass button (back, language)
class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.child,
    required this.onTap,
    this.wide = false,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.12),
      shape: StadiumBorder(
        side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: 44,
          constraints: BoxConstraints(minWidth: wide ? 0 : 44),
          padding: EdgeInsets.symmetric(horizontal: wide ? 16 : 0),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

// Logo fades in
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: child,
    );
  }
}

// Card rises from below and fades in
class _RiseIn extends StatelessWidget {
  const _RiseIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 28 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
