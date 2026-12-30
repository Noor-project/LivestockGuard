import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_tab.dart';
import 'store_view.dart';

/// Only the feeds that are running low, behind the "Low feed" card of the Home
/// page. Every feed is on the Stock part.
class LowFeedScreen extends StatelessWidget {
  const LowFeedScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(S.t('low_stock'))),
        body: StoreView(
          builder: (context, store) {
            final low = store.lowFeeds;
            return PageBody(children: [
              const StoreProblem(),
              if (low.isEmpty)
                NoteBox(S.t('no_low'),
                    icon: Icons.check_circle, color: context.colors.good, background: context.colors.goodTint)
              else
                Panel(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(children: [
                    for (final (i, f) in low.indexed) ...[
                      if (i > 0) Divider(height: 1, indent: 16, endIndent: 16, color: context.colors.border),
                      FeedRow(f),
                    ],
                  ]),
                ),
            ]);
          },
        ),
      );
}
