import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../application/store_workspace.dart';
import '../domain/product.dart';
import '../domain/stock_adjustment.dart';
import 'product_icons.dart';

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
        StockAdjustmentReason.expired => t('Expired', 'Paso / Expired'),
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
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                t('Stock adjustment saved.', 'Na-save ang pagbabago sa stock.'),
              ),
            ),
          );
      }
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

  bool get _hasUnsavedInput =>
      _quantity.text.trim().isNotEmpty || _notes.text.trim().isNotEmpty;

  Future<void> _confirmExit() async {
    if (_saving) return;
    if (!_hasUnsavedInput) {
      Navigator.pop(context, _changed);
      return;
    }
    final t = Language.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Discard adjustment?', 'Itapon ang pagbabago?')),
        content: Text(
          t(
            'Your stock adjustment has not been saved.',
            'Hindi pa naka-save ang pagbabago sa stock.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t('Keep editing', 'Ituloy')),
          ),
          FilledButton(
            style: dialogConfirmButtonStyle(dialog),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Discard', 'Itapon')),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.pop(context, _changed);
  }

  Future<void> _showAdjustmentHelp(BuildContext context) async {
    final t = Language.of(context);
    final c = context.colors;
    Widget item(String heading, String body) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading, style: context.strongStyle.copyWith(fontSize: 15)),
          const SizedBox(height: 2),
          Text(
            body,
            style: context.captionStyle.copyWith(
              fontSize: 13.5,
              color: c.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SingleChildScrollView(
            child: Column(
              key: const ValueKey('stock-adjustment-help-sheet'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t(
                    'How stock adjustments work',
                    'Paano gumagana ang ayos ng stock',
                  ),
                  style: context.titleStyle,
                ),
                const SizedBox(height: 12),
                item(
                  t('Count correction', 'Tamang bilang'),
                  t(
                    'Use when your shelf count differs from the app. Enter the exact pieces on hand to bring stock back in sync.',
                    'Gamitin kapag iba ang bilang sa estante kaysa sa app. Ilagay ang eksaktong piraso na hawak.',
                  ),
                ),
                item(
                  t(
                    'Damaged, expired, or missing',
                    'Sira, expired, o nawawala',
                  ),
                  t(
                    'Deducts lost units and records stock loss against today’s net profit whenever a unit cost is saved.',
                    'Nagbabawas ng nasirang stock at nagtatala ng lugi sa tubo ngayong araw kapag may nakatalang puhunan.',
                  ),
                ),
                const SizedBox(height: 4),
                FilledButton(
                  onPressed: () => Navigator.pop(sheet),
                  child: Text(t('Got it', 'Naintindihan')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final isCount = _reason == StockAdjustmentReason.countCorrection;
    final available = _product.available ?? 0;
    final isOutOrNegative = _product.isOutOfStock;
    final isLowOnly = _product.isLowStockOnly;
    final pillBg = isOutOrNegative
        ? c.dangerSoft
        : (isLowOnly ? c.warningSoft : c.elevatedSurface);
    final pillFg = isOutOrNegative
        ? c.danger
        : (isLowOnly ? c.warning : c.textPrimary);

    final previewValidation = _reason == null
        ? null
        : (isCount
              ? validateCountCorrectionInput(
                  productId: _product.id,
                  newCountText: _quantity.text,
                  currentAvailable: available,
                  notes: _notes.text,
                )
              : validateLossAdjustmentInput(
                  productId: _product.id,
                  reason: _reason,
                  quantityText: _quantity.text,
                  currentAvailable: available,
                  notes: _notes.text,
                ));
    final previewInput = previewValidation?.value;

    return PopScope(
      canPop: !_saving && !_hasUnsavedInput,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: DemoPage(
        title: t('Adjust Stock', 'Ayusin ang stock'),
        activeTab: AppTab.products,
        showBottomNav: false,
        maxContentWidth: 640,
        back: _saving ? null : _confirmExit,
        trailing: IconButton(
          key: const ValueKey('stock-adjustment-help-button'),
          tooltip: t('How stock adjustments work', 'Gabay sa ayos ng stock'),
          onPressed: () => _showAdjustmentHelp(context),
          icon: Icon(
            Icons.help_outline_rounded,
            color: context.colors.textSecondary,
          ),
        ),
        child: ListView(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: corners,
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  ProductAvatar(
                    imageKey: _product.imageKey,
                    radius: 18,
                    iconSize: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _product.name,
                          style: context.strongStyle.copyWith(fontSize: 15),
                        ),
                        Text(
                          _product.hasMissingCost
                              ? t('Missing cost', 'Walang puhunan')
                              : (_product.movingAverageCost != null
                                    ? '${t("Avg cost", "Puhunan")}: ${pesos(_product.movingAverageCost!)}/${t("pc", "piraso")}'
                                    : t(
                                        'On hand: $available pcs',
                                        'Stock: $available piraso',
                                      )),
                          style: TextStyle(
                            color: _product.hasMissingCost
                                ? c.warning
                                : c.textSecondary,
                            fontSize: 12,
                            fontWeight: _product.hasMissingCost
                                ? FontWeight.w700
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$available ${t("pcs", "piraso")}',
                      style: TextStyle(
                        color: pillFg,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: corners,
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    t('Reason (required)', 'Dahilan (kailangan)'),
                    style: context.strongStyle,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final reason in StockAdjustmentReason.values)
                        ChoiceChip(
                          key: ValueKey('adj-reason-${reason.code}'),
                          visualDensity: VisualDensity.compact,
                          label: Text(_reasonLabel(t, reason)),
                          selected: _reason == reason,
                          onSelected: (_) => setState(() {
                            _reason = reason;
                            _error = null;
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    key: const ValueKey('adj-qty'),
                    controller: _quantity,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() => _error = null),
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: isCount
                          ? t(
                              'Actual counted pieces',
                              'Aktwal na bilang (piraso)',
                            )
                          : t('Pieces to remove', 'Bilang na aalisin'),
                    ),
                  ),
                  if (previewInput != null) ...[
                    const SizedBox(height: 6),
                    Builder(
                      builder: (context) {
                        final resulting = available + previewInput.piecesDelta;
                        final deltaStr = previewInput.piecesDelta > 0
                            ? '+${previewInput.piecesDelta}'
                            : '${previewInput.piecesDelta}';
                        final estLoss =
                            previewInput.reason.isLoss &&
                                _product.movingAverageCost != null
                            ? (-previewInput.piecesDelta) *
                                  _product.movingAverageCost!
                            : null;
                        return Container(
                          key: const ValueKey('adj-preview'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: previewInput.reason.isLoss
                                ? c.dangerSoft
                                : c.primarySoft,
                            borderRadius: innerCorners,
                          ),
                          child: Text(
                            estLoss != null
                                ? t(
                                    'Change: $deltaStr pcs · New stock: $resulting pcs · Est. loss ~${pesos(estLoss)}',
                                    'Pagbabago: $deltaStr piraso · Bagong stock: $resulting · Lugi ~${pesos(estLoss)}',
                                  )
                                : t(
                                    'Change: $deltaStr pcs · New stock: $resulting pcs',
                                    'Pagbabago: $deltaStr piraso · Bagong stock: $resulting piraso',
                                  ),
                            style: TextStyle(
                              color: previewInput.reason.isLoss
                                  ? c.danger
                                  : c.primaryStrong,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 6),
                  TextField(
                    key: const ValueKey('adj-notes'),
                    controller: _notes,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: t('Notes (optional)', 'Tala (opsyonal)'),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _error!,
                      style: TextStyle(
                        color: c.danger,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  FilledButton(
                    key: const ValueKey('save-adjustment'),
                    onPressed: _saving ? null : _save,
                    child: Text(t('Save Adjustment', 'I-save ang pagbabago')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              t('Adjustment history', 'Kasaysayan ng stock'),
              style: context.strongStyle,
            ),
            gap,
            FutureBuilder<List<StockAdjustmentRecord>>(
              future: _historyFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    t(
                      'Could not load adjustment history.',
                      'Hindi mabuksan ang kasaysayan ng stock.',
                    ),
                    style: TextStyle(color: c.danger),
                  );
                }
                if (snapshot.connectionState != ConnectionState.done) {
                  return const SariLoadingView();
                }
                final history = snapshot.data ?? const [];
                if (history.isEmpty) {
                  return Text(
                    t(
                      'No stock adjustments yet.',
                      'Wala pang pagbabago sa stock.',
                    ),
                    style: TextStyle(color: c.textSecondary),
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
                            color: record.reason.isLoss
                                ? c.dangerSoft
                                : c.primarySoft,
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
                                    color: c.danger,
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
      ),
    );
  }
}
