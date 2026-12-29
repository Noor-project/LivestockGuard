import 'dart:async';
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_theme.dart';
import 'prefs.dart';
import 'strings.dart';

/// Small shared building blocks, so every screen looks the same.

const kNumberKeyboard = TextInputType.numberWithOptions(decimal: true);

/// Language and theme of the feed module. With this around
/// every page it has its own text sizes, in the light or dark colours of the app.
class FeedScope extends StatelessWidget {
  final WidgetBuilder builder;
  const FeedScope({super.key, required this.builder});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([S.lang, Prefs.mann]),
        builder: (context, _) => Theme(
          data: feedThemeOf(context),
          // The key draws everything again when the language changes. Left to
          // right or right to left is decided by the app (lib/main.dart), so all
          // tabs look alike.
          child: KeyedSubtree(key: ValueKey('${S.lang.value} ${Prefs.mann.value}'), child: Builder(builder: builder)),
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
      backgroundColor: context.colors.page,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => FeedScope(builder: (_) => child),
    );

/// A short message at the bottom. With [undo] it has an "Undo" button and stays
/// a little longer.
void showNote(ScaffoldMessengerState messenger, String text, {bool bad = false, VoidCallback? undo}) {
  messenger.hideCurrentSnackBar();
  final note = messenger.showSnackBar(SnackBar(
    backgroundColor: bad ? AppColors.riskText : AppColors.primaryDark,
    behavior: SnackBarBehavior.floating,
    content: Text(text, style: const TextStyle(fontSize: 15, color: Colors.white)),
    action: undo == null
        ? null
        : SnackBarAction(label: S.t('undo'), textColor: const Color(0xFFFFB870), onPressed: undo),
  ));
  if (undo == null) return;
  // Newer Flutter keeps a message with a button until it is tapped.
  final timer = Timer(const Duration(seconds: 8), note.close);
  note.closed.then((_) => timer.cancel());
}

/// Runs [undo] and says how it went. The page it came from may be closed.
Future<void> _runUndo(ScaffoldMessengerState messenger, Future<bool> Function() undo) async {
  try {
    await undo();
    if (messenger.mounted) showNote(messenger, S.t('undone'));
  } catch (e) {
    debugPrint('Feed: $e');
    if (messenger.mounted) showNote(messenger, S.t('error'), bad: true);
  }
}

/// Runs a save and shows the result. Returns true if it worked.
Future<bool> runSave(BuildContext context, Future<bool> Function() job,
    {String? done, Future<bool> Function()? undo}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final sent = await job();
    showNote(messenger, sent ? (done ?? S.t('saved')) : S.t('saved_offline'),
        undo: undo == null ? null : () => _runUndo(messenger, undo));
    return true;
  } catch (e) {
    debugPrint('Feed: $e'); // for the developer; the farmer gets plain words
    // A pop-up, because a message at the bottom would hide behind a sheet.
    if (context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (_) => FeedScope(
            builder: (c) => AlertDialog(
          backgroundColor: c.colors.page,
          icon: Icon(Icons.cloud_off, color: c.colors.risk, size: 40),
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
      backgroundColor: c.colors.page,
      title: Text(title),
      content: body ?? (text == null ? null : Text(text)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(S.t('cancel'), style: const TextStyle(fontSize: 15))),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(96, 48),
            backgroundColor: danger ? c.colors.risk : c.colors.button,
            foregroundColor: danger ? c.colors.page : c.colors.onButton,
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
          ?trailing,
        ]),
      );
}

class SoftIcon extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final Color? background;
  final double size;
  const SoftIcon(this.icon, {super.key, this.color, this.background, this.size = 44});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            color: background ?? context.colors.mist, borderRadius: BorderRadius.circular(size * 0.3)),
        child: Icon(icon, color: color ?? context.colors.primary, size: size * 0.55),
      );
}

/// Card with padding, optionally tappable.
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
  final Color? color;
  final Color? background;
  final bool strong;
  const NoteBox(this.text,
      {super.key, this.icon = Icons.info_outline, this.color, this.background, this.strong = false});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: background ?? context.colors.mist, borderRadius: BorderRadius.circular(14)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color ?? context.colors.onMist, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: TextStyle(
                    color: color ?? context.colors.onMist,
                    fontSize: strong ? 16 : 14,
                    fontWeight: strong ? FontWeight.w800 : FontWeight.w500)),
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

  Widget _button(BuildContext context, IconData icon, VoidCallback? onTap) => IconButton.filled(
        iconSize: 28,
        style: IconButton.styleFrom(
          backgroundColor: context.colors.button,
          foregroundColor: context.colors.onButton,
          disabledBackgroundColor: context.colors.mist,
          disabledForegroundColor: context.colors.muted,
          minimumSize: const Size(52, 52),
        ),
        onPressed: onTap,
        icon: Icon(icon),
      );

  @override
  Widget build(BuildContext context) => Row(children: [
        _button(context, Icons.remove, onLess),
        Expanded(
          child: Text(text,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: context.colors.primary)),
        ),
        _button(context, Icons.add, onMore),
      ]);
}

/// Simple coloured bar, 0 to 1.
class BarLine extends StatelessWidget {
  final double value;
  final Color? color;
  const BarLine(this.value, {super.key, this.color});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0).toDouble(),
            minHeight: 12,
            color: color ?? context.colors.primary,
            backgroundColor: context.colors.mist),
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
        avatar: icon == null ? null : Icon(icon, size: 20, color: selected ? context.colors.onPrimary : context.colors.primary),
        label: Text(label,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: selected ? context.colors.onPrimary : context.colors.text)),
        selected: selected,
        showCheckmark: false,
        backgroundColor: context.colors.card,
        selectedColor: context.colors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        onSelected: (_) => onTap(),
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
              ? SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: context.colors.primary))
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
