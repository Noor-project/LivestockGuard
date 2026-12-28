import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../core/phone_alarms.dart';
import '../../../core/strings.dart';
import '../../../core/ui.dart';

/// Tells the farmer whether phone alerts can come, and fixes it with one tap.
/// With [onlyWhenOff] it is not there at all while everything works.
class PhoneAlarmPanel extends StatelessWidget {
  final bool onlyWhenOff;
  const PhoneAlarmPanel({super.key, this.onlyWhenOff = false});

  Future<void> _test(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await PhoneAlarms.test();
    showNote(messenger, S.t('test_started'));
  }

  @override
  Widget build(BuildContext context) {
    if (!PhoneAlarms.supported) return const SizedBox.shrink();
    return ValueListenableBuilder<bool?>(
      valueListenable: PhoneAlarms.allowed,
      builder: (context, allowed, _) {
        if (allowed == null || (allowed && onlyWhenOff)) return const SizedBox.shrink();
        if (!allowed) {
          return Column(children: [
            NoteBox(S.t('alarm_off'),
                icon: Icons.notifications_off_outlined, color: context.colors.risk, background: context.colors.riskTint, strong: true),
            const SizedBox(height: 10),
            SaveButton(saving: false, onPressed: PhoneAlarms.ask, label: S.t('alarm_allow')),
            const SizedBox(height: 14),
          ]);
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          NoteBox(S.t('phone_ok'), icon: Icons.check_circle, color: context.colors.good, background: context.colors.goodTint),
          if (PhoneAlarms.strictBattery) ...[
            const SizedBox(height: 10),
            NoteBox(S.t('battery_tip'), icon: Icons.battery_alert),
            TextButton.icon(
              onPressed: PhoneAlarms.openSettings,
              icon: const Icon(Icons.settings_outlined),
              label: Text(S.t('phone_settings')),
            ),
          ],
          TextButton.icon(
              onPressed: () => _test(context), icon: const Icon(Icons.notifications_active_outlined), label: Text(S.t('test_btn'))),
        ]);
      },
    );
  }
}
