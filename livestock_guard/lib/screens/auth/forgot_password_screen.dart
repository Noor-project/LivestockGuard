import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_fields.dart';
import '../../widgets/auth_layout.dart';
import '../../widgets/error_box.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  bool _loading = false;
  bool _sent = false; // true = show the "Check your email" screen
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final l = AppLocalizations.of(context)!;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: _email.text.trim(),
      );
      if (!mounted) return;
      setState(() => _sent = true);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        switch (e.code) {
          case 'invalid-email':
            _error = l.authInvalidEmail;
          case 'network-request-failed':
            _error = l.authNoInternet;
          case 'too-many-requests':
            _error = l.authTooManyTries;
          default:
            _error = l.authGenericError;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l.authGenericError);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _backToLogin() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AuthLayout(
      showBack: Navigator.canPop(context),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _sent ? _sentView(l) : _formView(l),
        ),
      ),
    );
  }

  // Step 1: ask for the email
  Widget _formView(AppLocalizations l) {
    return Form(
      key: _formKey,
      child: Column(
        key: const ValueKey('form'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeading(title: l.forgotPassword, subtitle: l.forgotSubtitle),
          const SizedBox(height: 24),
          EmailField(controller: _email),
          const SizedBox(height: 16),
          ErrorBox(message: _error),
          FilledButton(
            onPressed: _loading ? null : _send,
            child: _loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.onAccent,
                    ),
                  )
                : Text(l.sendResetLink),
          ),
        ],
      ),
    );
  }

  // Step 2: "Check your email"
  Widget _sentView(AppLocalizations l) {
    return Column(
      key: const ValueKey('sent'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.12),
              border: Border.all(color: AppColors.authLight, width: 2),
            ),
            child: const Icon(
              Icons.mark_email_read_outlined,
              size: 36,
              color: AppColors.authLight,
            ),
          ),
        ),
        const SizedBox(height: 20),
        AuthHeading(
          title: l.checkEmailTitle,
          subtitle: l.checkEmailBody(_email.text.trim()),
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: _backToLogin, child: Text(l.backToLogin)),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => setState(() => _sent = false),
          child: Text(l.sendAgain),
        ),
      ],
    );
  }
}
