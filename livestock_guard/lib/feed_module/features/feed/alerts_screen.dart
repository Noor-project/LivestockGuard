import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import '../alerts/alert_store.dart';
import 'feed_item.dart';
import 'feed_text.dart';
import 'store_view.dart';
import 'widgets/buy_sheet.dart';
import 'widgets/phone_alarm_panel.dart';
import 'widgets/picture.dart';
import 'widgets/warn_days_stepper.dart';

/// Every feed with its days left and its own "alert how many days before".
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(S.t('stock_alert'))),
        body: StoreView(builder: (context, store) {
          return PageBody(children: [
            const StoreProblem(),
            const PhoneAlarmPanel(),
            const SizedBox(height: 14),
            if (store.feeds.isEmpty)
              EmptyState(icon: Icons.notifications_outlined, title: S.t('no_feed_title'), text: S.t('no_alert_feed')),
            for (final f in store.feeds) _AlertCard(f, key: ValueKey(f.id)),
            const SizedBox(height: 14),
            if (store.feeds.isNotEmpty) Text(S.t('warn_tip'), style: Theme.of(context).textTheme.bodySmall),
            const _VaccineAlerts(),
          ]);
        }),
      );
}

/// Vaccinations due within 5 days. They are recorded on the Vaccination page.
class _VaccineAlerts extends StatelessWidget {
  const _VaccineAlerts();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AlertStore.instance,
        builder: (context, _) {
          final due = AlertStore.instance.vaccineAlerts;
          final lang = S.lang.value == 'en' ? 'en' : 'ur';
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SectionTitle(S.t('vac_alerts')),
            if (due.isEmpty) NoteBox(S.t('vac_none'), icon: Icons.check_circle),
            for (final a in due)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: NoteBox('${a.title(lang)}\n${a.subtitle(lang)}',
                    icon: Icons.vaccines_outlined,
                    color: a.urgent ? AppColors.riskText : AppColors.primaryDark,
                    background: a.urgent ? AppColors.riskTint : AppColors.mist),
              ),
            if (due.isNotEmpty) Text(S.t('vac_daily'), style: Theme.of(context).textTheme.bodySmall),
          ]);
        },
      );
}

class _AlertCard extends StatelessWidget {
  final FeedItem f;
  const _AlertCard(this.f, {super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = f.daysLeft(now);
    final low = f.isLow(now);
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Picture(f.kind),
          const SizedBox(width: 12),
          Expanded(
            child: NoteBox(
              '${f.name}: ${days == null ? S.t(low ? 'finished' : 'no_daily') : fmtLeft(days)}',
              icon: low ? Icons.warning_amber_rounded : Icons.check_circle,
              color: low ? AppColors.riskText : AppColors.healthyText,
              background: low ? AppColors.riskTint : AppColors.healthyTint,
              strong: true,
            ),
          ),
        ]),
        const SizedBox(height: 10),
        Text(low ? buyAdvice(f) : S.f('alert_from', {'d': f.warnDays})),
        if (low) ...[
          Text(S.t('alert_daily'), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => showBuySheet(context, f),
              icon: const Icon(Icons.add_shopping_cart),
              label: Text(S.t('bought_btn')),
            ),
          ),
        ],
        const SizedBox(height: 14),
        Text(S.t('q_warn'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        WarnDaysStepper(item: f),
      ]),
    );
  }
}
