import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/app_card.dart';

// ---------------------------------------------------------------------------
// Dashboard statistic card
// ---------------------------------------------------------------------------

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.warn = false,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool warn;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AppCard(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: warn ? AppColors.cautionTint : scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 18,
                color: warn ? AppColors.cautionText : scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppText.statValue.copyWith(color: scheme.onSurface),
            ),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Quick action tile
// ---------------------------------------------------------------------------

class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 26, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: scheme.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// "No connection" message with a Retry button
// ---------------------------------------------------------------------------

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cautionTint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.wifi_off_outlined, color: AppColors.cautionText),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l.dashOffline,
                style: AppText.body.copyWith(color: AppColors.cautionText),
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: onRetry,
              child: Text(l.dashRetry),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Getting started card (for new farmers)
// ---------------------------------------------------------------------------

class GettingStartedStep {
  const GettingStartedStep({
    required this.icon,
    required this.label,
    required this.done,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool done;
  final VoidCallback onTap;
}

class GettingStartedCard extends StatelessWidget {
  const GettingStartedCard({
    super.key,
    required this.steps,
    required this.onClose,
  });

  final List<GettingStartedStep> steps;

  // Called when the farmer closes the card with the X button.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.gsTitle,
                    style: AppText.cardTitle.copyWith(color: scheme.onSurface),
                  ),
                ),
                // Close button: hides the guide for good.
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: Icon(Icons.close, color: scheme.onSurfaceVariant),
                  onPressed: onClose,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l.gsSubtitle,
              style: AppText.secondary.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            for (final step in steps)
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: step.done ? null : step.onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Icon(
                        step.done
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: step.done
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Icon(step.icon, size: 20, color: scheme.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          step.label,
                          style: AppText.body.copyWith(
                            color: step.done
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                            decoration: step.done
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                      if (!step.done)
                        Icon(
                          Icons.chevron_right,
                          color: scheme.onSurfaceVariant,
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Email verification banner
// ---------------------------------------------------------------------------

class VerifyEmailBanner extends StatefulWidget {
  const VerifyEmailBanner({super.key});

  @override
  State<VerifyEmailBanner> createState() => _VerifyEmailBannerState();
}

class _VerifyEmailBannerState extends State<VerifyEmailBanner> {
  bool _busy = false;

  void _say(String Function(AppLocalizations l) message) {
    if (!mounted) return;

    final l = AppLocalizations.of(context)!;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message(l))));
  }

  // Resend the verification email.
  Future<void> _resend() async {
    setState(() {
      _busy = true;
    });

    try {
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();
      debugPrint(
        'Verification requested for ${FirebaseAuth.instance.currentUser?.email}',
      );
      _say((l) => l.verificationSent);
    } on FirebaseAuthException catch (e) {
      debugPrint('Resend error: ${e.code} ${e.message}');
      _say(
        (l) => e.code == 'too-many-requests'
            ? l.authTooManyTries
            : l.authGenericError,
      );
    } catch (e) {
      debugPrint('Resend error: $e');
      _say((l) => l.authGenericError);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  // Check whether the email has been verified.
  Future<void> _check() async {
    setState(() {
      _busy = true;
    });

    try {
      await FirebaseAuth.instance.currentUser?.reload();
    } catch (_) {}

    if (!mounted) return;

    setState(() {
      _busy = false;
    });

    final verified = FirebaseAuth.instance.currentUser?.emailVerified ?? false;

    _say((l) => verified ? l.emailVerified : l.notVerifiedYet);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.emailVerified) {
      return const SizedBox.shrink();
    }

    final l = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cautionTint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.mark_email_unread_outlined,
                  color: AppColors.cautionText,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.verifyEmailTitle,
                    style: AppText.cardTitle.copyWith(
                      color: AppColors.cautionText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l.verifyEmailBody(user.email ?? ''),
              style: AppText.body.copyWith(color: AppColors.cautionText),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: _busy ? null : _resend,
                  child: Text(l.resendEmail),
                ),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: _busy ? null : _check,
                  child: Text(l.iHaveVerified),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
