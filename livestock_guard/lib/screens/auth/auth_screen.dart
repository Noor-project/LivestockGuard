import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/app_fields.dart';
import '../../widgets/auth_layout.dart';
import '../../widgets/motion.dart';

enum _Mode { login, register }

bool _googleReady = false;

// Keeps only the 10 digits after +92:
// "0300 1234567" -> "3001234567" and "+92 300 1234567" -> "3001234567"
class _PhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var d = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('92') && d.length > 10) d = d.substring(2);
    d = d.replaceFirst(RegExp(r'^0+'), '');
    if (d.length > 10) d = d.substring(0, 10);
    return TextEditingValue(
      text: d,
      selection: TextSelection.collapsed(offset: d.length),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.startOnRegister = false});

  final bool startOnRegister;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _loginKey = GlobalKey<FormState>();
  final _registerKey = GlobalKey<FormState>();

  final _loginEmail = TextEditingController();
  final _loginPassword = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _regEmail = TextEditingController();
  final _regPassword = TextEditingController();
  final _confirm = TextEditingController();

  late _Mode _mode = widget.startOnRegister ? _Mode.register : _Mode.login;
  bool _loading = false; // true while the button shows a spinner
  String? _error; // message shown above the button

  @override
  void dispose() {
    _loginEmail.dispose();
    _loginPassword.dispose();
    _name.dispose();
    _phone.dispose();
    _regEmail.dispose();
    _regPassword.dispose();
    _confirm.dispose();
    super.dispose();
  }

  // Turns a Firebase error code into a message from the language files
  String _message(String code) {
    final l = AppLocalizations.of(context)!;
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return l.authWrongCredentials;
      case 'invalid-email':
        return l.authInvalidEmail;
      case 'email-already-in-use':
        return l.authEmailInUse;
      case 'weak-password':
        return l.authWeakPassword;
      case 'network-request-failed':
        return l.authNoInternet;
      case 'too-many-requests':
        return l.authTooManyTries;
      default:
        return l.authGenericError;
    }
  }

  Future<void> _login() async {
    if (!_loginKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _loginEmail.text.trim(),
        password: _loginPassword.text,
      );
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/dashboard');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = _message(e.code));
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = _message('unknown'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _register() async {
    if (!_registerKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _regEmail.text.trim(),
        password: _regPassword.text,
      );
      final user = cred.user!;
      await user.updateDisplayName(_name.text.trim());

      // Ask Firebase to email the verification link
      try {
        await user.sendEmailVerification();
      } catch (_) {}

      // Save the profile. If this fails the account still exists,
      // so we do not block the farmer here.
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': _name.text.trim(),
          'phone': '+92${_phone.text}', // the field holds only the 10 digits
          'email': _regEmail.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (_) {}

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/farm-setup');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = _message(e.code));
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = _message('unknown'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Login or sign up with a Google account (one button does both)
  Future<void> _google() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final UserCredential cred;
      if (kIsWeb) {
        // Web opens a popup
        cred = await FirebaseAuth.instance.signInWithPopup(
          GoogleAuthProvider(),
        );
      } else {
        // Phones use the Google account chooser of the phone itself
        if (!_googleReady) {
          await GoogleSignIn.instance.initialize();
          _googleReady = true;
        }
        final account = await GoogleSignIn.instance.authenticate();
        final idToken = account.authentication.idToken;
        cred = await FirebaseAuth.instance.signInWithCredential(
          GoogleAuthProvider.credential(idToken: idToken),
        );
      }
      final user = cred.user;
      if (user == null) return;
      final db = FirebaseFirestore.instance;

      // First time with Google: save the profile
      if (cred.additionalUserInfo?.isNewUser ?? false) {
        try {
          await db.collection('users').doc(user.uid).set({
            'name': user.displayName ?? '',
            'phone': '',
            'email': user.email ?? '',
            'createdAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        } catch (_) {}
      }

      // No farm yet -> farm setup, otherwise -> dashboard
      var hasFarm = false;
      try {
        final farms = await db
            .collection('farms')
            .where('ownerId', isEqualTo: user.uid)
            .limit(1)
            .get();
        hasFarm = farms.docs.isNotEmpty;
      } catch (_) {}

      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        hasFarm ? '/dashboard' : '/farm-setup',
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      // The farmer closed the Google window: that is not an error
      const closed = [
        'popup-closed-by-user',
        'cancelled-popup-request',
        'canceled',
        'web-context-canceled',
      ];
      if (!closed.contains(e.code)) {
        setState(() => _error = _message(e.code));
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = _message('unknown'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Each field fades in and slides up a little later than the one before it
  Widget _step(int index, Widget child) {
    return FadeSlideIn(
      delay: Duration(milliseconds: 70 * index),
      dy: 14,
      child: child,
    );
  }

  // Button content: text, or a small spinner while loading
  Widget _buttonChild(String text) {
    if (!_loading) return Text(text);
    return const SizedBox(
      width: 22,
      height: 22,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        color: AppColors.onAccent,
      ),
    );
  }

  // "or" line and the Google button, used under both forms
  Widget _googleSection(AppLocalizations l) {
    final line = Colors.white.withValues(alpha: 0.3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: Divider(color: line)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                l.or,
                style: AppText.caption.copyWith(color: Colors.white70),
              ),
            ),
            Expanded(child: Divider(color: line)),
          ],
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _loading ? null : _google,
          icon: const Icon(Icons.g_mobiledata, size: 30),
          label: Text(l.continueWithGoogle),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
          ),
        ),
      ],
    );
  }

  // Message box above the button. It opens only when there is an error.
  Widget _errorBox() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: _error == null
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.authError.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.authError.withValues(alpha: 0.6),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.authError,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: AppText.body.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return AuthLayout(
      blob: _mode == _Mode.login ? 0 : 1, // moves the glowing lights
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ModeSwitch(
              isLogin: _mode == _Mode.login,
              loginLabel: l.login,
              registerLabel: l.createAccount,
              onChanged: (isLogin) {
                if (_loading) return;
                setState(() {
                  _error = null;
                  _mode = isLogin ? _Mode.login : _Mode.register;
                });
              },
            ),
            const SizedBox(height: 20),
            // The old form fades out, the new one fades in
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [...previous, ?current],
              ),
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: switch (_mode) {
                _Mode.login => _loginForm(l),
                _Mode.register => _registerForm(l),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _loginForm(AppLocalizations l) {
    return KeyedSubtree(
      key: const ValueKey('login'),
      child: AutofillGroup(
        child: Form(
          key: _loginKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _step(0, EmailField(controller: _loginEmail)),
              const SizedBox(height: 16),
              _step(1, PasswordField(controller: _loginPassword)),
              _step(
                2,
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/forgot-password'),
                    child: Text(l.forgotPassword),
                  ),
                ),
              ),
              _errorBox(),
              const SizedBox(height: 4),
              _step(
                3,
                FilledButton(
                  onPressed: _loading ? null : _login,
                  child: _buttonChild(l.login),
                ),
              ),
              _step(4, _googleSection(l)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _registerForm(AppLocalizations l) {
    return KeyedSubtree(
      key: const ValueKey('register'),
      child: AutofillGroup(
        child: Form(
          key: _registerKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _step(
                0,
                TextFormField(
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  decoration: InputDecoration(
                    labelText: l.fullName,
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l.enterName : null,
                ),
              ),
              const SizedBox(height: 12),
              _step(
                1,
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  // Digits only, a leading 0 is removed, 10 digits at most
                  inputFormatters: [_PhoneFormatter()],
                  decoration: InputDecoration(
                    labelText: l.phoneNumber,
                    hintText: '3001234567',
                    prefixText: '+92 ',
                    prefixIcon: const Icon(Icons.phone_outlined),
                    // The label stays up, so "+92" is always visible
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                  // A Pakistani mobile number: 3 followed by 9 digits
                  validator: (v) => RegExp(r'^3\d{9}$').hasMatch(v ?? '')
                      ? null
                      : l.enterValidPhone,
                ),
              ),
              const SizedBox(height: 12),
              _step(2, EmailField(controller: _regEmail)),
              const SizedBox(height: 12),
              _step(3, PasswordField(controller: _regPassword)),
              // The confirm box opens only after something is typed above
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _regPassword,
                builder: (context, value, _) {
                  final show = value.text.isNotEmpty;
                  return AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: show
                        ? Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: PasswordField(
                              controller: _confirm,
                              label: l.confirmPassword,
                              validator: (v) => v != _regPassword.text
                                  ? l.passwordsMismatch
                                  : null,
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  );
                },
              ),
              const SizedBox(height: 16),
              _errorBox(),
              _step(
                4,
                FilledButton(
                  onPressed: _loading ? null : _register,
                  child: _buttonChild(l.createAccount),
                ),
              ),
              _step(5, _googleSection(l)),
            ],
          ),
        ),
      ),
    );
  }
}

// The sliding pill: Login | Create account
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({
    required this.isLogin,
    required this.loginLabel,
    required this.registerLabel,
    required this.onChanged,
  });

  final bool isLogin;
  final String loginLabel;
  final String registerLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        // Dark track, so the white labels stand out
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Stack(
        children: [
          // The white pill that slides left and right
          AnimatedAlign(
            alignment: isLogin ? Alignment.centerLeft : Alignment.centerRight,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _SwitchTab(
                  label: loginLabel,
                  selected: isLogin,
                  onTap: () => onChanged(true),
                ),
              ),
              Expanded(
                child: _SwitchTab(
                  label: registerLabel,
                  selected: !isLogin,
                  onTap: () => onChanged(false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SwitchTab extends StatelessWidget {
  const _SwitchTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Center(
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 250),
          style: AppText.button.copyWith(
            color: selected ? AppColors.primaryDark : Colors.white,
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
