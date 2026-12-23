import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/strings.dart';
import '../../../core/ui.dart';
import '../feed_constants.dart';
import '../feed_item.dart';
import '../feed_service.dart';

/// "Alert how many days before?"  -  5 days  +
/// Saves by itself a moment after the last tap.
class WarnDaysStepper extends StatefulWidget {
  final FeedItem item;
  const WarnDaysStepper({super.key, required this.item});
  @override
  State<WarnDaysStepper> createState() => _WarnDaysStepperState();
}

class _WarnDaysStepperState extends State<WarnDaysStepper> {
  late int _days = widget.item.warnDays;
  Timer? _wait;

  @override
  void didUpdateWidget(WarnDaysStepper old) {
    super.didUpdateWidget(old);
    if (_wait == null) _days = widget.item.warnDays; // changed on another phone
  }

  void _change(int by) {
    setState(() => _days = (_days + by).clamp(kMinWarnDays, kMaxWarnDays).toInt());
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 700), _save);
  }

  Future<void> _save() async {
    final mine = _wait;
    if (mounted) await runSave(context, () => FeedService.instance.setWarnDays(widget.item, _days));
    if (_wait == mine) _wait = null; // unless the farmer tapped again meanwhile
  }

  @override
  void dispose() {
    // Leaving the screen quickly must not lose the last tap.
    if (_wait?.isActive ?? false) {
      _wait!.cancel();
      FeedService.instance.setWarnDays(widget.item, _days).ignore();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StepperRow(
        text: S.f('n_days', {'d': _days}),
        onLess: _days > kMinWarnDays ? () => _change(-1) : null,
        onMore: _days < kMaxWarnDays ? () => _change(1) : null,
      );
}
