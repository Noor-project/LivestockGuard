import 'package:flutter/material.dart';

import '../../../screens/vaccination/vaccines_due_screen.dart'
    show VaccinesDueScreen;
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import '../feed/feed_store.dart';
import '../feed/feed_text.dart';
import '../feed/store_view.dart';
import '../feed/widgets/buy_sheet.dart';
import '../feed/widgets/phone_alarm_panel.dart';
import '../feed/widgets/warn_days_panel.dart';
import 'alert_store.dart';
import 'farm_alert.dart';
import 'reminder_sync.dart';

/// Low feed and due vaccines in one list: first what is waiting, then what is
/// done. It brings its own look, so any page can open it.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) => FeedScope(
    builder: (context) => Scaffold(
      appBar: AppBar(title: Text(S.t('reminders'))),
      body: ListenableBuilder(
        listenable: AlertStore.instance,
        builder: (context, _) {
          final store = AlertStore.instance;
          if (!FeedStore.instance.ready) return const FeedLoading();
          final waiting = store.alerts;
          final done = store.done;
          return PageBody(
            children: [
              const PhoneAlarmPanel(),
              SectionTitle(S.line('${S.t('waiting')} (${waiting.length})')),
              if (waiting.isEmpty)
                NoteBox(
                  S.t('all_fine'),
                  icon: Icons.check_circle,
                  color: context.colors.good,
                  background: context.colors.goodTint,
                ),
              for (final a in waiting) _waiting(context, a),
              if (FeedStore.instance.feeds.isNotEmpty) ...[
                const SizedBox(height: 12),
                WarnDaysPanel(
                  key: const ValueKey('warn days'),
                  days: FeedStore.instance.warnDays,
                ),
              ],
              if (done.isNotEmpty) ...[
                SectionTitle(S.t('done_word')),
                for (final r in done) _done(context, r),
              ],
            ],
          );
        },
      ),
    ),
  );

  Widget _waiting(BuildContext context, FarmAlert a) {
    final c = context.colors;
    final color = a.urgent ? c.risk : c.caution;
    final lang = S.lang.value;
    return Panel(
      onTap: () => _open(context, a),
      child: Row(
        children: [
          SoftIcon(a.isVaccine ? Icons.vaccines_outlined : Icons.grass),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.title(lang),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Row(
                  children: [
                    Icon(
                      a.urgent
                          ? Icons.error_outline
                          : Icons.warning_amber_rounded,
                      size: 18,
                      color: c.text,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        a.subtitle(lang),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: a.urgent ? c.riskTint : c.cautionTint,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              a.chip(lang),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// A low feed opens the buying sheet, a vaccine opens the vaccines page.
  void _open(BuildContext context, FarmAlert a) {
    final feed = a.feed;
    if (feed != null) {
      showBuySheet(context, feed);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const VaccinesDueScreen()),
      );
    }
  }

  Widget _done(BuildContext context, ReminderRow r) {
    final feed = r.isFeed ? FeedStore.instance.feedById(r.sourceId) : null;
    final day = r.doneAt;
    return Panel(
      child: Row(
        children: [
          SoftIcon(
            Icons.check,
            color: context.colors.good,
            background: context.colors.goodTint,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feed == null ? r.title : S.f('stock_of', {'f': feed.name}),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  day == null
                      ? S.t('done_word')
                      : S.line('${S.t('done_word')}: ${fmtDate(day)}'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
