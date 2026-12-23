import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_theme.dart';
import 'prefs.dart';
import 'strings.dart';

/// Small shared building blocks, so every screen looks the same.

const kNumberKeyboard = TextInputType.numberWithOptions(decimal: true);

/// Language, text direction and theme of the feed module. With this around
/// every page it looks the same inside any app, whatever that app has set.
class FeedScope extends StatelessWidget {
  final WidgetBuilder builder;
  const FeedScope({super.key, required this.builder});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([S.lang, Prefs.mann]),
        builder: (context, _) => Theme(
          data: feedTheme,
          child: Directionality(
            textDirection: S.lang.value == 'ur' ? TextDirection.rtl : TextDirection.ltr,
            // The key draws everything again when the language changes.
            child: KeyedSubtree(key: ValueKey('${S.lang.value} ${Prefs.mann.value}'), child: Builder(builder: builder)),
          ),
        ),
      );
}

/// A short fade: the usual zoom is slow in a browser and on cheap phones.
Future<T?> openScreen<T>(BuildContext context, Widget screen) => Navigator.push<T>(
      context,
      PageRouteBuilder<T>(
        transitionDuration: const Duration(milliseconds: 120),
        reverseTransitionDuration: const Duration(milliseconds: 90),
        pageBuilder: (context, animation, secondary) => FeedScope(builder: (_) => screen),
        transitionsBuilder: (context, animation, secondary, child) => FadeTransition(opacity: animation, child: child),
      ),
    );

Future<T?> openSheet<T>(BuildContext context, Widget child) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.ivory,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => FeedScope(builder: (_) => child),
    );

void showNote(ScaffoldMessengerState messenger, String text, {bool bad = false}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      backgroundColor: bad ? AppColors.riskText : AppColors.primaryDark,
      behavior: SnackBarBehavior.floating,
      content: Text(text, style: const TextStyle(fontSize: 16, color: Colors.white)),
    ));
}

/// Runs a save and shows the result. Returns true if it worked.
Future<bool> runSave(BuildContext context, Future<bool> Function() job, {String? done}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final sent = await job();
    showNote(messenger, sent ? (done ?? S.t('saved')) : S.t('saved_offline'));
    return true;
  } catch (e) {
    // A pop-up, because a message at the bottom would hide behind a sheet.
    if (context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (_) => FeedScope(
            builder: (c) => AlertDialog(
          backgroundColor: AppColors.ivory,
          icon: const Icon(Icons.cloud_off, color: AppColors.riskText, size: 40),
          content: Text(S.t(e.toString().contains('permission-denied') ? 'blocked' : 'error')),
          actions: [FilledButton(onPressed: () => Navigator.pop(c), child: Text(S.t('ok')))],
        )),
      );
    }
    return false;
  }
}

Future<bool> confirm(BuildContext context, {required String title, String? text, String? yes, Widget? body, bool danger = false}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => FeedScope(
        builder: (c) => AlertDialog(
      backgroundColor: AppColors.ivory,
      title: Text(title),
      content: body ?? (text == null ? null : Text(text)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(S.t('cancel'), style: const TextStyle(fontSize: 16))),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(96, 48),
            backgroundColor: danger ? AppColors.riskText : AppColors.primary,
          ),
          onPressed: () => Navigator.pop(c, true),
          child: Text(yes ?? S.t('ok')),
        ),
      ],
    )),
  );
  return ok ?? false;
}

/// Page content that stays readable on a wide browser window.
class PageBody extends StatelessWidget {
  final List<Widget> children;
  final double bottom;
  const PageBody({super.key, required this.children, this.bottom = 32});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(padding: EdgeInsets.fromLTRB(16, 16, 16, bottom), children: children),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 10),
        child: Row(children: [
          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleLarge)),
          if (trailing != null) trailing!,
        ]),
      );
}

class SoftIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final double size;
  const SoftIcon(this.icon, {super.key, this.color = AppColors.primary, this.background = AppColors.mist, this.size = 44});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(size * 0.3)),
        child: Icon(icon, color: color, size: size * 0.55),
      );
}

/// White card with padding, optionally tappable.
class Panel extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsetsGeometry padding;
  const Panel({super.key, required this.child, this.onTap, this.color, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Card(
          color: color,
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
        ),
      );
}

/// Coloured message: always an icon and words, never colour alone.
class NoteBox extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  final Color background;
  final bool strong;
  const NoteBox(this.text, {super.key, this.icon = Icons.info_outline, this.color = AppColors.primaryDark, this.background = AppColors.mist, this.strong = false});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(14)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: TextStyle(color: color, fontSize: strong ? 19 : 15, fontWeight: strong ? FontWeight.w800 : FontWeight.w500)),
          ),
        ]),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final Widget? action;
  const EmptyState({super.key, required this.icon, required this.title, required this.text, this.action});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
        child: Column(children: [
          SoftIcon(icon, size: 88),
          const SizedBox(height: 18),
          Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ]),
      );
}

/// Big - value + control. The farmer only taps, nothing to type.
class StepperRow extends StatelessWidget {
  final String text;
  final VoidCallback? onLess; // null = already at the lowest value
  final VoidCallback? onMore;
  const StepperRow({super.key, required this.text, required this.onLess, required this.onMore});

  Widget _button(IconData icon, VoidCallback? onTap) => IconButton.filled(
        iconSize: 28,
        style: IconButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: Colors.white,
          minimumSize: const Size(52, 52),
        ),
        onPressed: onTap,
        icon: Icon(icon),
      );

  @override
  Widget build(BuildContext context) => Row(children: [
        _button(Icons.remove, onLess),
        Expanded(
          child: Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary)),
        ),
        _button(Icons.add, onMore),
      ]);
}

/// Simple coloured bar, 0 to 1.
class BarLine extends StatelessWidget {
  final double value;
  final Color color;
  const BarLine(this.value, {super.key, this.color = AppColors.primary});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0).toDouble(), minHeight: 12, color: color, backgroundColor: AppColors.mist),
      );
}

/// Pill the farmer taps to choose one thing.
class PickChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  const PickChip({super.key, required this.label, required this.selected, required this.onTap, this.icon});

  @override
  Widget build(BuildContext context) => ChoiceChip(
        avatar: icon == null ? null : Icon(icon, size: 20, color: selected ? Colors.white : AppColors.primary),
        label: Text(label,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: selected ? Colors.white : AppColors.charcoal)),
        selected: selected,
        showCheckmark: false,
        backgroundColor: Colors.white,
        selectedColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        onSelected: (_) => onTap(),
      );
}

/// اردو | English, always in sight on the coloured header.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});

  Widget _side(String code, String label) {
    final on = S.lang.value == code;
    return Material(
      color: on ? Colors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: on ? null : () => S.setLang(code),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 60),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(label,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: on ? AppColors.primary : Colors.white)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.mist, width: 1.5)),
        child: IntrinsicWidth(
          child: Row(children: [
            Expanded(child: _side('ur', 'اردو')),
            Expanded(child: _side('en', 'English')),
          ]),
        ),
      );
}

/// Save button that shows a spinner while saving.
class SaveButton extends StatelessWidget {
  final bool saving;
  final VoidCallback onPressed;
  final String? label;
  const SaveButton({super.key, required this.saving, required this.onPressed, this.label});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: saving ? null : onPressed,
          child: saving
              ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : Text(label ?? S.t('save')),
        ),
      );
}

/// Bottom sheet content that moves up with the keyboard.
class SheetBody extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const SheetBody({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
            IconButton(
                tooltip: S.t('back'), icon: const Icon(Icons.close), onPressed: () => Navigator.maybePop(context)),
          ]),
          const SizedBox(height: 12),
          ...children,
        ]),
      );
}

class FieldTitle extends StatelessWidget {
  final String text;
  const FieldTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 10),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );
}
