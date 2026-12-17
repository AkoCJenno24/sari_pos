import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../../catalog/domain/product.dart';
import '../../dashboard/domain/daily_summary.dart';
import '../domain/cash_and_expenses.dart';

class CashDrawerPage extends StatefulWidget {
  const CashDrawerPage(this.workspace, {super.key});
  final StoreWorkspace workspace;

  @override
  State<CashDrawerPage> createState() => _CashDrawerPageState();
}

class _CashDrawerPageState extends State<CashDrawerPage> {
  final _openingCtrl = TextEditingController();
  final _closingCtrl = TextEditingController();
  final _ownerAmountCtrl = TextEditingController();
  final _ownerPiecesCtrl = TextEditingController(text: '1');
  final _ownerNotesCtrl = TextEditingController();

  OwnerMoveKind _ownerKind = OwnerMoveKind.capitalIn;
  String? _selectedProductId;
  String? _drawerError;
  String? _ownerError;
  bool _saving = false;

  late Future<
    ({
      DailySummary summary,
      List<StoreProduct> products,
      List<OwnerMoveRecord> moves,
    })
  >
  _dataFuture = _load();

  Future<
    ({
      DailySummary summary,
      List<StoreProduct> products,
      List<OwnerMoveRecord> moves,
    })
  >
  _load() async {
    final summary = await widget.workspace.dailySummary();
    final products = await widget.workspace.listProducts();
    final moves = await widget.workspace.listOwnerMoves();
    return (summary: summary, products: products, moves: moves);
  }

  void _reload() {
    setState(() {
      _dataFuture = _load();
    });
  }

  @override
  void dispose() {
    _openingCtrl.dispose();
    _closingCtrl.dispose();
    _ownerAmountCtrl.dispose();
    _ownerPiecesCtrl.dispose();
    _ownerNotesCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveOpeningCash() async {
    if (_saving) return;
    final t = Language.of(context);
    final parsed = parseDrawerCashCount(_openingCtrl.text);
    if (parsed == null) {
      setState(() {
        _drawerError = t(
          'Enter a valid opening cash amount (₱0.00 or more).',
          'Maglagay ng tamang panukli (₱0.00 pataas).',
        );
      });
      return;
    }
    setState(() {
      _saving = true;
      _drawerError = null;
    });
    try {
      await widget.workspace.setOpeningCash(parsed);
      _openingCtrl.clear();
      _reload();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveClosingCash() async {
    if (_saving) return;
    final t = Language.of(context);
    final parsed = parseDrawerCashCount(_closingCtrl.text);
    if (parsed == null) {
      setState(() {
        _drawerError = t(
          'Enter a valid closing cash count (₱0.00 or more).',
          'Maglagay ng tamang bilang ng cash (₱0.00 pataas).',
        );
      });
      return;
    }
    setState(() {
      _saving = true;
      _drawerError = null;
    });
    try {
      await widget.workspace.setClosingCash(parsed);
      _closingCtrl.clear();
      _reload();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveOwnerMove(List<StoreProduct> trackedProducts) async {
    if (_saving) return;
    final t = Language.of(context);
    if (_ownerKind == OwnerMoveKind.personalConsumption) {
      final product = trackedProducts
          .where((p) => p.id == _selectedProductId)
          .firstOrNull;
      final res = validatePersonalConsumptionInput(
        productId: product?.id,
        piecesText: _ownerPiecesCtrl.text,
        availablePieces: product?.available ?? 0,
        notes: _ownerNotesCtrl.text,
      );
      if (res.error != null) {
        setState(() {
          _ownerError = switch (res.error!) {
            OwnerMoveValidationError.missingProduct => t(
              'Select a tracked product.',
              'Pumili ng paninda.',
            ),
            OwnerMoveValidationError.invalidQuantity => t(
              'Enter a whole number of pieces (1 or more).',
              'Maglagay ng buong numero (1 pataas).',
            ),
            OwnerMoveValidationError.insufficientStock => t(
              'Not enough stock on hand (${product?.available ?? 0} pcs).',
              'Kulang ang stock (${product?.available ?? 0} piraso).',
            ),
            _ => t('Invalid entry.', 'Maling detalye.'),
          };
        });
        return;
      }
      setState(() {
        _saving = true;
        _ownerError = null;
      });
      try {
        await widget.workspace.recordPersonalConsumption(res.value!);
        _ownerPiecesCtrl.text = '1';
        _ownerNotesCtrl.clear();
        _reload();
      } finally {
        if (mounted) setState(() => _saving = false);
      }
      return;
    }

    final res = validateOwnerCashMoveInput(
      kind: _ownerKind,
      amountText: _ownerAmountCtrl.text,
      notes: _ownerNotesCtrl.text,
    );
    if (res.error != null) {
      setState(() {
        _ownerError = t(
          'Enter a valid amount above ₱0.00.',
          'Maglagay ng tamang halaga na mas mataas sa ₱0.00.',
        );
      });
      return;
    }
    setState(() {
      _saving = true;
      _ownerError = null;
    });
    try {
      await widget.workspace.recordOwnerCashMove(res.value!);
      _ownerAmountCtrl.clear();
      _ownerNotesCtrl.clear();
      _reload();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _moveLabel(Language t, OwnerMoveKind kind) => switch (kind) {
    OwnerMoveKind.capitalIn => t('Add cash (Capital)', 'Dagdag puhunan'),
    OwnerMoveKind.cashWithdrawal => t('Withdraw cash', 'Kumuha ng cash'),
    OwnerMoveKind.personalConsumption => t(
      'Personal use (Stock)',
      'Gamit sa bahay',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Cash Drawer & Owner', 'Cash at May-ari'),
      back: _saving ? null : () => Navigator.maybePop(context),
      child: FutureBuilder(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: FilledButton(
                onPressed: _reload,
                child: Text(t('Retry', 'Subukang muli')),
              ),
            );
          }
          final summary = snapshot.data!.summary;
          final trackedProducts = snapshot.data!.products
              .where((p) => p.tracked)
              .toList();
          if (trackedProducts.isNotEmpty &&
              (_selectedProductId == null ||
                  !trackedProducts.any((p) => p.id == _selectedProductId))) {
            _selectedProductId = trackedProducts.first.id;
          }
          final moves = snapshot.data!.moves;

          return ListView(
            padding: const EdgeInsets.only(top: 4, bottom: 56),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.colors.primarySoft,
                  borderRadius: corners,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.hasOpeningCash
                          ? t('Expected drawer cash', 'Inaasahang cash')
                          : t('Net cash movement', 'Galaw ng cash'),
                      style: context.strongStyle,
                    ),
                    MoneyText(
                      summary.hasOpeningCash
                          ? pesos(summary.expectedCash!)
                          : signedPesos(summary.cashMovement),
                      style: context.amountStyle.copyWith(
                        fontSize: 32,
                        color: context.colors.primaryStrong,
                      ),
                    ),
                    if (!summary.hasOpeningCash)
                      Text(
                        t(
                          'Starting cash skipped (optional)',
                          'Walang panukli (opsyonal)',
                        ),
                      )
                    else
                      Text(
                        '${t("Opening cash", "Panukli")}: ${pesos(summary.openingCash!)} · ${t("Movement", "Galaw")}: ${signedPesos(summary.cashMovement)}',
                      ),
                    if (summary.closingCash != null) ...[
                      const Divider(),
                      Text(
                        '${t("Actual closing count", "Aktwal na bilang")}: ${pesos(summary.closingCash!)}',
                        style: context.strongStyle,
                      ),
                      if (summary.closingVariance != null)
                        Text(
                          summary.closingVariance == 0
                              ? t('Exact match', 'Eksakto')
                              : '${t("Difference", "Pagkakaiba")}: ${signedPesos(summary.closingVariance!)}',
                          style: TextStyle(
                            color: summary.closingVariance == 0
                                ? context.colors.primaryStrong
                                : context.colors.danger,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: corners,
                  border: Border.all(color: context.colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      t(
                        'Opening & closing count (optional)',
                        'Bilang ng drawer',
                      ),
                      style: context.strongStyle,
                    ),
                    gap,
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const ValueKey('opening-cash-field'),
                            controller: _openingCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: t('Opening cash (₱)', 'Panukli (₱)'),
                              hintText: '0.00',
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          key: const ValueKey('save-opening-cash'),
                          onPressed: _saving ? null : _saveOpeningCash,
                          child: Text(t('Set', 'Itakda')),
                        ),
                      ],
                    ),
                    gap,
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const ValueKey('closing-cash-field'),
                            controller: _closingCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: t(
                                'Closing count (₱)',
                                'Huling bilang (₱)',
                              ),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          key: const ValueKey('save-closing-cash'),
                          onPressed: _saving ? null : _saveClosingCash,
                          child: Text(t('Compare', 'Ihambing')),
                        ),
                      ],
                    ),
                    if (_drawerError != null) ...[
                      gap,
                      Text(
                        _drawerError!,
                        style: TextStyle(
                          color: context.colors.danger,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: corners,
                  border: Border.all(color: context.colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      t('Owner movements', 'Galaw ng may-ari'),
                      style: context.strongStyle,
                    ),
                    Text(
                      t(
                        'Separate from sales and profit. Personal stock use is valued at cost.',
                        'Hiwalay sa benta at tubo. Ang gamit sa bahay ay nakabase sa puhunan.',
                      ),
                      style: TextStyle(
                        color: context.colors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    gap,
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final kind in OwnerMoveKind.values)
                          ChoiceChip(
                            key: ValueKey('owner-kind-${kind.code}'),
                            label: Text(_moveLabel(t, kind)),
                            selected: _ownerKind == kind,
                            onSelected: (_) => setState(() {
                              _ownerKind = kind;
                              _ownerError = null;
                            }),
                          ),
                      ],
                    ),
                    gap,
                    if (_ownerKind == OwnerMoveKind.personalConsumption) ...[
                      if (trackedProducts.isEmpty)
                        Text(
                          t(
                            'No tracked products available.',
                            'Walang binibilang na paninda.',
                          ),
                        )
                      else ...[
                        DropdownButtonFormField<String>(
                          key: const ValueKey('owner-product'),
                          initialValue: _selectedProductId,
                          decoration: InputDecoration(
                            isDense: true,
                            labelText: t('Product', 'Paninda'),
                            border: const OutlineInputBorder(),
                          ),
                          items: [
                            for (final p in trackedProducts)
                              DropdownMenuItem(
                                value: p.id,
                                child: Text(
                                  '${p.name} (${p.available ?? 0} pcs)',
                                ),
                              ),
                          ],
                          onChanged: (v) =>
                              setState(() => _selectedProductId = v),
                        ),
                        gap,
                        TextField(
                          key: const ValueKey('owner-pieces'),
                          controller: _ownerPiecesCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            isDense: true,
                            labelText: t('Pieces consumed', 'Pirasong kinuha'),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ] else
                      TextField(
                        key: const ValueKey('owner-amount'),
                        controller: _ownerAmountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: t('Amount (₱)', 'Halaga (₱)'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    gap,
                    TextField(
                      key: const ValueKey('owner-notes'),
                      controller: _ownerNotesCtrl,
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: t('Notes (optional)', 'Tala (opsyonal)'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    if (_ownerError != null) ...[
                      gap,
                      Text(
                        _ownerError!,
                        style: const TextStyle(
                          color: error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                    gap,
                    FilledButton(
                      key: const ValueKey('save-owner-move'),
                      onPressed: _saving
                          ? null
                          : () => _saveOwnerMove(trackedProducts),
                      child: Text(t('Save Owner Entry', 'I-save')),
                    ),
                  ],
                ),
              ),
              if (moves.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  t('Owner movement history', 'Kasaysayan ng may-ari'),
                  style: strong,
                ),
                gap,
                for (final m in moves)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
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
                                  '#${m.sequence} · ${_moveLabel(t, m.kind)}',
                                  style: context.strongStyle,
                                ),
                                if (m.productName != null)
                                  Text('${m.piecesRemoved} × ${m.productName}'),
                                if (m.notes != null) Text(m.notes!),
                              ],
                            ),
                          ),
                          if (m.amount != null)
                            MoneyText(pesos(m.amount!), style: strong),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
