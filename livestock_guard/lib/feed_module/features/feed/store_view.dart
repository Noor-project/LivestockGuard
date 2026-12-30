import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import '../../feed_module.dart' show FeedModule;
import 'feed_service.dart';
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
  bool _noFarm = false;

  @override
  void initState() {
    super.initState();
    _wait();
  }

  bool get _farmUnknown => FeedService.instance.farmId.isEmpty;

  /// Without a farm no data can ever come, so that is asked first. A moment is
  /// left for the app, which normally tells the farm by itself.
  void _wait() {
    _timer?.cancel();
    _timer = _farmUnknown
        ? Timer(const Duration(seconds: 2), _findFarm)
        : Timer(_patience, () => setState(() => _slow = true));
  }

  Future<void> _findFarm() async {
    if (!_farmUnknown) {
      _wait();
      return;
    }
    try {
      final id = await FeedService.instance.findFarm().timeout(_patience);
      if (!mounted) return;
      if (id == null) {
        setState(() => _noFarm = true);
      } else {
        await FeedModule.init(farmId: id);
        if (mounted) _wait();
      }
    } catch (e) {
      debugPrint('Farm: $e');
      if (mounted) setState(() => _slow = true);
    }
  }

  void _again() {
    setState(() {
      _slow = false;
      _noFarm = false;
    });
    if (!_farmUnknown) FeedStore.instance.restart();
    _wait();
  }

  Future<void> _makeFarm() async {
    await Navigator.pushNamed(context, '/farm-setup');
    if (mounted) _again();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _noFarm && _farmUnknown
      ? PageBody(children: [
          EmptyState(
            icon: Icons.agriculture,
            title: S.t('no_farm_title'),
            text: S.t('no_farm_text'),
            action: FilledButton(onPressed: _makeFarm, child: Text(S.t('make_farm'))),
          ),
        ])
      : Center(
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
