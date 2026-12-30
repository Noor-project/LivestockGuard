import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/strings.dart';
import '../../../core/ui.dart';
import '../feed_constants.dart';
import '../feed_service.dart';
import '../feed_store.dart';

/// "Alert how many days before?"  -  5 days  +   For all feeds at once.
/// It is saved a moment after the last tap.
class WarnDaysPanel extends StatefulWidget {
  final int days;
  const WarnDaysPanel({super.key, required this.days});
  @override
  State<WarnDaysPanel> createState() => _WarnDaysPanelState();
}

class _WarnDaysPanelState extends State<WarnDaysPanel> {
  late int _days = widget.days;
  Timer? _wait;

  @override
  void didUpdateWidget(WarnDaysPanel old) {
    super.didUpdateWidget(old);
    if (_wait == null) _days = widget.days; // changed on another phone
  }

  void _change(int by) {
    setState(() => _days = (_days + by).clamp(kMinWarnDays, kMaxWarnDays).toInt());
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 700), _save);
  }

  Future<void> _save() async {
    final mine = _wait;
    if (mounted) {
      await runSave(context, () => FeedService.instance.setWarnDays(FeedStore.instance.feeds, _days));
    }
    if (_wait == mine) _wait = null; // unless he tapped again meanwhile
  }

  @override
  void dispose() {
    // Leaving the page quickly must not lose the last tap.
    if (_wait?.isActive ?? false) {
      _wait!.cancel();
      FeedService.instance.setWarnDays(FeedStore.instance.feeds, _days).ignore();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(S.t('q_warn'), style: Theme.of(context).textTheme.titleMedium),
          Text(S.t('warn_tip'), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          StepperRow(
            text: _days == 1 ? S.t('one_day') : S.f('n_days', {'d': _days}),
            onLess: _days > kMinWarnDays ? () => _change(-1) : null,
            onMore: _days < kMaxWarnDays ? () => _change(1) : null,
          ),
        ]),
      );
}
