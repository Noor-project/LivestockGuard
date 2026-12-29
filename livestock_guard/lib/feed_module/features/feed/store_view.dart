import 'dart:async';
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
            return const FeedLoading();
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
                  icon: Icons.cloud_off, color: context.colors.risk, background: context.colors.riskTint),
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

/// The turning circle. After [_patience] it says that the internet is slow and
/// offers to try again, so the page never looks broken.
class FeedLoading extends StatefulWidget {
  const FeedLoading({super.key});
  @override
  State<FeedLoading> createState() => _FeedLoadingState();
}

class _FeedLoadingState extends State<FeedLoading> {
  static const _patience = Duration(seconds: 8);
  Timer? _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _wait();
  }

  void _wait() => _timer = Timer(_patience, () => setState(() => _slow = true));

  void _again() {
    setState(() => _slow = false);
    _wait();
    FeedStore.instance.restart();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const CircularProgressIndicator(),
            if (_slow) ...[
              const SizedBox(height: 20),
              Text(S.t('slow_net'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _again,
                icon: const Icon(Icons.refresh),
                label: Text(S.t('try_again')),
              ),
            ],
          ]),
        ),
      );
}
