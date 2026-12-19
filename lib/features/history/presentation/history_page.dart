import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../domain/corrections_and_history.dart';
import '../domain/phase3_extensions.dart';

String _voidReasonLabel(Language t, VoidSaleReason r) => switch (r) {
  VoidSaleReason.wrongItems => t('Wrong items', 'Maling paninda'),
  VoidSaleReason.wrongQuantity => t('Wrong quantity', 'Maling dami'),
  VoidSaleReason.wrongPayment => t('Wrong payment', 'Maling bayad'),
  VoidSaleReason.customerCancelled => t(
    'Customer cancelled',
    'Kinansela ng customer',
  ),
};

String _returnReasonLabel(Language t, ReturnItemReason r) => switch (r) {
  ReturnItemReason.damaged => t('Damaged', 'Sira'),
  ReturnItemReason.expired => t('Expired', 'Paso / Expired'),
  ReturnItemReason.wrongItem => t('Wrong item', 'Maling paninda'),
  ReturnItemReason.customerChangedMind => t(
    'Customer changed mind',
    'Nagbago ang isip ng customer',
  ),
};

String _costRevReasonLabel(Language t, CostRevisionReason r) => switch (r) {
  CostRevisionReason.lateSupplierReceipt => t(
    'Late supplier receipt',
    'Huling resibo ng supplier',
  ),
  CostRevisionReason.missingOpeningCost => t(
    'Missing opening cost',
    'Walang panimulang puhunan',
  ),
  CostRevisionReason.costEntryError => t(
    'Cost entry error',
    'Maling nailagay na puhunan',
  ),
};

class HistoryPage extends StatefulWidget {
  const HistoryPage(this.workspace, {super.key});
  final StoreWorkspace workspace;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<FinancialHistoryEntry>> _historyFuture = widget.workspace
      .listFinancialHistory();

  void _reload() {
    setState(() {
      _historyFuture = widget.workspace.listFinancialHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Financial History', 'Kasaysayan'),
      back: () => Navigator.maybePop(context),
      child: FutureBuilder<List<FinancialHistoryEntry>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final entries = snapshot.data ?? const [];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  key: const ValueKey('open-cost-corrections'),
                  onPressed: () async {
                    final revised = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute<bool>(
                        builder: (_) => CostCorrectionPage(widget.workspace),
                      ),
                    );
                    if (revised == true && mounted) _reload();
                  },
                  icon: const Icon(Icons.edit_note),
                  label: Text(t('Fix Costs', 'Puhunan')),
                ),
              ),
              gap,
              Expanded(
                child: entries.isEmpty
                    ? SariEmptyState(
                        icon: Icons.history_rounded,
                        title: t(
                          'No activity recorded yet.',
                          'Wala pang tala.',
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 56),
                        itemCount: entries.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final e = entries[index];
                          final c = context.colors;
                          final isEditableSale =
                              e.kind == 'sale' && !e.isVoided;
                          return Material(
                            color: c.surface,
                            borderRadius: corners,
                            child: InkWell(
                              key: ValueKey('history-entry-${e.sequence}'),
                              borderRadius: corners,
                              onTap: e.kind == 'sale'
                                  ? () async {
                                      final changed =
                                          await Navigator.push<bool>(
                                            context,
                                            MaterialPageRoute<bool>(
                                              builder: (_) =>
                                                  SaleCorrectionPage(
                                                    widget.workspace,
                                                    e.operationId,
                                                  ),
                                            ),
                                          );
                                      if (changed == true && mounted) _reload();
                                    }
                                  : null,
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  borderRadius: corners,
                                  border: Border.all(
                                    color: e.isVoided ? c.danger : c.border,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            e.title,
                                            style: context.strongStyle,
                                          ),
                                          Text(
                                            '${e.businessDate} · ${e.summary}',
                                            style: TextStyle(
                                              color: c.textSecondary,
                                              fontSize: 13,
                                            ),
                                          ),
                                          if (e.notes != null) Text(e.notes!),
                                        ],
                                      ),
                                    ),
                                    if (e.amount != null)
                                      MoneyText(
                                        pesos(e.amount!),
                                        style: context.strongStyle.copyWith(
                                          color: e.isVoided
                                              ? c.danger
                                              : c.primaryStrong,
                                        ),
                                      ),
                                    if (isEditableSale)
                                      Icon(
                                        Icons.chevron_right,
                                        color: c.textSecondary,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class SaleCorrectionPage extends StatefulWidget {
  const SaleCorrectionPage(this.workspace, this.saleId, {super.key});
  final StoreWorkspace workspace;
  final String saleId;

  @override
  State<SaleCorrectionPage> createState() => _SaleCorrectionPageState();
}

class _SaleCorrectionPageState extends State<SaleCorrectionPage> {
  late Future<SaleDetailRecord?> _detailFuture = widget.workspace.getSaleDetail(
    widget.saleId,
  );
  bool _changed = false;

  void _reload() {
    setState(() {
      _detailFuture = widget.workspace.getSaleDetail(widget.saleId);
    });
  }

  Future<void> _showVoidDialog(SaleDetailRecord detail) async {
    final t = Language.of(context);
    VoidSaleReason? reason;
    var notes = '';
    String? err;
    final voided = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(t('Void Sale #${detail.sequence}?', 'I-void ang benta?')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t(
                    'This preserves the original sale as VOIDED and restores stock and debt.',
                    'Mananatili ang tala bilang VOIDED at ibabalik ang stock at utang.',
                  ),
                ),
                gap,
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final r in VoidSaleReason.values)
                      ChoiceChip(
                        key: ValueKey('void-reason-${r.code}'),
                        label: Text(_voidReasonLabel(t, r)),
                        selected: reason == r,
                        onSelected: (_) => setDialogState(() {
                          reason = r;
                          err = null;
                        }),
                      ),
                  ],
                ),
                gap,
                TextFormField(
                  onChanged: (v) => notes = v,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: t('Notes (optional)', 'Tala (opsyonal)'),
                  ),
                ),
                if (err != null) ...[
                  gap,
                  Text(err!, style: TextStyle(color: context.colors.danger)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(t('Cancel', 'Kanselahin')),
            ),
            FilledButton(
              key: const ValueKey('confirm-void-sale'),
              onPressed: () async {
                if (reason == null) {
                  setDialogState(() {
                    err = t('Select a reason first.', 'Pumili ng dahilan.');
                  });
                  return;
                }
                try {
                  await widget.workspace.voidSale(
                    VoidSaleInput(
                      saleOperationId: detail.saleId,
                      reason: reason!,
                      notes: notes,
                    ),
                  );
                } on SaleCorrectionConflict catch (conflict) {
                  setDialogState(() {
                    err = conflict == SaleCorrectionConflict.hasReturns
                        ? t(
                            'Cannot void a sale that already has returned items.',
                            'Hindi ma-void ang bentang may naibalik nang paninda.',
                          )
                        : t(
                            'This sale can no longer be voided.',
                            'Hindi na ma-void ang bentang ito.',
                          );
                  });
                  return;
                }
                if (dialog.mounted) Navigator.pop(dialog, true);
              },
              child: Text(t('Void Sale', 'I-void')),
            ),
          ],
        ),
      ),
    );
    if (voided == true && mounted) {
      _changed = true;
      _reload();
    }
  }

  Future<void> _showReturnDialog(
    SaleDetailRecord detail,
    SaleLineDetail line,
  ) async {
    final t = Language.of(context);
    var qty = 1;
    var resalable = true;
    ReturnItemReason reason = ReturnItemReason.customerChangedMind;
    final saved = await showDialog<SavedReturn>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            t('Return ${line.productName}', 'Ibalik: ${line.productName}'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        t('Quantity', 'Dami'),
                        style: strong,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: t('Decrease quantity', 'Bawasan ang dami'),
                      onPressed: qty > 1
                          ? () => setDialogState(() => qty--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('$qty / ${line.remainingReturnable}', style: strong),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: t('Increase quantity', 'Dagdagan ang dami'),
                      onPressed: qty < line.remainingReturnable
                          ? () => setDialogState(() => qty++)
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
                SwitchListTile(
                  key: const ValueKey('return-resalable-switch'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    t(
                      'Resalable (add back to stock)',
                      'Maibebenta pa (ibalik sa stock)',
                    ),
                  ),
                  value: resalable,
                  onChanged: (v) => setDialogState(() => resalable = v),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final r in ReturnItemReason.values)
                      ChoiceChip(
                        key: ValueKey('return-reason-${r.code}'),
                        label: Text(_returnReasonLabel(t, r)),
                        selected: reason == r,
                        onSelected: (_) => setDialogState(() => reason = r),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(t('Cancel', 'Kanselahin')),
            ),
            FilledButton(
              key: const ValueKey('confirm-return-line'),
              onPressed: () async {
                final res = await widget.workspace.returnSale(
                  ReturnSaleInput(
                    saleOperationId: detail.saleId,
                    lines: [
                      ReturnLineInput(
                        saleLineId: line.id,
                        quantity: qty,
                        reason: reason,
                        resalable: resalable,
                      ),
                    ],
                  ),
                );
                if (dialog.mounted) Navigator.pop(dialog, res);
              },
              child: Text(t('Confirm Return', 'Kumpirmahin')),
            ),
          ],
        ),
      ),
    );
    if (saved != null && mounted) {
      _changed = true;
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'Returned ${pesos(saved.total)} (Debt reduced ${pesos(saved.debtApplied)} · Refund ${pesos(saved.refundDue)})',
              'Ibinalik ${pesos(saved.total)} (Utang -${pesos(saved.debtApplied)} · Refund ${pesos(saved.refundDue)})',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Sale Details', 'Detalye ng Benta'),
      showBottomNav: false,
      back: () => Navigator.pop(context, _changed),
      child: FutureBuilder<SaleDetailRecord?>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final detail = snapshot.data;
          if (detail == null) {
            return Center(child: Text(t('Sale not found.', 'Hindi mahanap.')));
          }
          return ListView(
            children: [
              Text(
                '${t("Sale", "Benta")} #${detail.sequence}${detail.isVoided ? ' (VOIDED)' : ''}',
                style: amount,
              ),
              gap,
              Text(
                '${detail.businessDate} · ${pesos(detail.total)}',
                style: strong,
              ),
              if (detail.customerNickname != null)
                Text('${t("Customer", "Suki")}: ${detail.customerNickname!}'),
              const SizedBox(height: 12),
              for (final line in detail.lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: corners,
                      border: Border.all(color: context.colors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${line.quantity} × ${line.productName} (${line.unitLabel})',
                                style: context.strongStyle,
                              ),
                              Text(
                                '${pesos(line.unitPrice)} · ${t("Returned", "Naibalik")}: ${line.returnedQuantity}',
                              ),
                            ],
                          ),
                        ),
                        if (!detail.isVoided && line.remainingReturnable > 0)
                          TextButton(
                            key: ValueKey('return-line-${line.productName}'),
                            onPressed: () => _showReturnDialog(detail, line),
                            child: Text(t('Return', 'Ibalik')),
                          ),
                      ],
                    ),
                  ),
                ),
              if (!detail.isVoided) ...[
                gap,
                OutlinedButton.icon(
                  key: const ValueKey('void-sale-button'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: context.colors.danger,
                  ),
                  onPressed: () => _showVoidDialog(detail),
                  icon: const Icon(Icons.cancel_outlined),
                  label: Text(t('Void Sale', 'I-void ang Benta')),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class CostCorrectionPage extends StatefulWidget {
  const CostCorrectionPage(this.workspace, {super.key});
  final StoreWorkspace workspace;

  @override
  State<CostCorrectionPage> createState() => _CostCorrectionPageState();
}

class _CostCorrectionPageState extends State<CostCorrectionPage> {
  final _unitCost = TextEditingController();
  final _notes = TextEditingController();
  final Set<String> _selectedIds = {};
  CostRevisionReason? _reason;
  String? _error;
  bool _saving = false;
  late final Future<List<UnknownCostPartItem>> _partsFuture = widget.workspace
      .listUnknownCostParts();

  @override
  void dispose() {
    _unitCost.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _previewAndApply(List<UnknownCostPartItem> allParts) async {
    final t = Language.of(context);
    final selected = allParts
        .where((p) => _selectedIds.contains(p.partId))
        .toList();
    if (selected.isEmpty) {
      setState(
        () => _error = t('Select at least one sale.', 'Pumili ng benta.'),
      );
      return;
    }
    final cost = parseCash(_unitCost.text.trim());
    if (cost == null || cost < 0) {
      setState(() => _error = t('Enter a valid unit cost.', 'Tamang puhunan.'));
      return;
    }
    if (_reason == null) {
      setState(
        () => _error = t('Select a reason first.', 'Pumili ng dahilan.'),
      );
      return;
    }
    final preview = previewHistoricalCostRevision(
      selectedParts: selected,
      unitCostPerPiece: cost,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Preview cost correction', 'Suriin ang pagtatama')),
        content: Text(
          t(
            'Selected: ${preview.selectedCount} lines (${preview.totalPieces} pcs)\n'
                'Revised cost: ${pesos(preview.revisedTotalCost)}\n'
                'Revised gross profit: ${pesos(preview.revisedGrossProfit)}',
            'Napili: ${preview.selectedCount} linya (${preview.totalPieces} piraso)\n'
                'Bagong puhunan: ${pesos(preview.revisedTotalCost)}\n'
                'Bagong gross profit: ${pesos(preview.revisedGrossProfit)}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t('Cancel', 'Kanselahin')),
          ),
          FilledButton(
            key: const ValueKey('confirm-cost-revision'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Confirm', 'Kumpirmahin')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.workspace.applyCostRevision(
        CostRevisionInput(
          partIds: _selectedIds.toList(),
          unitCostPerPiece: cost,
          reason: _reason,
          notes: _notes.text,
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Fix Costs', 'Puhunan'),
      showBottomNav: false,
      back: _saving ? null : () => Navigator.pop(context, false),
      child: FutureBuilder<List<UnknownCostPartItem>>(
        future: _partsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final parts = snapshot.data ?? const [];
          if (parts.isEmpty) {
            return Center(
              child: Text(
                t(
                  'No sales with missing costs right now.',
                  'Walang bentang kulang ang puhunan.',
                ),
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t('Historical Cost Correction', 'Ayusin ang Puhunan'),
                style: amount,
              ),
              gap,
              TextField(
                key: const ValueKey('cost-rev-unit-cost'),
                controller: _unitCost,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  labelText: t(
                    'Unit cost per piece (₱)',
                    'Puhunan bawat piraso (₱)',
                  ),
                ),
              ),
              gap,
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final r in CostRevisionReason.values)
                    ChoiceChip(
                      key: ValueKey('cost-rev-reason-${r.code}'),
                      label: Text(_costRevReasonLabel(t, r)),
                      selected: _reason == r,
                      onSelected: (_) => setState(() {
                        _reason = r;
                        _error = null;
                      }),
                    ),
                ],
              ),
              if (_error != null) ...[
                gap,
                Text(_error!, style: TextStyle(color: context.colors.danger)),
              ],
              gap,
              Expanded(
                child: ListView(
                  children: [
                    for (final p in parts)
                      CheckboxListTile(
                        value: _selectedIds.contains(p.partId),
                        onChanged: (v) => setState(() {
                          if (v == true) {
                            _selectedIds.add(p.partId);
                          } else {
                            _selectedIds.remove(p.partId);
                          }
                        }),
                        title: Text(
                          '#${p.saleSequence} · ${p.productName} (${p.pieces} pcs)',
                        ),
                        subtitle: Text(
                          '${p.businessDate} · ${pesos(p.revenue)}',
                        ),
                      ),
                  ],
                ),
              ),
              gap,
              FilledButton(
                key: const ValueKey('preview-cost-revision'),
                onPressed: _saving ? null : () => _previewAndApply(parts),
                child: Text(t('Preview & Confirm', 'Suriin at I-save')),
              ),
            ],
          );
        },
      ),
    );
  }
}
