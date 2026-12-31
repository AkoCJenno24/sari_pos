import 'package:flutter/material.dart';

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
  int _section = 0;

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

  Future<void> _showDrawerHelp(BuildContext context) async {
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
              key: const ValueKey('cash-drawer-help-sheet'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t('How Cash Drawer works', 'Paano gumagana ang Cash sa Kaha'),
                  style: context.titleStyle,
                ),
                const SizedBox(height: 12),
                item(
                  t('Expected drawer cash', 'Inaasahang cash sa kaha'),
                  t(
                    'Starts from Opening Cash (panukli), adds cash sales, cash utang payments, and owner capital, then subtracts cash expenses and cash withdrawals. GCash, Maya, and Utang sales do not change drawer cash.',
                    'Nagsisimula sa Panukli, nagdadagdag ng cash na benta, bayad ng utang na cash, at dagdag puhunan, at nagbabawas ng cash na gastos at kuha ng may-ari. Hindi kasama ang GCash, Maya, at Utang.',
                  ),
                ),
                item(
                  t(
                    'Closing count & variance',
                    'Bilang sa pagsasara at diperensya',
                  ),
                  t(
                    'Enter the actual cash you count at closing. Variance compares your counted cash against expected cash so you spot overages or shortages immediately.',
                    'Ilagay ang aktwal na nabilang na cash sa pagsasara. Ikinukumpara ito sa inaasahang cash para agad makita kung sobra o kulang.',
                  ),
                ),
                item(
                  t(
                    'Owner capital & personal use',
                    'Puhunan at gamit ng may-ari',
                  ),
                  t(
                    'Keep owner cash-ins, withdrawals, and items taken for home separate from store expenses so your daily profit stays accurate.',
                    'Hiwalay ang puhunan, kuha ng cash, at panindang ginamit sa bahay mula sa gastos ng tindahan para tama ang tubo.',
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
    return DemoPage(
      title: t('Cash Drawer & Owner', 'Cash at May-ari'),
      maxContentWidth: 640,
      back: _saving ? null : () => Navigator.maybePop(context),
      trailing: IconButton(
        key: const ValueKey('cash-drawer-help-button'),
        tooltip: t('How Cash Drawer works', 'Gabay sa Cash sa Kaha'),
        onPressed: () => _showDrawerHelp(context),
        icon: Icon(
          Icons.help_outline_rounded,
          color: context.colors.textSecondary,
        ),
      ),
      child: FutureBuilder(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SariLoadingView();
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return SariEmptyState(
              icon: Icons.error_outline_rounded,
              title: t(
                'Could not load cash drawer. Check storage and retry.',
                'Hindi mabuksan ang cash drawer. Subukang muli.',
              ),
              actionLabel: t('Retry', 'Subukang muli'),
              onAction: _reload,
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

          return RefreshIndicator(
            onRefresh: () async {
              final next = _load();
              setState(() {
                _dataFuture = next;
              });
              await next.then<void>((_) {}).catchError((_) {});
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 4, bottom: 56),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      key: const ValueKey('drawer-expected-summary'),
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
                          const SizedBox(height: 6),
                          Container(
                            key: const ValueKey('drawer-formula-breakdown'),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: context.colors.surface.withValues(
                                alpha: 0.7,
                              ),
                              borderRadius: innerCorners,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        t('Opening cash', 'Panukli'),
                                        style: TextStyle(
                                          color: context.colors.textSecondary,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      summary.hasOpeningCash
                                          ? pesos(summary.openingCash!)
                                          : t('Skipped', 'Hindi nilagay'),
                                      style: context.strongStyle.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        t('Cash movements', 'Galaw ng cash'),
                                        style: TextStyle(
                                          color: context.colors.textSecondary,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      signedPesos(summary.cashMovement),
                                      style: context.strongStyle.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                                if (summary.ownerCapitalIn > 0 ||
                                    summary.ownerCashWithdrawals > 0) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    t(
                                      'Includes owner capital (${pesos(summary.ownerCapitalIn)}) and cash withdrawals (${pesos(summary.ownerCashWithdrawals)}).',
                                      'Kasama ang dagdag puhunan (${pesos(summary.ownerCapitalIn)}) at kinuhang cash (${pesos(summary.ownerCashWithdrawals)}).',
                                    ),
                                    style: TextStyle(
                                      color: context.colors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 4),
                                Text(
                                  summary.hasOpeningCash
                                      ? t(
                                          'Expected cash = Opening cash + cash sales, cash utang payments, cash purchases, cash expenses & owner cash moves. Excludes GCash, Maya & personal stock.',
                                          'Inaasahang cash = Panukli + cash sales, cash bayad sa utang, cash bili, cash gastos at owner cash. Hindi kasama ang GCash, Maya at gamit sa bahay.',
                                        )
                                      : t(
                                          'Starting cash skipped (optional). Set an opening count below to compute expected drawer cash.',
                                          'Walang panukli (opsyonal). Maglagay ng panukli sa ibaba para makita ang inaasahang cash.',
                                        ),
                                  style: TextStyle(
                                    color: context.colors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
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
                    Row(
                      children: [
                        Expanded(
                          child: _DrawerSectionTab(
                            key: const ValueKey('drawer-tab-counts'),
                            label: t('Cash Count', 'Bilang'),
                            selected: _section == 0,
                            onTap: () => setState(() => _section = 0),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _DrawerSectionTab(
                            key: const ValueKey('drawer-tab-owner'),
                            label: t('Owner', 'May-ari'),
                            selected: _section == 1,
                            onTap: () => setState(() => _section = 1),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _DrawerSectionTab(
                            key: const ValueKey('drawer-tab-history'),
                            label: t(
                              'History (${moves.length})',
                              'Kasaysayan (${moves.length})',
                            ),
                            selected: _section == 2,
                            onTap: () => setState(() => _section = 2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_section == 0) ...[
                      Text(
                        t('Drawer Cash Counts', 'Bilang ng Cash Drawer'),
                        style: context.strongStyle,
                      ),
                      const SizedBox(height: 6),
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
                                'Panimula at huling bilang (opsyonal)',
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
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      labelText: t(
                                        'Opening cash (₱)',
                                        'Panukli (₱)',
                                      ),
                                      hintText: '0.00',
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
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      labelText: t(
                                        'Closing (₱)',
                                        'Huling bilang (₱)',
                                      ),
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
                    ],
                    if (_section == 1) ...[
                      Text(
                        t(
                          'Capital, Withdrawals & Personal Stock',
                          'Puhunan, Kuha ng Cash at Gamit sa Bahay',
                        ),
                        style: context.strongStyle,
                      ),
                      const SizedBox(height: 6),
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
                                'Separate from drawer counts, sales, and profit.',
                                'Hiwalay sa bilang ng drawer, benta, at tubo.',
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
                            const SizedBox(height: 6),
                            Text(
                              switch (_ownerKind) {
                                OwnerMoveKind.capitalIn => t(
                                  'Adds cash to the drawer without increasing sales or profit.',
                                  'Nagdadagdag ng cash sa drawer nang hindi nadadagdagan ang benta o tubo.',
                                ),
                                OwnerMoveKind.cashWithdrawal => t(
                                  'Deducts cash from the drawer without counting as an expense.',
                                  'Nagbabawas ng cash sa drawer nang hindi binibilang bilang gastos.',
                                ),
                                OwnerMoveKind.personalConsumption => t(
                                  'Removes tracked stock at cost with no cash drawer change.',
                                  'Nagbabawas ng stock ayon sa puhunan nang walang bawas sa drawer cash.',
                                ),
                              },
                              style: TextStyle(
                                color: context.colors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            gap,
                            if (_ownerKind ==
                                OwnerMoveKind.personalConsumption) ...[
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
                                  ),
                                  items: [
                                    for (final p in trackedProducts)
                                      DropdownMenuItem(
                                        value: p.id,
                                        child: Text(
                                          '${p.name} (${p.available ?? 0} ${t('pcs', 'piraso')})',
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
                                    labelText: t(
                                      'Pieces consumed',
                                      'Pirasong kinuha',
                                    ),
                                  ),
                                ),
                              ],
                            ] else
                              TextField(
                                key: const ValueKey('owner-amount'),
                                controller: _ownerAmountCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: t('Amount (₱)', 'Halaga (₱)'),
                                ),
                              ),
                            gap,
                            TextField(
                              key: const ValueKey('owner-notes'),
                              controller: _ownerNotesCtrl,
                              decoration: InputDecoration(
                                isDense: true,
                                labelText: t(
                                  'Notes (optional)',
                                  'Tala (opsyonal)',
                                ),
                              ),
                            ),
                            if (_ownerError != null) ...[
                              gap,
                              Text(
                                _ownerError!,
                                style: TextStyle(
                                  color: context.colors.danger,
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
                    ],
                    if (_section == 2) ...[
                      if (moves.isEmpty)
                        SariEmptyState(
                          icon: Icons.account_balance_wallet_outlined,
                          title: t(
                            'No owner movements yet',
                            'Wala pang galaw ang may-ari',
                          ),
                          subtitle: t(
                            'Capital added, cash withdrawals, and personal stock use appear here.',
                            'Makikita rito ang dagdag puhunan, kinuhang cash, at gamit sa bahay.',
                          ),
                        )
                      else ...[
                        Text(
                          t('Owner movement history', 'Kasaysayan ng may-ari'),
                          style: context.strongStyle,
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
                                border: Border.all(
                                  color: context.colors.border,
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
                                          '#${m.sequence} · ${_moveLabel(t, m.kind)}',
                                          style: context.strongStyle,
                                        ),
                                        if (m.productName != null)
                                          Text(
                                            '${m.piecesRemoved} × ${m.productName}',
                                          ),
                                        if (m.notes != null) Text(m.notes!),
                                      ],
                                    ),
                                  ),
                                  if (m.amount != null)
                                    MoneyText(
                                      pesos(m.amount!),
                                      style: context.strongStyle,
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ],
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DrawerSectionTab extends StatelessWidget {
  const _DrawerSectionTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: selected ? c.primary : c.surface,
      borderRadius: controlCorners,
      child: InkWell(
        borderRadius: controlCorners,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: controlCorners,
            border: Border.all(color: selected ? c.primary : c.border),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                color: selected ? c.onPrimary : c.textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
