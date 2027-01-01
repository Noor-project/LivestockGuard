import 'package:flutter/material.dart';
import '../../core/phone_alarms.dart';
import '../../core/prefs.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import '../feed/feed_service.dart';
import 'alert_store.dart';

/// Asks a farmer once, on his first visit to the Home page, whether the phone
/// may show alerts. After "No" the line "Phone alerts are off" stays on Home.
class AskAlerts extends StatefulWidget {
  final Widget child;
  const AskAlerts({super.key, required this.child});

  @override
  State<AskAlerts> createState() => _AskAlertsState();
}

class _AskAlertsState extends State<AskAlerts> {
  final _ready = Listenable.merge([PhoneAlarms.allowed, AlertStore.instance]);
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _ready.addListener(_ask);
    WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
  }

  @override
  void dispose() {
    _ready.removeListener(_ask);
    super.dispose();
  }

  Future<void> _ask() async {
    final farm = FeedService.instance.farmId;
    // Null means the web, or that the phone has not answered yet.
    if (_busy || farm.isEmpty || PhoneAlarms.allowed.value != false) return;
    _busy = true;
    if (await Prefs.askedAlerts(farm)) return;
    // Another page is open over Home: ask when Home is in front again.
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) {
      _busy = false;
      return;
    }
    await Prefs.setAskedAlerts(farm);
    if (!mounted) return;
    final yes = await confirm(context,
        title: S.t('ask_alerts'), text: S.t('ask_alerts_text'), yes: S.t('yes'), no: S.t('no'));
    if (yes) await PhoneAlarms.ask();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
