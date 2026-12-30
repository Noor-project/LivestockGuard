import 'package:flutter/material.dart';
import '../../../core/strings.dart';
import '../../../core/ui.dart';
import '../feed_item.dart';
import '../feed_service.dart';
import '../feed_store.dart';

/// "Wanda is here 2 times. Make one of them?" Only shown when a feed was saved
/// twice; nothing is changed before the farmer taps the button.
class JoinCard extends StatefulWidget {
  final FeedStore store;
  const JoinCard(this.store, {super.key});
  @override
  State<JoinCard> createState() => _JoinCardState();
}

class _JoinCardState extends State<JoinCard> {
  bool _busy = false;

  Future<void> _join(List<FeedItem> same) async {
    setState(() => _busy = true);
    await runSave(context, () => FeedService.instance.joinFeeds(same));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final same = widget.store.savedTwice;
    if (same.isEmpty) return const SizedBox.shrink();
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(S.f('join_q', {'f': same.first.name, 'n': same.length}), style: Theme.of(context).textTheme.titleMedium),
        Text(S.t('join_text'), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        SaveButton(saving: _busy, label: S.t('join_yes'), onPressed: () => _join(same)),
      ]),
    );
  }
}
