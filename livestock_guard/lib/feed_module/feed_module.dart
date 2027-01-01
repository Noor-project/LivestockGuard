import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/app_colors.dart';
import 'core/app_theme.dart';
import 'core/phone_alarms.dart';
import 'core/prefs.dart';
import 'core/strings.dart';
import 'core/ui.dart';
import 'features/alerts/alert_store.dart';
import 'features/alerts/ask_alerts.dart';
import 'features/alerts/farm_alert.dart';
import 'features/alerts/reminders_screen.dart';
import 'features/alerts/vaccine_record.dart';
import 'features/feed/alarm_plan.dart';
import 'features/feed/feed_service.dart';
import 'features/feed/feed_stock_screen.dart';
import 'features/feed/feed_store.dart';
import 'features/feed/feed_tab.dart';
import 'features/feed/herd_tab.dart';
import 'features/feed/low_feed_screen.dart';
import 'features/home/home_tab.dart';

export 'features/alerts/reminders_screen.dart' show RemindersScreen;

/// The whole feed part of LivestockGuard in one widget.
///
///   await FeedModule.init(farmId: farmId);   // after login
///   await FeedModule.stop();                 // before logout
///   const FeedModule()              // the page of the Schedule tab
///   openLowFeed(context)            // "Low feed" card: only what is low
///   openFeedStock(context)          // "Feed stock" action: name, kg and days
///   const LowFeedNumber()           // the number on the "Low feed" card
///   const VaccineDueNumber()        // the number on the "Vaccines due" card
///   const FeedAttention()           // rows for "Needs attention today": low
///                                   // feed, due vaccinations, "Allow alerts"
///   const RemindersScreen()         // the page behind the "Reminders" tile
class FeedModule extends StatefulWidget {
  /// 0 = Today, 1 = Herd, 2 = Stock
  final int startTab;

  /// True when it is opened as its own page and not inside a bottom tab.
  final bool showBack;
  const FeedModule({super.key, this.startTab = 0, this.showBack = false});

  static Future<void>? _starting;

  /// Call it after login with the [farmId] of the person who is logged in.
  /// Calling it again is safe, also with another farm. Until it is called the
  /// module only waits and reads nothing.
  static Future<void> init({String? farmId}) async {
    final service = FeedService.instance;
    if (farmId != null && farmId.isNotEmpty && farmId != service.farmId) {
      service.farmId = farmId;
      await AlertStore.instance.stop();
      await FeedStore.instance.changeFarm();
    }
    if (service.farmId.isEmpty) return;
    FeedStore.instance.start(); // the data comes while the rest gets ready
    AlertStore.instance.start();
    await (_starting ??= _start());
  }

  /// Call it before logout: the next person must not see this farm.
  static Future<void> stop() async {
    FeedService.instance.farmId = '';
    await AlertStore.instance.stop();
    await FeedStore.instance.changeFarm();
    await PhoneAlarms.sync(buildAlarmPlan(const [], DateTime.now()));
  }

  static bool _follows = false;

  /// The feed has no language button of its own: it follows [locale], which the
  /// farmer changes on the Profile page. [change] is not needed any more.
  static void shareLanguage(ValueListenable<Locale> locale, [void Function(String code)? change]) {
    if (_follows) return;
    _follows = true;
    void follow() => S.lang.value = locale.value.languageCode == 'ur' ? 'ur' : 'en';
    locale.addListener(follow);
    follow();
  }

  static Future<void> _start() async {
    final font = _loadFont();
    unawaited(PhoneAlarms.refresh());
    await Prefs.load();
    // English needs no Urdu letters, so it does not wait for them.
    if (S.lang.value == 'ur') await font;
    if (PhoneAlarms.supported) {
      AlertStore.instance.addListener(_syncPhone); // it also hears the feed
      _syncPhone();
    }
    // For an app that stays open past midnight.
    Timer.periodic(const Duration(minutes: 30), (_) => FeedStore.instance.tick());
  }

  static Future<void> _loadFont() async {
    try {
      final font = FontLoader('FeedUrdu')
        ..addFont(rootBundle.load('assets/feed/urdu_400.ttf'))
        ..addFont(rootBundle.load('assets/feed/urdu_700.ttf'));
      await font.load();
    } catch (e) {
      debugPrint('Urdu font: $e'); // the device then uses its own letters
    }
  }

  /// Keeps the phone's daily alerts equal to the stock.
  static void _syncPhone() {
    final store = FeedStore.instance;
    // Before the data has arrived an empty list would delete every alert.
    final alerts = AlertStore.instance;
    if (!store.ready || !alerts.settled) return;
    PhoneAlarms.sync(buildAlarmPlan(store.feedsInUse, DateTime.now(),
        vaccines: openVaccines(alerts.vaccines), animalOf: alerts.animalOf));
  }

  @override
  State<FeedModule> createState() => _FeedModuleState();
}

class _FeedModuleState extends State<FeedModule> with WidgetsBindingObserver {
  late int _tab = widget.startTab;

  /// A part is built when it is opened for the first time, not all at once.
  late final Set<int> _opened = {widget.startTab};

  void _open(int tab) => setState(() {
        _tab = tab;
        _opened.add(tab);
      });

  /// What the back button does, the same in every language: its own page
  /// closes, Milk and Stock go to Today, and Today goes to the app's Home.
  VoidCallback? _back() {
    if (widget.showBack) return () => Navigator.maybePop(context);
    if (_tab != 0) return () => _open(0);
    final bar = context.findAncestorWidgetOfExactType<Scaffold>()?.bottomNavigationBar;
    final select = bar is NavigationBar ? bar.onDestinationSelected : null;
    return select == null ? null : () => select(0); // Home is the first tab
  }

  Widget _page(int tab) {
    if (!_opened.contains(tab)) return const SizedBox.shrink();
    return switch (tab) {
      0 => HomeTab(onStock: () => _open(2)),
      1 => const HerdTab(),
      _ => const FeedTab(),
    };
  }

  @override
  void initState() {
    super.initState();
    FeedModule.init(); // does nothing when main() has already done it
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openedFromAlert());
  }

  /// Another tab of the app was chosen: next time Feed opens on Today again,
  /// not on the part that was open last.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.showBack || Visibility.of(context)) return;
    _tab = 0;
    _opened.add(0);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    FeedStore.instance.tick(); // a new day may have started
    _openedFromAlert();
  }

  Future<void> _openedFromAlert() async {
    final id = await PhoneAlarms.takeOpened();
    if (id != null && mounted) openScreen<void>(context, const RemindersScreen());
  }

  @override
  Widget build(BuildContext context) => FeedScope(
        builder: (context) => Scaffold(
          body: Column(children: [
            _header(context),
            Expanded(
              child: IndexedStack(index: _tab, children: [for (var i = 0; i < 3; i++) _page(i)]),
            ),
          ]),
        ),
      );

  Widget _header(BuildContext context) {
    final back = _back();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 14, 16, 16),
      decoration: BoxDecoration(
          color: context.colors.header, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28))),
      child: Column(children: [
        Row(children: [
          if (back != null)
            IconButton(
              tooltip: S.t('back'),
              color: context.colors.onHeader,
              icon: const Icon(Icons.arrow_back),
              onPressed: back,
            ),
          Expanded(
            child: Text(S.t('feed_title'),
                style: TextStyle(color: context.colors.onHeader, fontSize: 26, fontWeight: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: context.colors.onHeader.withAlpha(36), borderRadius: BorderRadius.circular(16)),
          child: Row(children: [_part(0, 'today_tab'), _part(1, 'herd'), _part(2, 'stock_tab')]),
        ),
      ]),
    );
  }

  Widget _part(int i, String key) {
    final on = _tab == i;
    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        child: Material(
          color: on ? context.colors.chosenTab : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _open(i),
            child: Container(
              constraints: const BoxConstraints(minHeight: 46),
              alignment: Alignment.center,
              child: Text(S.t(key),
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700, color: on ? context.colors.onChosenTab : context.colors.onHeader)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the feed part as its own page, with a back button.
Future<void> openFeed(BuildContext context, {int tab = 0}) =>
    openScreen<void>(context, FeedModule(startTab: tab, showBack: true));

/// Only the feeds that are running low.
Future<void> openLowFeed(BuildContext context) => openScreen<void>(context, const LowFeedScreen());

/// Every feed with its kg and days, only to read.
Future<void> openFeedStock(BuildContext context) => openScreen<void>(context, const FeedStockScreen());

/// How many feeds are low now. Use it in place of a fixed number.
class LowFeedNumber extends StatelessWidget {
  final TextStyle? style;
  const LowFeedNumber({super.key, this.style});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: FeedStore.instance,
        builder: (context, _) {
          final store = FeedStore.instance;
          return Text(store.ready ? '${store.lowFeeds.length}' : '-', style: style);
        },
      );
}

/// Both numbers as text, for cards that take a String. '-' while loading.
class AlertCounts extends StatelessWidget {
  final Widget Function(BuildContext context, String lowFeed, String vaccinesDue) builder;
  const AlertCounts({super.key, required this.builder});

  @override
  // It is at the top of Home, so the question about alerts is asked from here.
  Widget build(BuildContext context) => AskAlerts(
        child: ListenableBuilder(
          listenable: AlertStore.instance,
          builder: (context, _) {
            final alerts = AlertStore.instance;
            final feed = FeedStore.instance;
            return builder(context, feed.ready ? '${feed.lowFeeds.length}' : '-',
                alerts.vaccinesReady ? '${alerts.vaccinesDue}' : '-');
          },
        ),
      );
}

/// How many vaccinations are due, by the rule of the Home page.
class VaccineDueNumber extends StatelessWidget {
  final TextStyle? style;
  const VaccineDueNumber({super.key, this.style});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AlertStore.instance,
        builder: (context, _) {
          final store = AlertStore.instance;
          return Text(store.vaccinesReady ? '${store.vaccinesDue}' : '-', style: style);
        },
      );
}

/// Rows for "Needs attention today" on the team's Home: every low feed and
/// every due vaccination, the most urgent first. Drawn like the other rows of
/// that page, also in dark mode, and in the language of the app.
class FeedAttention extends StatelessWidget {
  /// Opens the Vaccination page. Without it a vaccination row cannot be tapped.
  final VoidCallback? onVaccineTap;
  const FeedAttention({super.key, this.onVaccineTap});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([AlertStore.instance, S.lang, PhoneAlarms.allowed]),
        builder: (context, _) {
          final lang = S.lang.value == 'en' ? 'en' : 'ur';
          final alerts = AlertStore.instance.alerts;
          final off = PhoneAlarms.allowed.value == false; // only on a phone
          if (alerts.isEmpty && !off) {
            if (!FeedStore.instance.ready) return const SizedBox.shrink();
            return _card(context, Icons.check, S.tIn(lang, 'all_fine'), null, null, null);
          }
          return Column(mainAxisSize: MainAxisSize.min, children: [
            if (off) ...[
              _card(context, Icons.notifications_off_outlined, S.tIn(lang, 'alarm_off'), null,
                  _allow(context, lang), PhoneAlarms.ask),
              if (alerts.isNotEmpty) const SizedBox(height: 12),
            ],
            for (final (i, a) in alerts.indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              _card(context, a.isVaccine ? Icons.vaccines_outlined : Icons.grass, a.title(lang), a.subtitle(lang),
                  _chip(context, a, lang), a.isVaccine ? onVaccineTap : () => openLowFeed(context)),
            ],
          ]);
        },
      );

  Widget _card(
      BuildContext context, IconData icon, String title, String? subtitle, Widget? chip, VoidCallback? onTap) {
    final scheme = Theme.of(context).colorScheme;
    final c = context.colors;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: c.card,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.border)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            CircleAvatar(
                radius: 21,
                backgroundColor: scheme.primaryContainer,
                child: Icon(icon, color: scheme.onPrimaryContainer)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: scheme.onSurface)),
                if (subtitle != null)
                  Text(subtitle, style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant)),
              ]),
            ),
            if (chip != null) ...[const SizedBox(width: 8), chip],
          ]),
        ),
      ),
    );
  }

  /// Gone as soon as the farmer has allowed the alerts of the phone.
  Widget _allow(BuildContext context, String lang) => FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamilyFallback: kFeedFont),
        ),
        onPressed: PhoneAlarms.ask,
        child: Text(S.tIn(lang, 'alarm_allow')),
      );

  Widget _chip(BuildContext context, FarmAlert a, String lang) {
    final c = context.colors;
    final color = a.urgent ? c.risk : c.caution;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: a.urgent ? c.riskTint : c.cautionTint, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(a.urgent ? Icons.error_outline : Icons.warning_amber_rounded, size: 15, color: color),
        const SizedBox(width: 4),
        Text(a.chip(lang), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
      ]),
    );
  }
}
