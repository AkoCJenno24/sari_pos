import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../application/store_workspace.dart';
import '../domain/product.dart';
import '../domain/stock_adjustment.dart';

class StockAdjustmentPage extends StatefulWidget {
  const StockAdjustmentPage(this.workspace, this.initialProduct, {super.key});
  final StoreWorkspace workspace;
  final StoreProduct initialProduct;

  @override
  State<StockAdjustmentPage> createState() => _StockAdjustmentPageState();
}

class _StockAdjustmentPageState extends State<StockAdjustmentPage> {
  final _quantity = TextEditingController();
  final _notes = TextEditingController();

  late StoreProduct _product = widget.initialProduct;
  StockAdjustmentReason? _reason;
  bool _saving = false;
  bool _changed = false;
  String? _error;
  late Future<List<StockAdjustmentRecord>> _historyFuture = widget.workspace
      .listStockAdjustments(productId: widget.initialProduct.id);

  @override
  void dispose() {
    _quantity.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final all = await widget.workspace.listProducts();
    final updated = all.where((p) => p.id == _product.id).firstOrNull;
    if (!mounted) return;
    setState(() {
      if (updated != null) _product = updated;
      _historyFuture = widget.workspace.listStockAdjustments(
        productId: _product.id,
      );
    });
  }

  String _reasonLabel(Language t, StockAdjustmentReason reason) =>
      switch (reason) {
        StockAdjustmentReason.expired => t('Expired', 'Expired'),
        StockAdjustmentReason.damaged => t('Damaged / Broken', 'Sira / Basag'),
        StockAdjustmentReason.missing => t('Missing', 'Nawawala'),
        StockAdjustmentReason.countCorrection => t(
          'Count correction',
          'Tamang bilang',
        ),
      };

  Future<void> _save() async {
    if (_saving) return;
    final t = Language.of(context);
    final reason = _reason;
    if (reason == null) {
      setState(() {
        _error = t(
          'Select a reason before saving.',
          'Pumili muna ng dahilan bago i-save.',
        );
      });
      return;
    }

    final currentAvailable = _product.available ?? 0;
    final result = reason == StockAdjustmentReason.countCorrection
        ? validateCountCorrectionInput(
            productId: _product.id,
            newCountText: _quantity.text,
            currentAvailable: currentAvailable,
            notes: _notes.text,
          )
        : validateLossAdjustmentInput(
            productId: _product.id,
            reason: reason,
            quantityText: _quantity.text,
            currentAvailable: currentAvailable,
            notes: _notes.text,
          );

    if (result.error != null) {
      setState(() {
        _error = switch (result.error!) {
          StockAdjustmentValidationError.missingReason => t(
            'Select a reason before saving.',
            'Pumili muna ng dahilan bago i-save.',
          ),
          StockAdjustmentValidationError.invalidQuantity => t(
            'Enter a whole number.',
            'Maglagay ng buong numero.',
          ),
          StockAdjustmentValidationError.zeroChange => t(
            'New count matches current stock. No change needed.',
            'Pareho lang sa kasalukuyang stock.',
          ),
          StockAdjustmentValidationError.insufficientStockForLoss => t(
            'Cannot remove more than current stock ($currentAvailable pcs).',
            'Hindi maaaring magbawas nang higit sa kasalukuyang stock ($currentAvailable piraso).',
          ),
        };
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.workspace.recordStockAdjustment(result.value!);
      _quantity.clear();
      _notes.clear();
      _changed = true;
      await _reload();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = t(
          'Could not save adjustment. Check storage and retry.',
          'Hindi na-save ang pagbabago. Subukang muli.',
        );
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final isCount = _reason == StockAdjustmentReason.countCorrection;
    return DemoPage(
      title: t('Adjust Stock', 'Ayusin ang stock'),
      activeTab: AppTab.products,
      showBottomNav: false,
      back: _saving ? null : () => Navigator.pop(context, _changed),
      child: ListView(
        children: [
          Text(
            '${_product.name} · ${t("On hand", "Stock")}: ${_product.available ?? 0} ${t("pcs", "piraso")}',
            style: context.strongStyle,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: corners,
              border: Border.all(color: context.colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t('Reason (required)', 'Dahilan (kailangan)'),
                  style: context.strongStyle,
                ),
                gap,
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final reason in StockAdjustmentReason.values)
                      ChoiceChip(
                        key: ValueKey('adj-reason-${reason.code}'),
                        label: Text(_reasonLabel(t, reason)),
                        selected: _reason == reason,
                        onSelected: (_) => setState(() {
                          _reason = reason;
                          _error = null;
                        }),
                      ),
                  ],
                ),
                gap,
                TextField(
                  key: const ValueKey('adj-qty'),
                  controller: _quantity,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: isCount
                        ? t(
                            'Actual counted pieces',
                            'Aktwal na bilang (piraso)',
                          )
                        : t('Pieces to remove', 'Bilang na aalisin'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                gap,
                TextField(
                  key: const ValueKey('adj-notes'),
                  controller: _notes,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: t('Notes (optional)', 'Tala (opsyonal)'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (_error != null) ...[
                  gap,
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                gap,
                FilledButton(
                  key: const ValueKey('save-adjustment'),
                  onPressed: _saving ? null : _save,
                  child: Text(t('Save Adjustment', 'I-save ang pagbabago')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(t('Adjustment history', 'Kasaysayan ng stock'), style: strong),
          gap,
          FutureBuilder<List<StockAdjustmentRecord>>(
            future: _historyFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final history = snapshot.data ?? const [];
              if (history.isEmpty) {
                return Text(
                  t(
                    'No stock adjustments yet.',
                    'Wala pang pagbabago sa stock.',
                  ),
                );
              }
              return Column(
                children: [
                  for (final record in history)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: context.colors.primarySoft,
                          borderRadius: corners,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '#${record.sequence} · ${_reasonLabel(t, record.reason)} (${record.piecesDelta > 0 ? '+${record.piecesDelta}' : '${record.piecesDelta}'} ${t("pcs", "piraso")})',
                              style: context.strongStyle,
                            ),
                            if (record.lossAmount > 0)
                              Text(
                                '${t("Inventory loss", "Lugi sa stock")}: ${pesos(record.lossAmount)}',
                                style: TextStyle(
                                  color: context.colors.danger,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            if (record.notes != null) Text(record.notes!),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
