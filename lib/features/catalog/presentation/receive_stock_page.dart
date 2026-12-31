import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../checkout/domain/sale.dart';
import '../application/store_workspace.dart';
import '../domain/inventory_cost.dart';
import '../domain/product.dart';

class ReceiveStockPage extends StatefulWidget {
  const ReceiveStockPage(this.workspace, {super.key});
  final StoreWorkspace workspace;

  @override
  State<ReceiveStockPage> createState() => _ReceiveStockPageState();
}

class _DraftLine {
  const _DraftLine({
    required this.product,
    required this.unit,
    required this.input,
  });

  final StoreProduct product;
  final ProductUnit unit;
  final PurchaseLineInput input;
}

class _ReceiveStockPageState extends State<ReceiveStockPage> {
  final _supplier = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _cost = TextEditingController();

  late Future<List<StoreProduct>> _productsFuture = widget.workspace
      .listProducts();
  StoreProduct? _selectedProduct;
  ProductUnit? _selectedUnit;
  PaymentMethod _method = PaymentMethod.cash;
  bool _costIsTotal = false;
  final List<_DraftLine> _lines = [];
  String? _lineError;
  String? _saveError;
  bool _saving = false;

  @override
  void dispose() {
    _supplier.dispose();
    _quantity.dispose();
    _cost.dispose();
    super.dispose();
  }

  int get _grandTotal => _lines.fold(0, (s, l) => s + l.input.costTotal);

  void _syncSelection(List<StoreProduct> products) {
    if (products.isEmpty) return;
    if (_selectedProduct == null ||
        !products.any((p) => p.id == _selectedProduct!.id)) {
      _selectedProduct = products.first;
      _selectedUnit = products.first.allUnits.first;
    } else {
      final refreshed = products.firstWhere(
        (p) => p.id == _selectedProduct!.id,
      );
      _selectedProduct = refreshed;
      if (_selectedUnit == null ||
          !refreshed.allUnits.any((u) => u.id == _selectedUnit!.id)) {
        _selectedUnit = refreshed.allUnits.first;
      }
    }
  }

  void _addLine() {
    final t = Language.of(context);
    final product = _selectedProduct;
    final unit = _selectedUnit;
    if (product == null || unit == null) return;
    final result = validatePurchaseLineInput(
      unitId: unit.id,
      quantityText: _quantity.text,
      costText: _cost.text,
      costIsTotal: _costIsTotal,
    );
    if (result.error != null) {
      setState(() {
        _lineError = switch (result.error!) {
          PurchaseLineValidationError.invalidQuantity => t(
            'Enter a whole number quantity (1 or more).',
            'Buong numero lang ang dami (1 pataas).',
          ),
          PurchaseLineValidationError.invalidCost => t(
            'Enter a valid cost above ₱0.00.',
            'Maglagay ng tamang puhunan na mas mataas sa ₱0.00.',
          ),
          PurchaseLineValidationError.costOverflow => t(
            'Line cost is too large.',
            'Sobrang laki ng halaga.',
          ),
        };
      });
      return;
    }
    setState(() {
      _lineError = null;
      _saveError = null;
      _lines.add(
        _DraftLine(product: product, unit: unit, input: result.value!),
      );
      _quantity.text = '1';
      _cost.clear();
    });
  }

  Future<Map<String, int>?> _confirmCostWarnings(
    List<CostIncreaseWarning> warnings,
  ) async {
    final t = Language.of(context);
    final controllers = {
      for (final w in warnings) w.baseUnitId: TextEditingController(),
    };
    String? dialogError;
    try {
      return await showDialog<Map<String, int>>(
        context: context,
        builder: (dialog) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(t('Supplier cost increased', 'Tumaas ang puhunan')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    t(
                      'Review new costs below. Leave the selling price blank to keep the current price.',
                      'Suriin ang bagong puhunan. Iwanang blangko para panatilihin ang dating presyo.',
                    ),
                  ),
                  if (dialogError != null) ...[
                    gap,
                    Text(
                      dialogError!,
                      style: TextStyle(
                        color: context.colors.danger,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  for (final w in warnings) ...[
                    const Divider(height: 20),
                    Text(w.productName, style: strong),
                    Text(
                      t(
                        'Previous cost: ${pesos(w.previousCostPerPiece)}/pc',
                        'Dating puhunan: ${pesos(w.previousCostPerPiece)}/pc',
                      ),
                    ),
                    Text(
                      t(
                        'New cost: ${pesos(w.newCostPerPiece)}/pc',
                        'Bagong puhunan: ${pesos(w.newCostPerPiece)}/pc',
                      ),
                      style: TextStyle(
                        color: context.colors.danger,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (w.movingAverageAfter != null)
                      Text(
                        t(
                          'Moving average after receipt: ${pesos(w.movingAverageAfter!)}/pc',
                          'Bagong average cost: ${pesos(w.movingAverageAfter!)}/pc',
                        ),
                      ),
                    Text(
                      t(
                        'Current selling price: ${pesos(w.currentSellingPrice)}',
                        'Kasalukuyang presyo: ${pesos(w.currentSellingPrice)}',
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      key: ValueKey('new-price-${w.productId}'),
                      controller: controllers[w.baseUnitId],
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: t(
                          'New selling price (optional)',
                          'Bagong presyo (opsyonal)',
                        ),
                        hintText: decimalAmount(w.currentSellingPrice),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: Text(t('Cancel', 'Kanselahin')),
              ),
              FilledButton(
                key: const ValueKey('confirm-cost-warning'),
                onPressed: () {
                  final updates = <String, int>{};
                  for (final w in warnings) {
                    final raw = controllers[w.baseUnitId]!.text.trim();
                    if (raw.isEmpty) continue;
                    final parsed = parseCash(raw);
                    if (parsed == null || parsed <= 0) {
                      setDialogState(() {
                        dialogError = t(
                          'Enter a valid selling price above ₱0.00 or leave blank.',
                          'Maglagay ng tamang presyo o iwanang blangko.',
                        );
                      });
                      return;
                    }
                    updates[w.baseUnitId] = parsed;
                  }
                  Navigator.pop(dialog, updates);
                },
                child: Text(t('Save Purchase', 'I-save ang bili')),
              ),
            ],
          ),
        ),
      );
    } finally {
      for (final c in controllers.values) {
        c.dispose();
      }
    }
  }

  Future<void> _save() async {
    if (_saving || _lines.isEmpty) return;
    final t = Language.of(context);
    final draft = PurchaseDraft(
      lines: [for (final l in _lines) l.input],
      supplier: _supplier.text,
      method: _method,
    );
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final warnings = await widget.workspace.previewPurchase(draft);
      if (!mounted) return;
      var priceUpdates = const <String, int>{};
      if (warnings.isNotEmpty) {
        setState(() => _saving = false);
        final confirmed = await _confirmCostWarnings(warnings);
        if (confirmed == null || !mounted) return;
        priceUpdates = confirmed;
        setState(() => _saving = true);
      }
      await widget.workspace.recordPurchase(draft, priceUpdates: priceUpdates);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = t(
          'Could not save purchase. Check storage and retry.',
          'Hindi na-save ang bili. Subukang muli.',
        );
      });
    }
  }

  Future<void> _confirmExit() async {
    if (_saving) return;
    if (_lines.isEmpty) {
      Navigator.pop(context);
      return;
    }
    final t = Language.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(
          t('Discard stock receipt?', 'Itapon ang listahan ng restock?'),
        ),
        content: Text(
          t(
            'You have ${_lines.length} unsaved item(s) in this purchase.',
            'May ${_lines.length} hindi pa naka-save na paninda sa restock na ito.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t('Keep editing', 'Ituloy')),
          ),
          FilledButton(
            key: const ValueKey('confirm-discard-receive-stock'),
            style: dialogConfirmButtonStyle(dialog),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Discard', 'Itapon')),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return PopScope(
      canPop: _lines.isEmpty && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: DemoPage(
        title: t('Receive Stock', 'Mag-restock'),
        activeTab: AppTab.products,
        showBottomNav: false,
        back: _saving ? null : _confirmExit,
        child: FutureBuilder<List<StoreProduct>>(
          future: _productsFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return SariEmptyState(
                icon: Icons.error_outline_rounded,
                title: t(
                  'Cannot load products',
                  'Hindi mabuksan ang mga paninda',
                ),
                subtitle: t(
                  'Check device storage and retry.',
                  'Tingnan ang espasyo at subukang muli.',
                ),
                actionLabel: t('Retry', 'Subukang muli'),
                onAction: () => setState(() {
                  _productsFuture = widget.workspace.listProducts();
                }),
              );
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final products = snapshot.data ?? const [];
            _syncSelection(products);
            if (products.isEmpty) {
              return Center(
                child: Text(
                  t(
                    'Add a product first before receiving stock.',
                    'Magdagdag muna ng paninda bago mag-restock.',
                  ),
                  textAlign: TextAlign.center,
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      TextField(
                        key: const ValueKey('purchase-supplier'),
                        controller: _supplier,
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: t(
                            'Supplier (optional)',
                            'Supplier (opsyonal)',
                          ),
                        ),
                      ),
                      gap,
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final m in const [
                            PaymentMethod.cash,
                            PaymentMethod.gcash,
                            PaymentMethod.maya,
                          ])
                            ChoiceChip(
                              key: ValueKey('purchase-method-${m.name}'),
                              visualDensity: VisualDensity.compact,
                              label: Text(switch (m) {
                                PaymentMethod.cash => 'Cash',
                                PaymentMethod.gcash => 'GCash',
                                PaymentMethod.maya => 'Maya',
                                PaymentMethod.utang => 'Utang',
                              }),
                              selected: _method == m,
                              onSelected: (_) => setState(() => _method = m),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          borderRadius: corners,
                          border: Border.all(color: context.colors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    t(
                                      'Add item to receipt',
                                      'Magdagdag ng paninda',
                                    ),
                                    style: context.strongStyle,
                                  ),
                                ),
                                if (_selectedProduct != null &&
                                    _selectedProduct!.tracked)
                                  Text(
                                    _selectedProduct!.latestPieceCost != null
                                        ? '${_selectedProduct!.available ?? 0} ${t("pcs", "piraso")} · ${pesos(_selectedProduct!.latestPieceCost!)}/pc'
                                        : '${_selectedProduct!.available ?? 0} ${t("pcs", "piraso")}',
                                    style: TextStyle(
                                      color: context.colors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              key: const ValueKey('purchase-product'),
                              initialValue: _selectedProduct?.id,
                              decoration: InputDecoration(
                                isDense: true,
                                labelText: t('Product', 'Paninda'),
                              ),
                              items: [
                                for (final p in products)
                                  DropdownMenuItem(
                                    value: p.id,
                                    child: Text(p.name),
                                  ),
                              ],
                              onChanged: (id) {
                                if (id == null) return;
                                final next = products.firstWhere(
                                  (p) => p.id == id,
                                );
                                setState(() {
                                  _selectedProduct = next;
                                  _selectedUnit = next.allUnits.first;
                                  _lineError = null;
                                });
                              },
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              children: [
                                for (final u in _selectedProduct!.allUnits)
                                  ChoiceChip(
                                    key: ValueKey('purchase-unit-${u.label}'),
                                    visualDensity: VisualDensity.compact,
                                    label: Text(
                                      u.isBase
                                          ? u.label
                                          : '${u.label} (${u.piecesPerUnit} pcs)',
                                    ),
                                    selected: _selectedUnit?.id == u.id,
                                    onSelected: (_) =>
                                        setState(() => _selectedUnit = u),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    key: const ValueKey('purchase-qty'),
                                    controller: _quantity,
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) =>
                                        setState(() => _lineError = null),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      labelText: t('Qty', 'Dami'),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: TextField(
                                    key: const ValueKey('purchase-cost'),
                                    controller: _cost,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    onChanged: (_) =>
                                        setState(() => _lineError = null),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      labelText: _costIsTotal
                                          ? t('Line total (₱)', 'Kabuuan (₱)')
                                          : t(
                                              'Cost / unit (₱)',
                                              'Presyo/unit (₱)',
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              children: [
                                ChoiceChip(
                                  key: const ValueKey('cost-mode-unit'),
                                  visualDensity: VisualDensity.compact,
                                  label: Text(t('Per unit', 'Bawat unit')),
                                  selected: !_costIsTotal,
                                  onSelected: (_) =>
                                      setState(() => _costIsTotal = false),
                                ),
                                ChoiceChip(
                                  key: const ValueKey('cost-mode-total'),
                                  visualDensity: VisualDensity.compact,
                                  label: Text(
                                    t('Line total', 'Kabuuang halaga'),
                                  ),
                                  selected: _costIsTotal,
                                  onSelected: (_) =>
                                      setState(() => _costIsTotal = true),
                                ),
                              ],
                            ),
                            if (_selectedUnit != null)
                              Builder(
                                builder: (context) {
                                  final preview = validatePurchaseLineInput(
                                    unitId: _selectedUnit!.id,
                                    quantityText: _quantity.text,
                                    costText: _cost.text,
                                    costIsTotal: _costIsTotal,
                                  );
                                  final val = preview.value;
                                  if (val == null) {
                                    return const SizedBox.shrink();
                                  }
                                  final totalPieces =
                                      val.quantity *
                                      _selectedUnit!.piecesPerUnit;
                                  final pieceCost = CostFraction(
                                    costTotal: val.costTotal,
                                    pieces: totalPieces,
                                  ).roundedPerPiece;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Container(
                                      key: const ValueKey(
                                        'purchase-line-preview',
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: context.colors.primarySoft,
                                        borderRadius: innerCorners,
                                      ),
                                      child: Text(
                                        t(
                                          '= $totalPieces pcs · ~${pesos(pieceCost)}/pc · Total ${pesos(val.costTotal)}',
                                          '= $totalPieces piraso · ~${pesos(pieceCost)}/piraso · Kabuuan ${pesos(val.costTotal)}',
                                        ),
                                        style: TextStyle(
                                          color: context.colors.primaryStrong,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            if (_lineError != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                _lineError!,
                                style: TextStyle(
                                  color: context.colors.danger,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                            const SizedBox(height: 6),
                            OutlinedButton.icon(
                              key: const ValueKey('add-purchase-line'),
                              onPressed: _addLine,
                              icon: const Icon(Icons.add),
                              label: Text(t('Add line', 'Idagdag')),
                            ),
                          ],
                        ),
                      ),
                      if (_saveError != null) ...[
                        gap,
                        Text(
                          _saveError!,
                          style: TextStyle(
                            color: context.colors.danger,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                      if (_lines.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(t('Receipt lines', 'Mga bibilhin'), style: strong),
                        gap,
                        for (final (i, line) in _lines.indexed)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: context.colors.primarySoft,
                                borderRadius: corners,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${line.input.quantity} × ${line.product.name} (${line.unit.label})',
                                          style: context.strongStyle,
                                        ),
                                        Text(
                                          '${line.input.quantity * line.unit.piecesPerUnit} ${t("pcs", "piraso")} · ~${pesos(CostFraction(costTotal: line.input.costTotal, pieces: line.input.quantity * line.unit.piecesPerUnit).roundedPerPiece)}/${t("pc", "piraso")} · ${pesos(line.input.costTotal)}',
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: t('Remove', 'Alisin'),
                                    onPressed: () =>
                                        setState(() => _lines.removeAt(i)),
                                    icon: const Icon(Icons.close),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                gap,
                SafeArea(
                  top: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t.total, style: strong),
                                Text(
                                  _method == PaymentMethod.cash
                                      ? t(
                                          'Deducts from cash drawer',
                                          'Ibawas sa cash drawer',
                                        )
                                      : t(
                                          'No cash drawer change',
                                          'Walang bawas sa drawer',
                                        ),
                                  style: TextStyle(
                                    color: context.colors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          MoneyText(pesos(_grandTotal)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      FilledButton(
                        key: const ValueKey('save-purchase'),
                        onPressed: _saving || _lines.isEmpty ? null : _save,
                        child: Text(t('Save Purchase', 'I-save ang bili')),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
