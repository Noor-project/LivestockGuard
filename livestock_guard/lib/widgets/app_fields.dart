import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

class EmailField extends StatelessWidget {
  const EmailField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      autocorrect: false,
      enableSuggestions: false,
      style: TextStyle(
        color: scheme.onSurface,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: l.email,
        prefixIcon: Icon(
          Icons.alternate_email_rounded,
          color: scheme.onSurfaceVariant,
          size: 21,
        ),
      ),
      validator: (value) {
        final email = value?.trim() ?? '';
        final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);

        return valid ? null : l.enterValidEmail;
      },
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.label,
    this.validator,
  });

  final TextEditingController controller;
  final String? label;
  final String? Function(String?)? validator;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hide = true;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return TextFormField(
      controller: widget.controller,
      obscureText: _hide,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.password],
      autocorrect: false,
      enableSuggestions: false,
      style: TextStyle(
        color: scheme.onSurface,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: widget.label ?? l.password,
        prefixIcon: Icon(
          Icons.lock_outline_rounded,
          color: scheme.onSurfaceVariant,
          size: 21,
        ),
        suffixIcon: IconButton(
          tooltip: _hide ? 'Show password' : 'Hide password',
          onPressed: () {
            setState(() {
              _hide = !_hide;
            });
          },
          icon: Icon(
            _hide ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: scheme.onSurfaceVariant,
            size: 21,
          ),
        ),
      ),
      validator:
          widget.validator ??
          (value) {
            if (value == null || value.length < 6) {
              return l.passwordMin;
            }
            return null;
          },
    );
  }
}
