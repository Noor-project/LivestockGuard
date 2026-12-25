import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_store.dart';

/// Rebuilds when farm data changes, and handles loading and errors in one place.
class StoreView extends StatelessWidget {
  final Widget Function(BuildContext context, FeedStore store) builder;
  const StoreView({super.key, required this.builder});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: FeedStore.instance,
        builder: (context, _) {
          final store = FeedStore.instance;
          if (!store.ready && !store.blocked && !store.failed) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!store.ready) return Padding(padding: const EdgeInsets.all(16), child: const StoreProblem());
          return builder(context, store);
        },
      );
}

/// Shows nothing when all is well.
class StoreProblem extends StatelessWidget {
  const StoreProblem({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: FeedStore.instance,
        builder: (context, _) {
          final store = FeedStore.instance;
          if (!store.blocked && !store.failed) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              NoteBox(store.blocked ? S.t('blocked') : S.t('error'),
                  icon: Icons.cloud_off, color: AppColors.riskText, background: AppColors.riskTint),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: store.restart,
                icon: const Icon(Icons.refresh),
                label: Text(S.t('try_again')),
              ),
            ]),
          );
        },
      );
}
