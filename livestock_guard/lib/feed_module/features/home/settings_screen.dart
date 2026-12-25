import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/prefs.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import '../feed/feed_service.dart';

/// Not shown in the app now: the language is changed on the header. Kept for the
/// demo data; open it with openScreen(context, const SettingsScreen()).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false;

  Future<void> _run(Future<bool> Function() job) async {
    setState(() => _busy = true);
    await runSave(context, job);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _removeSample() async {
    final ok = await confirm(context,
        title: S.t('sample_remove_q'), text: S.t('sample_remove_text'), yes: S.t('delete_word'), danger: true);
    if (ok && mounted) await _run(FeedService.instance.removeSample);
  }

  Widget _title(IconData icon, String text) => Row(children: [
        SoftIcon(icon),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
      ]);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(S.t('settings'))),
        body: PageBody(children: [
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _title(Icons.language, S.t('language')),
              const SizedBox(height: 14),
              Wrap(spacing: 10, runSpacing: 8, children: [
                for (final e in S.languages.entries)
                  PickChip(label: e.value, selected: S.lang.value == e.key, onTap: () => S.setLang(e.key)),
              ]),
            ]),
          ),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _title(Icons.scale_outlined, S.t('measure')),
              const SizedBox(height: 14),
              Wrap(spacing: 10, runSpacing: 8, children: [
                PickChip(label: S.t('m_mann'), selected: Prefs.mann.value, onTap: () => Prefs.setMann(true)),
                PickChip(label: S.t('m_kg'), selected: !Prefs.mann.value, onTap: () => Prefs.setMann(false)),
              ]),
              const SizedBox(height: 8),
              Text(S.t('m_note')),
            ]),
          ),
          Panel(child: _title(Icons.agriculture, '${S.t('farm')}: ${FeedService.instance.farmId}')),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _title(Icons.science_outlined, S.t('sample')),
              const SizedBox(height: 10),
              Text(S.t('sample_text')),
              const SizedBox(height: 14),
              SaveButton(saving: _busy, onPressed: () => _run(FeedService.instance.addSample), label: S.t('sample_add')),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.riskText, side: const BorderSide(color: AppColors.riskText)),
                  onPressed: _busy ? null : _removeSample,
                  child: Text(S.t('sample_remove')),
                ),
              ),
            ]),
          ),
        ]),
      );
}
