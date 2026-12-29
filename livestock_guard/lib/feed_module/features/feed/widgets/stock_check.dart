import 'package:flutter/material.dart';
import '../../../core/strings.dart';
import '../../../core/ui.dart';
import '../feed_constants.dart';
import '../feed_item.dart';
import '../feed_service.dart';
import '../feed_text.dart';
import 'bag_weight.dart';
import 'picture.dart';

/// Once a week per feed: "Is about 14 bags of wanda left?" Yes / No.
class StockCheckCard extends StatelessWidget {
  final FeedItem item;
  const StockCheckCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final left = fmtStock(item, DateTime.now());
    return Panel(
      child: Column(children: [
        Row(children: [
          Picture(item.kind),
          const SizedBox(width: 12),
          Expanded(
            child: Text(S.f('check_q', {'f': item.name, 'q': left}), style: Theme.of(context).textTheme.titleMedium),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: FilledButton(
              onPressed: () => runSave(context, () => FeedService.instance.stockIsRight(item.id)),
              child: Text(S.t('yes')),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              onPressed: () => openSheet<void>(context, _RealStockSheet(item: item)),
              child: Text(S.t('no')),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _RealStockSheet extends StatefulWidget {
  final FeedItem item;
  const _RealStockSheet({required this.item});
  @override
  State<_RealStockSheet> createState() => _RealStockSheetState();
}

class _RealStockSheetState extends State<_RealStockSheet> {
  final _stock = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _stock.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_stock.text.trim().isEmpty) {
      setState(() => _error = S.t('write_stock'));
      return;
    }
    setState(() => _saving = true);
    final ok = await runSave(context, () => FeedService.instance.setStock(widget.item.id, parseNum(_stock.text) * bagKgOf(widget.item) / widget.item.kgPerUnit));
    if (!mounted) return;
    ok ? Navigator.pop(context) : setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => SheetBody(title: S.line('${widget.item.name}: ${S.t('q_have')}'), children: [
        TextField(
          controller: _stock,
          autofocus: true,
          keyboardType: kNumberKeyboard,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          onChanged: (_) => setState(() => _error = null),
          decoration: InputDecoration(
              suffixText: S.t(widget.item.unit),
              helperText: hasOwnWeight(widget.item.unit)
                  ? S.line('1 ${S.t(widget.item.unit)} = ${fmtKg(bagKgOf(widget.item))}')
                  : null,
              errorText: _error),
        ),
        const SizedBox(height: 20),
        SaveButton(saving: _saving, onPressed: _save),
      ]);
}
