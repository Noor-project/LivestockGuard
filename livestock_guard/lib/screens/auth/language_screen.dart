import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/locale_controller.dart';
import '../../start_route.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/motion.dart';

// First-launch screen: the farmer picks English or Urdu once
class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _code = LocaleController.locale.value.languageCode;

  void _pick(String code) {
    setState(() => _code = code);
    // The app changes language straight away, as a preview
    LocaleController.locale.value = Locale(code);
  }

  Future<void> _continue() async {
    await LocaleController.set(_code); // saves the choice
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, startRoute());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.authBottom,
      body: Container(
        decoration: const BoxDecoration(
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
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FadeSlideIn(
                      dy: 14,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.ivory,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accent.withValues(alpha: 0.35),
                                blurRadius: 30,
                              ),
                            ],
                          ),
                          child: Image.asset('assets/logo.png', width: 84),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 80),
                      dy: 14,
                      child: Column(
                        children: [
                          Text(
                            'Choose your language',
                            textAlign: TextAlign.center,
                            style: AppText.screenTitle.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'اپنی زبان منتخب کریں',
                            textAlign: TextAlign.center,
                            style: AppText.screenTitle.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 160),
                      dy: 14,
                      child: _LangTile(
                        title: 'English',
                        subtitle: 'English',
                        selected: _code == 'en',
                        onTap: () => _pick('en'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 240),
                      dy: 14,
                      child: _LangTile(
                        title: 'اردو',
                        subtitle: 'Urdu',
                        selected: _code == 'ur',
                        onTap: () => _pick('ur'),
                      ),
                    ),
                    const SizedBox(height: 28),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 320),
                      dy: 14,
                      child: FilledButton(
                        onPressed: _continue,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: AppColors.onAccent,
                          minimumSize: const Size.fromHeight(52),
                          textStyle: AppText.button,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Continue  |  جاری رکھیں'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// One big language option
class _LangTile extends StatelessWidget {
  const _LangTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: selected ? 0.22 : 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected
              ? AppColors.authLight
              : Colors.white.withValues(alpha: 0.35),
          width: selected ? 2.5 : 1,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.sectionTitle.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: AppText.body.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  color: selected ? AppColors.accent : Colors.white70,
                  size: 28,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Opens from the Profile tab: pick the language in a small sheet
void showLanguageSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final l = AppLocalizations.of(sheetContext)!;
      final scheme = Theme.of(sheetContext).colorScheme;
      return SafeArea(
        child: ValueListenableBuilder<Locale>(
          valueListenable: LocaleController.locale,
          builder: (context, locale, _) {
            Widget option(String title, String subtitle, String code) {
              final selected = locale.languageCode == code;
              return ListTile(
                title: Text(title, style: AppText.cardTitle),
                subtitle: Text(subtitle),
                trailing: Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
                onTap: () {
                  LocaleController.set(code);
                  Navigator.pop(sheetContext);
                },
              );
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(l.language, style: AppText.sectionTitle),
                  ),
                ),
                option('English', 'English', 'en'),
                option('اردو', 'Urdu', 'ur'),
                const SizedBox(height: 12),
              ],
            );
          },
        ),
      );
    },
  );
}
