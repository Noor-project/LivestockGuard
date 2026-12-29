import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../core/strings.dart';
import '../../../core/ui.dart';
import '../feed_detail_screen.dart';
import '../feed_store.dart';
import '../feed_text.dart';
import 'picture.dart';

/// What was really bought, so the farmer can check it.
class LastBuys extends StatelessWidget {
  final FeedStore store;
  const LastBuys(this.store, {super.key});

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final p in store.purchases)
        if (store.feedById(p.feedItemId) case final f?) (p, f),
    ].take(3);
    if (rows.isEmpty) return const SizedBox.shrink();
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(S.t('last_buys'), style: Theme.of(context).textTheme.titleMedium),
        for (final (p, f) in rows)
          InkWell(
            onTap: () => openScreen<void>(context, FeedDetailScreen(feedId: f.id)),
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(children: [
                Picture(f.kind, size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(S.line('${f.name}: ${fmtBought(p, f)}'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    Text(S.line('${fmtDate(p.date)}${p.cost > 0 ? '  •  ${fmtMoney(p.cost)}' : ''}'),
                        style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ),
                Icon(Icons.chevron_right, color: context.colors.primary),
              ]),
            ),
          ),
      ]),
    );
  }
}
