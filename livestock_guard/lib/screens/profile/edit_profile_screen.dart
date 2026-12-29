import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../widgets/auth_layout.dart';

// Keeps only the 10 digits after +92 (same rule as the register form)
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

// Small dialog that asks for the password before the email is changed
class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog();

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_password.text.isEmpty) return;
    Navigator.pop(context, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l.ecDialogTitle),
      content: TextField(
        controller: _password,
        obscureText: true,
        autofocus: true,
        decoration: InputDecoration(
          labelText: l.ecPasswordLabel,
          prefixIcon: const Icon(Icons.lock_outline),
        ),
        onSubmitted: (_) => _confirm(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.ecCancel),
        ),
        FilledButton(onPressed: _confirm, child: Text(l.ecConfirm)),
      ],
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  bool _saving = false;

  // Only people who log in with email + password can change their email.
  // Google users get their email from Google.
  bool get _canEditEmail {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    return user.providerData.any((p) => p.providerId == 'password');
  }

  @override
  void initState() {
    super.initState();
    // Name and email are known from the login straight away
    final user = FirebaseAuth.instance.currentUser;
    _name.text = user?.displayName ?? '';
    _email.text = user?.email ?? '';
    _loadSaved();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  // The phone number is saved in users/{uid}
  Future<void> _loadSaved() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data = doc.data();
      if (data == null || !mounted) return;
      final name = (data['name'] as String?) ?? '';
      var phone = (data['phone'] as String?) ?? '';
      if (phone.startsWith('+92')) phone = phone.substring(3);
      if (name.isNotEmpty) _name.text = name;
      _phone.text = phone;
      setState(() {});
    } catch (_) {
      // No internet: the form keeps what it has
    }
  }

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    FocusScope.of(context).unfocus();

    // Did the farmer type a different email?
    final newEmail = _email.text.trim();
    final emailChanged =
        _canEditEmail &&
        newEmail.toLowerCase() != (user.email ?? '').toLowerCase();

    // Changing the email needs the password first
    String? password;
    if (emailChanged) {
      password = await showDialog<String>(
        context: context,
        builder: (_) => const _PasswordDialog(),
      );
      if (password == null) return; // cancelled, nothing is saved
    }

    if (!mounted) return;
    setState(() => _saving = true);

    try {
      // 1. Email: check the password, then send a link to the NEW email.
      //    The email really changes only after the farmer opens that link.
      if (emailChanged) {
        final credential = EmailAuthProvider.credential(
          email: user.email!,
          password: password!,
        );
        await user.reauthenticateWithCredential(credential);
        await user.verifyBeforeUpdateEmail(newEmail);
      }

      // 2. Name and phone
      final name = _name.text.trim();
      final phone = _phone.text.trim();
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name': name,
        'phone': phone.isEmpty ? '' : '+92$phone',
      }, SetOptions(merge: true));
      await user.updateDisplayName(name);

      if (!mounted) return;
      final l = AppLocalizations.of(context)!;
      _say(emailChanged ? l.ecSent(newEmail) : l.profileSaved);
      Navigator.pop(context, true);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final l = AppLocalizations.of(context)!;
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        _say(l.ecWrongPassword);
      } else if (e.code == 'email-already-in-use') {
        _say(l.ecInUse);
      } else if (e.code == 'invalid-email') {
        _say(l.ecInvalid);
      } else if (e.code == 'too-many-requests') {
        _say(l.authTooManyTries);
      } else {
        _say(l.authGenericError);
      }
    } catch (_) {
      if (!mounted) return;
      final l = AppLocalizations.of(context)!;
      _say(l.authGenericError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final canEditEmail = _canEditEmail;

    return AuthLayout(
      showBack: true,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthHeading(title: l.editProfile, subtitle: l.profileEditSubtitle),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l.fullName,
                prefixIcon: const Icon(Icons.person_outline),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l.enterName : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [_PhoneFormatter()],
              decoration: InputDecoration(
                labelText: l.phoneNumber,
                hintText: '3001234567',
                prefixText: '+92 ',
                prefixIcon: const Icon(Icons.phone_outlined),
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
              // Optional: empty is fine, otherwise 3 followed by 9 digits
              validator: (v) {
                final t = v ?? '';
                if (t.isEmpty) return null;
                return RegExp(r'^3\d{9}$').hasMatch(t)
                    ? null
                    : l.enterValidPhone;
              },
            ),
            const SizedBox(height: 12),
            // Email: editable for password users, read-only for Google users
            TextFormField(
              controller: _email,
              readOnly: !canEditEmail,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: l.email,
                helperText: canEditEmail ? l.ecHelper : l.ecGoogle,
                prefixIcon: const Icon(Icons.alternate_email),
                suffixIcon: canEditEmail
                    ? null
                    : const Icon(Icons.lock_outline),
              ),
              validator: (v) {
                if (!canEditEmail) return null;
                final t = (v ?? '').trim();
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)
                    ? null
                    : l.ecInvalid;
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.onAccent,
                      ),
                    )
                  : Text(l.saveChanges),
            ),
          ],
        ),
      ),
    );
  }
}
