import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_tab.dart';
import 'store_view.dart';

/// Behind the "Feed stock" button of the Home page: what is in stock, only to
/// read. Buying and adding are on the Stock part of the Feed tab.
class FeedStockScreen extends StatelessWidget {
  const FeedStockScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(S.t('feed_stock'))),
        body: StoreView(
          builder: (context, store) => PageBody(children: [
            const StoreProblem(),
            if (store.feeds.isEmpty)
              EmptyState(icon: Icons.grass, title: S.t('no_feed_title'), text: S.t('no_feed_text'))
            else
              Panel(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(children: [
                  for (final (i, f) in store.feeds.indexed) ...[
                    if (i > 0) Divider(height: 1, indent: 16, endIndent: 16, color: context.colors.border),
                    FeedRow(f, plain: true),
                  ],
                ]),
              ),
          ]),
        ),
      );
}
