import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../../catalog/domain/stock_adjustment.dart';
import '../../customers/domain/customer.dart';
import '../../customers/presentation/customers_page.dart';
import '../application/checkout.dart';
import '../application/sale_store.dart';
import '../domain/sale.dart';
import 'receipt.dart';

// PopScope rebuilds on the next frame. Read the lock at the point of
// navigation too, including direct pops that bypass maybePop.
class PaymentRoute extends MaterialPageRoute<void> {
  PaymentRoute(this.checkout)
    : super(
        builder: (context) => ValueListenableBuilder(
          valueListenable: checkout,
          builder: (context, sale, _) {
            if (sale.completed) {
              return Receipt(
                sale,
                checkout,
                onNewSale: () {
                  checkout.reset();
                  Navigator.pop(context);
                },
              );
            }
            if (checkout.locked) return PaymentProgress(checkout);
            return Payment(checkout);
          },
        ),
      );

  final Checkout checkout;

  @override
  RoutePopDisposition get popDisposition => checkout.canLeavePayment
      ? super.popDisposition
      : RoutePopDisposition.doNotPop;

  @override
  bool didPop(void result) => checkout.canLeavePayment && super.didPop(result);
}

enum _ShortageChoice { cancel, updateStock, sellAnyway }

Future<void> _handleShortage(
  BuildContext context,
  Checkout checkout,
  StoreWorkspace workspace,
) async {
  final shortages = await workspace.checkShortages(checkout.value);
  if (!context.mounted || shortages.isEmpty) return;
  final t = Language.of(context);
  final choice = await showDialog<_ShortageChoice>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(t('Not enough stock', 'Kulang ang stock')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in shortages)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                t(
                  '${item.productName}: ${item.available} left, selling ${item.requested} (will be ${item.resultingStock})',
                  '${item.productName}: ${item.available} natitira, benta ${item.requested} (magiging ${item.resultingStock})',
                ),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          key: const ValueKey('shortage-cancel'),
          onPressed: () => Navigator.pop(dialog, _ShortageChoice.cancel),
          child: Text(t('Cancel', 'Kanselahin')),
        ),
        TextButton(
          key: const ValueKey('shortage-update-stock'),
          onPressed: () => Navigator.pop(dialog, _ShortageChoice.updateStock),
          child: Text(t('Update Stock', 'Ayusin ang stock')),
        ),
        FilledButton(
          key: const ValueKey('shortage-sell-anyway'),
          style: dialogConfirmButtonStyle(dialog),
          onPressed: () => Navigator.pop(dialog, _ShortageChoice.sellAnyway),
          child: Text(t('Sell Anyway', 'Ibenta pa rin')),
        ),
      ],
    ),
  );
  if (!context.mounted || choice == null || choice == _ShortageChoice.cancel) {
    return;
  }

  if (choice == _ShortageChoice.updateStock) {
    final controllers = {
      for (final item in shortages)
        item.productId: TextEditingController(text: '${item.requested}'),
    };
    String? err;
    var saving = false;
    try {
      final updated = await showDialog<bool>(
        context: context,
        builder: (dialog) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(t('Update stock count', 'Ayusin ang bilang ng stock')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final item in shortages) ...[
                    Text(
                      '${item.productName} (${t("now", "ngayon")}: ${item.available})',
                      style: strong,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      key: ValueKey('update-stock-${item.productId}'),
                      controller: controllers[item.productId],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: t('Actual count (pcs)', 'Aktwal na bilang'),
                      ),
                    ),
                    gap,
                  ],
                  if (err != null)
                    Text(
                      err!,
                      style: TextStyle(
                        color: context.colors.danger,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(t('Cancel', 'Kanselahin')),
              ),
              FilledButton(
                key: const ValueKey('confirm-update-stock'),
                style: dialogConfirmButtonStyle(context),
                onPressed: saving
                    ? null
                    : () async {
                        final inputs = <StockAdjustmentInput>[];
                        for (final item in shortages) {
                          final parsed = validateCountCorrectionInput(
                            productId: item.productId,
                            newCountText: controllers[item.productId]!.text,
                            currentAvailable: item.available,
                          );
                          if (parsed.error ==
                              StockAdjustmentValidationError.zeroChange) {
                            continue;
                          }
                          if (parsed.error != null) {
                            setDialogState(() {
                              err = t(
                                'Enter a valid whole number (0 or more).',
                                'Maglagay ng buong numero (0 pataas).',
                              );
                            });
                            return;
                          }
                          inputs.add(parsed.value!);
                        }
                        setDialogState(() => saving = true);
                        try {
                          for (final input in inputs) {
                            await workspace.recordStockAdjustment(input);
                          }
                          if (dialog.mounted) Navigator.pop(dialog, true);
                        } finally {
                          if (dialog.mounted) {
                            setDialogState(() => saving = false);
                          }
                        }
                      },
                child: Text(t('Save Stock', 'I-save ang stock')),
              ),
            ],
          ),
        ),
      );
      if (updated == true && context.mounted) {
        final remaining = await workspace.checkShortages(checkout.value);
        if (!context.mounted) return;
        if (remaining.isEmpty) {
          await _submit(context, checkout);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                t(
                  'Stock updated. Tap confirm again to finish the sale.',
                  'Naayos ang stock. Pindutin ulit ang kumpirma.',
                ),
              ),
            ),
          );
        }
      }
    } finally {
      for (final c in controllers.values) {
        c.dispose();
      }
    }
    return;
  }

  // Sell Anyway requires explicit second confirmation before negative stock.
  final confirmedOverride = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(
        t('Confirm negative stock?', 'Kumpirmahin ang negatibong stock?'),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t(
              'Excess units will be flagged as missing cost until corrected:',
              'Ang sobrang benta ay mamarkahang walang puhunan:',
            ),
          ),
          gap,
          for (final item in shortages)
            Text(
              '${item.productName}: ${item.available} → ${item.resultingStock} pcs',
              style: strong,
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(t('Cancel', 'Kanselahin')),
        ),
        FilledButton(
          key: const ValueKey('shortage-confirm-override'),
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(t('Confirm Override', 'Kumpirmahin')),
        ),
      ],
    ),
  );
  if (confirmedOverride == true && context.mounted) {
    checkout.setShortageOverride(true);
    await _submit(context, checkout);
  }
}

Future<void> _handleCreditLimit(
  BuildContext context,
  Checkout checkout,
  StoreWorkspace workspace,
) async {
  final check = await workspace.checkCreditLimit(checkout.value);
  if (!context.mounted || check == null || !check.exceedsLimit) return;
  final t = Language.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(t('Credit limit exceeded', 'Lampas sa credit limit')),
      content: Text(
        t(
          'Proposed balance (${pesos(check.proposedBalance)}) exceeds the ${pesos(check.creditLimit!)} limit by ${pesos(check.exceededBy)}.',
          'Ang magiging utang (${pesos(check.proposedBalance)}) ay lampas nang ${pesos(check.exceededBy)} sa limit na ${pesos(check.creditLimit!)}.',
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('checkout-limit-cancel'),
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(t('Cancel', 'Kanselahin')),
        ),
        FilledButton(
          key: const ValueKey('checkout-limit-override'),
          style: dialogConfirmButtonStyle(dialog),
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(t('Override & Confirm', 'Ituloy pa rin')),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    checkout.setLimitOverride(true);
    await _submit(context, checkout);
  }
}

Future<CustomerAccount?> _pickCustomer(
  BuildContext context,
  StoreWorkspace workspace,
) async {
  final t = Language.of(context);
  final customers = await workspace.listCustomers();
  if (!context.mounted) return null;
  var query = '';
  final chosen = await showModalBottomSheet<CustomerAccount>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, setSheetState) {
        final q = query.trim().toLowerCase();
        final filtered = q.isEmpty
            ? customers
            : customers
                  .where(
                    (c) =>
                        c.nickname.toLowerCase().contains(q) ||
                        (c.mobile?.toLowerCase().contains(q) ?? false),
                  )
                  .toList();
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheet).bottom,
          ),
          child: SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheet).height * 0.78,
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      t('Select customer', 'Pumili ng suki'),
                      style: sheet.strongStyle,
                    ),
                    gap,
                    if (customers.length > 3) ...[
                      TextField(
                        key: const ValueKey('pick-customer-search'),
                        onChanged: (v) => setSheetState(() => query = v),
                        decoration: InputDecoration(
                          isDense: true,
                          prefixIcon: const Icon(Icons.search),
                          hintText: t('Search suki...', 'Maghanap ng suki...'),
                        ),
                      ),
                      gap,
                    ],
                    if (customers.isEmpty)
                      Text(
                        t(
                          'No customers yet. Add one below.',
                          'Wala pang suki. Magdagdag sa ibaba.',
                        ),
                      )
                    else if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          t('No matching customer.', 'Walang nahanap na suki.'),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      Flexible(
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            for (final c in filtered)
                              ListTile(
                                key: ValueKey('pick-customer-${c.nickname}'),
                                title: Text(
                                  c.nickname,
                                  style: sheet.strongStyle,
                                ),
                                subtitle: Text(
                                  '${t("Balance", "Utang")}: ${pesos(c.balance)}'
                                  '${c.creditLimit != null ? ' · ${t("Limit", "Limit")}: ${pesos(c.creditLimit!)}' : ''}',
                                ),
                                onTap: () => Navigator.pop(sheet, c),
                              ),
                          ],
                        ),
                      ),
                    gap,
                    OutlinedButton.icon(
                      key: const ValueKey('checkout-add-customer'),
                      onPressed: () async {
                        final beforeIds = customers.map((c) => c.id).toSet();
                        final added = await Navigator.push<bool>(
                          sheet,
                          MaterialPageRoute<bool>(
                            builder: (_) => AddCustomerPage(workspace),
                          ),
                        );
                        if (added == true && sheet.mounted) {
                          final updated = await workspace.listCustomers();
                          CustomerAccount? created;
                          for (final c in updated) {
                            if (!beforeIds.contains(c.id)) {
                              created = c;
                              break;
                            }
                          }
                          if (sheet.mounted) Navigator.pop(sheet, created);
                        }
                      },
                      icon: const Icon(Icons.person_add_outlined),
                      label: Text(t('Add Customer', 'Magdagdag ng suki')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
  return chosen;
}

Future<void> _submit(BuildContext context, Checkout checkout) async {
  // The form is replaced by progress while the store is writing.
  final messenger = ScaffoldMessenger.of(context);
  final t = Language.of(context);
  try {
    await checkout.confirm();
  } on SaleConflict catch (conflict) {
    if (conflict == SaleConflict.insufficientStock &&
        checkout.store is StoreWorkspace &&
        context.mounted) {
      await _handleShortage(
        context,
        checkout,
        checkout.store as StoreWorkspace,
      );
      return;
    }
    if (conflict == SaleConflict.creditLimitExceeded &&
        checkout.store is StoreWorkspace &&
        context.mounted) {
      await _handleCreditLimit(
        context,
        checkout,
        checkout.store as StoreWorkspace,
      );
      return;
    }
    if (!messenger.mounted) return;
    final message = conflict == SaleConflict.insufficientStock
        ? t(
            'Not enough demo stock. Reduce the quantity.',
            'Kulang ang stock. Bawasan ang dami.',
          )
        : t(
            'Product or sale changed. Review the cart.',
            'May pagbabago. Suriin ang benta.',
          );
    messenger.showSnackBar(SnackBar(content: Text(message)));
  } catch (_) {
    // A failed acknowledgement may follow a successful commit.
    // Until resolved, only retrying the same ID is safe.
  }
}

class PaymentProgress extends StatelessWidget {
  const PaymentProgress(this.checkout, {super.key});
  final Checkout checkout;
  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return PopScope<void>(
      canPop: false,
      child: DemoPage(
        child: Center(
          child: checkout.saving
              ? const CircularProgressIndicator()
              : ListView(
                  shrinkWrap: true,
                  children: [
                    Text(
                      t(
                        'Could not verify this sale. Retry to check the same receipt.',
                        'Hindi matiyak ang benta. Subukang muli para tingnan ang parehong resibo.',
                      ),
                      style: strong,
                    ),
                    gap,
                    FilledButton(
                      onPressed: () => _submit(context, checkout),
                      child: Text(t('Retry', 'Subukang muli')),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class Payment extends StatefulWidget {
  const Payment(this.checkout, {super.key});
  final Checkout checkout;
  @override
  State<Payment> createState() => _PaymentState();
}

class _PaymentState extends State<Payment> {
  Checkout get checkout => widget.checkout;
  CustomerAccount? _customer;
  bool _showBasket = true;

  Future<void> _selectCustomer() async {
    FocusScope.of(context).unfocus();
    final chosen = await _pickCustomer(
      context,
      checkout.store as StoreWorkspace,
    );
    if (!mounted || chosen == null) return;
    setState(() => _customer = chosen);
    checkout.selectCustomer(id: chosen.id, nickname: chosen.nickname);
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final sale = checkout.value;
    return PopScope<void>(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) checkout.clearCash();
      },
      child: DemoPage(
        trailing: MediaQuery.sizeOf(context).height < 660
            ? IconButton(
                key: const ValueKey('toggle-basket'),
                tooltip: _showBasket
                    ? t('Hide basket', 'Itago')
                    : t('View basket', 'Tingnan'),
                icon: Badge.count(
                  count: sale.count,
                  child: const Icon(Icons.shopping_basket_outlined),
                ),
                onPressed: () => setState(() => _showBasket = !_showBasket),
              )
            : null,
        title: t.review,
        showBottomNav: false,
        back: () => Navigator.maybePop(context),
        child: Builder(
          builder: (context) {
            final pendingDecimal =
                sale.cash.endsWith('.') && parseCash('${sale.cash}0') != null;
            final invalid =
                sale.cash.isNotEmpty &&
                sale.received == null &&
                !pendingDecimal;

            final customer = _customer;
            final credit =
                customer != null &&
                    customer.id == sale.customerId &&
                    sale.utangAmount > 0
                ? _CreditPreview(customer: customer, added: sale.utangAmount)
                : null;
            Widget line(
              String name,
              int price,
              int qty,
              VoidCallback remove,
              VoidCallback add,
            ) {
              return Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: context.strongStyle.copyWith(fontSize: 15),
                        ),
                        Text(
                          qty == 1
                              ? pesos(price)
                              : '$qty × ${pesos(price)} = ${pesos(price * qty)}',
                          style: context.captionStyle,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: t('Remove one $name', 'Bawasan ang $name'),
                    onPressed: () {
                      remove();
                      if (checkout.value.isEmpty) Navigator.pop(context);
                    },
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$qty', style: strong),
                  IconButton(
                    tooltip: t('Add one $name', 'Dagdagan ang $name'),
                    onPressed: add,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              );
            }

            final lines = ListView(
              shrinkWrap: true,
              primary: false,
              padding: EdgeInsets.zero,
              children: [
                for (final e in sale.items.entries)
                  line(
                    e.key.name,
                    e.key.price,
                    e.value,
                    () => checkout.remove(e.key),
                    () => checkout.add(e.key),
                  ),
                for (final e in sale.unitItems.entries)
                  line(
                    e.key.displayName,
                    e.key.price,
                    e.value,
                    () => checkout.removeUnit(e.key),
                    () => checkout.addUnit(e.key),
                  ),
                for (final e in sale.quickItems.entries)
                  line(
                    e.key.name ?? t('Quick Sale', 'Mabilisang benta'),
                    e.key.price,
                    e.value,
                    () => checkout.removeQuick(e.key),
                    () => checkout.addQuick(e.key),
                  ),
              ],
            );
            final methodLabel = switch (sale.method) {
              PaymentMethod.cash => t('Cash', 'Cash'),
              PaymentMethod.gcash => 'GCash',
              PaymentMethod.maya => 'Maya',
              PaymentMethod.utang => 'Utang',
            };
            final availableMethods = checkout.store is StoreWorkspace
                ? PaymentMethod.values
                : const [
                    PaymentMethod.cash,
                    PaymentMethod.gcash,
                    PaymentMethod.maya,
                  ];

            final methodSelector = Row(
              children: [
                for (final m in availableMethods)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Material(
                        color: sale.method == m
                            ? context.colors.primary
                            : context.colors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: controlCorners,
                          side: BorderSide(
                            color: sale.method == m
                                ? context.colors.primary
                                : context.colors.border,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Semantics(
                          selected: sale.method == m,
                          button: true,
                          child: InkWell(
                            key: ValueKey('method-${m.name}'),
                            onTap: () {
                              FocusScope.of(context).unfocus();
                              if (sale.method != m) checkout.selectMethod(m);
                            },
                            child: SizedBox(
                              height: 48,
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Text(
                                      switch (m) {
                                        PaymentMethod.cash => 'Cash',
                                        PaymentMethod.gcash => 'GCash',
                                        PaymentMethod.maya => 'Maya',
                                        PaymentMethod.utang => 'Utang',
                                      },
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: sale.method == m
                                            ? context.colors.onPrimary
                                            : context.colors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
            final c = context.colors;
            final utangControls = (
              summary: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.warningSoft,
                  borderRadius: corners,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${t.total} · Utang',
                      style: TextStyle(
                        color: c.warning,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    MoneyText(pesos(sale.total)),
                    Text(
                      t(
                        'Full credit · ₱0.00 received now',
                        'Buong utang · ₱0.00 natanggap ngayon',
                      ),
                      style: TextStyle(fontSize: 13, color: c.textPrimary),
                    ),
                  ],
                ),
              ),
              fields: <Widget>[
                gap,
                OutlinedButton.icon(
                  key: const ValueKey('select-utang-customer'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: checkout.store is StoreWorkspace
                      ? _selectCustomer
                      : null,
                  icon: const Icon(Icons.person_outline),
                  label: Text(
                    sale.customerNickname ??
                        t('Select customer (required)', 'Pumili ng suki'),
                  ),
                ),
                ?credit,
                gap,
              ],
              confirmation: FilledButton(
                onPressed: sale.canConfirm
                    ? () => _submit(context, checkout)
                    : null,
                child: Text(t('Confirm Utang', 'Kumpirmahin ang Utang')),
              ),
            );
            final verification = CheckboxListTile(
              key: const ValueKey('wallet-verified'),
              contentPadding: EdgeInsets.zero,
              value: sale.walletVerified,
              onChanged: (v) => checkout.setWalletVerified(v ?? false),
              title: Text(
                t(
                  'I checked and confirmed the $methodLabel receipt',
                  'Nasuri at nakumpirma ko ang bayad sa $methodLabel',
                ),
              ),
            );
            final walletControls = (
              summary: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.infoSoft,
                  borderRadius: corners,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${t.total} · $methodLabel',
                      style: TextStyle(
                        color: c.info,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    MoneyText(pesos(sale.total)),
                    Text(
                      sale.isPartialUtang
                          ? t(
                              'Paid via $methodLabel: ${pesos(sale.paidNow)} · Utang: ${pesos(sale.utangAmount)}',
                              'Bayad sa $methodLabel: ${pesos(sale.paidNow)} · Utang: ${pesos(sale.utangAmount)}',
                            )
                          : t(
                              'No cash drawer change. Verify transfer outside this app.',
                              'Walang galaw sa cash drawer. Suriin ang transfer bago kumpirmahin.',
                            ),
                      style: TextStyle(fontSize: 13, color: c.textPrimary),
                    ),
                  ],
                ),
              ),
              fields: <Widget>[
                if (checkout.store is StoreWorkspace)
                  CheckboxListTile(
                    key: const ValueKey('wallet-split-utang'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: sale.splitToUtang,
                    onChanged: (v) => checkout.setSplitToUtang(v ?? false),
                    title: Text(
                      t(
                        'Put remaining balance on Utang',
                        'Idagdag ang kulang sa Utang',
                      ),
                    ),
                  ),
                if (sale.isPartialUtang) ...[
                  TextFormField(
                    key: const ValueKey('wallet-partial-amount'),
                    initialValue: sale.cash,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: checkout.setPartialAmount,
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: t(
                        'Amount paid via $methodLabel (₱)',
                        'Halagang bayad sa $methodLabel (₱)',
                      ),
                    ),
                  ),
                  gap,
                  OutlinedButton.icon(
                    key: const ValueKey('select-partial-customer'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 44),
                    ),
                    onPressed: checkout.store is StoreWorkspace
                        ? _selectCustomer
                        : null,
                    icon: const Icon(Icons.person_outline),
                    label: Text(
                      sale.customerNickname ??
                          t('Select customer (required)', 'Pumili ng suki'),
                    ),
                  ),
                ],
                ?credit,
                gap,
                TextFormField(
                  key: const ValueKey('wallet-reference'),
                  initialValue: sale.reference,
                  onChanged: checkout.setReference,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: t(
                      'Reference number (optional)',
                      'Reference number (opsyonal)',
                    ),
                  ),
                ),
                gap,
              ],
              confirmation: FilledButton(
                onPressed: sale.canConfirm
                    ? () => _submit(context, checkout)
                    : null,
                child: Text(
                  sale.isPartialUtang
                      ? t(
                          'Confirm $methodLabel + Utang',
                          'Kumpirmahin ($methodLabel + Utang)',
                        )
                      : t(
                          'Confirm $methodLabel',
                          'Kumpirmahin ang $methodLabel',
                        ),
                ),
              ),
            );

            return LayoutBuilder(
              builder: (context, box) {
                final compact = box.maxHeight < 600;
                final keyHeight = compact ? 48.0 : 52.0;
                final partialCash =
                    (sale.received ?? 0) > 0 &&
                    (sale.received ?? 0) < sale.total;
                final cashControls = (
                  summary: _Summary(sale, compact: compact),
                  fields: <Widget>[
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 10 : 12,
                        vertical: compact ? 3 : 6,
                      ),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: controlCorners,
                        border: Border.all(color: c.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.cash,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.captionStyle,
                                ),
                                MoneyText(
                                  sale.cash.isEmpty ? '—' : '₱${sale.cash}',
                                  style: context.strongStyle.copyWith(
                                    fontSize: compact ? 16 : 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FilledButton.tonal(
                              style: FilledButton.styleFrom(
                                backgroundColor: c.primarySoft,
                                foregroundColor: c.primaryStrong,
                                minimumSize: Size(48, compact ? 34 : 40),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: EdgeInsets.symmetric(
                                  horizontal: compact ? 10 : 12,
                                  vertical: compact ? 4 : 8,
                                ),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: controlCorners,
                                ),
                                textStyle: const TextStyle(
                                  fontFamily: kFontHeading,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                checkout.exact();
                              },
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  t('Exact Amount', 'Eksaktong halaga'),
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: compact ? 1 : 4),
                    if (invalid)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          sale.cash.length > 17 || !sale.cash.contains('.')
                              ? t(
                                  'Amount too large. Delete digits.',
                                  'Sobrang laki. Bawasan ang halaga.',
                                )
                              : t(
                                  'Use up to 2 decimals.',
                                  'Hanggang 2 desimal lang.',
                                ),
                          style: TextStyle(color: context.colors.danger),
                        ),
                      ),
                    for (final row in ['123', '456', '789', '.0<'])
                      Row(
                        children: [
                          for (final key in row.split(''))
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.all(compact ? 1 : 3),
                                child: Material(
                                  color: c.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: corners,
                                    side: BorderSide(color: c.border),
                                  ),
                                  child: InkWell(
                                    key: ValueKey('cash-$key'),
                                    borderRadius: corners,
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      if (key == '<') {
                                        checkout.delete();
                                      } else {
                                        checkout.key(key);
                                      }
                                    },
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minHeight: keyHeight,
                                      ),
                                      child: Center(
                                        child: key == '<'
                                            ? Icon(
                                                Icons.backspace_outlined,
                                                semanticLabel: t(
                                                  'Delete',
                                                  'Burahin',
                                                ),
                                                color: c.textPrimary,
                                              )
                                            : Text(
                                                key,
                                                style: context.amountStyle,
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    SizedBox(height: compact ? 4 : 8),
                    if (checkout.store is StoreWorkspace &&
                        (partialCash || sale.splitToUtang)) ...[
                      CheckboxListTile(
                        key: const ValueKey('cash-split-utang'),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        value: sale.splitToUtang,
                        onChanged: (v) => checkout.setSplitToUtang(v ?? false),
                        title: Text(
                          partialCash
                              ? t(
                                  'Put remaining ${pesos(sale.total - sale.received!)} on Utang',
                                  'Idagdag ang kulang (${pesos(sale.total - sale.received!)}) sa Utang',
                                )
                              : t(
                                  'Enter less than the total or turn off Utang.',
                                  'Maglagay ng mas mababa sa kabuuan o patayin ang Utang.',
                                ),
                        ),
                      ),
                      if (sale.isPartialUtang && partialCash)
                        OutlinedButton.icon(
                          key: const ValueKey('select-cash-partial-customer'),
                          onPressed: _selectCustomer,
                          icon: const Icon(Icons.person_outline),
                          label: Text(
                            sale.customerNickname ??
                                t('Select customer', 'Pumili ng suki'),
                          ),
                        ),
                    ],
                    ?credit,
                  ],
                  confirmation: FilledButton(
                    onPressed: sale.canConfirm
                        ? () => _submit(context, checkout)
                        : null,
                    child: Text(
                      sale.isPartialUtang
                          ? t(
                              'Confirm cash + Utang',
                              'Kumpirmahin (Cash + Utang)',
                            )
                          : t('Confirm cash', 'Kumpirmahin'),
                    ),
                  ),
                );

                final controls = sale.isUtang
                    ? utangControls
                    : sale.isWallet
                    ? walletControls
                    : cashControls;
                final large = MediaQuery.textScalerOf(context).scale(16) > 19;
                final pinSummary =
                    box.maxHeight >= 450 && !large && sale.cash.length <= 8;
                final basket = Material(
                  color: c.surface,
                  borderRadius: controlCorners,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      if (MediaQuery.sizeOf(context).height >= 660)
                        InkWell(
                          key: const ValueKey('toggle-basket'),
                          onTap: () =>
                              setState(() => _showBasket = !_showBasket),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 48),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.shopping_basket_outlined,
                                    size: 19,
                                    color: c.primaryStrong,
                                  ),
                                  gap,
                                  Expanded(
                                    child: Text(
                                      t(
                                        '${sale.count} ${sale.count == 1 ? 'item' : 'items'}',
                                        '${sale.count} piraso',
                                      ),
                                      style: strong,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      _showBasket
                                          ? t('Hide basket', 'Itago')
                                          : t('View basket', 'Tingnan'),
                                      style: TextStyle(
                                        color: c.primaryStrong,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    _showBasket
                                        ? Icons.expand_less
                                        : Icons.expand_more,
                                    color: c.primaryStrong,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (_showBasket)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: large
                                ? 238
                                : compact
                                ? 56
                                : box.maxHeight < 700
                                ? 100
                                : 148,
                          ),
                          child: lines,
                        ),
                    ],
                  ),
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (pinSummary) ...[
                      controls.summary,
                      SizedBox(height: compact ? 4 : 8),
                      methodSelector,
                    ],
                    Expanded(
                      child: SingleChildScrollView(
                        key: ValueKey(sale.method),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!pinSummary) ...[
                              controls.summary,
                              gap,
                              methodSelector,
                            ],
                            SizedBox(height: compact ? 4 : 8),
                            basket,
                            ...controls.fields,
                            if (sale.isWallet && !pinSummary) verification,
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: compact ? 4 : 8),
                    if (sale.isWallet && pinSummary) verification,
                    controls.confirmation,
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary(this.sale, {this.compact = false});
  final Sale sale;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final balance = sale.balance;
    final short = balance != null && balance < 0;
    final color = short ? c.danger : c.onHero;
    final stacked =
        MediaQuery.textScalerOf(context).scale(16) > 22 || sale.cash.length > 8;
    final fields = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.total, style: TextStyle(color: color, fontSize: 13)),
          MoneyText(
            pesos(sale.total),
            style: context.amountStyle.copyWith(color: color),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: stacked
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        children: [
          Text(
            sale.isPartialUtang
                ? 'Utang'
                : short
                ? t('Short', 'Kulang')
                : t.change,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          MoneyText(
            sale.isPartialUtang
                ? (sale.utangAmount > 0 ? pesos(sale.utangAmount) : '—')
                : balance == null
                ? '—'
                : pesos(balance.abs()),
            style: context.amountStyle.copyWith(color: color),
          ),
        ],
      ),
    ];
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: compact ? 4 : 8,
        ),
        decoration: BoxDecoration(
          color: short ? c.dangerSoft : c.heroBg,
          borderRadius: corners,
        ),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: fields,
              )
            : Row(
                children: [for (final field in fields) Expanded(child: field)],
              ),
      ),
    );
  }
}

class _CreditPreview extends StatelessWidget {
  const _CreditPreview({required this.customer, required this.added});
  final CustomerAccount customer;
  final int added;
  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final check = evaluateCreditLimit(
      currentBalance: customer.balance,
      addedDebt: added,
      creditLimit: customer.creditLimit,
    );
    return Container(
      key: const ValueKey('credit-preview'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: check.exceededBy > 0 ? c.warningSoft : c.surface,
        borderRadius: controlCorners,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t(
              'Current utang · ${pesos(customer.balance)}',
              'Kasalukuyang utang · ${pesos(customer.balance)}',
            ),
          ),
          Text(
            t('This sale · +${pesos(added)}', 'Bentang ito · +${pesos(added)}'),
          ),
          Text(
            t(
              'New balance · ${pesos(check.proposedBalance)}',
              'Bagong balanse · ${pesos(check.proposedBalance)}',
            ),
            style: strong,
          ),
          if (customer.creditLimit case final limit?)
            Text(
              check.exceededBy > 0
                  ? t(
                      'Over limit by ${pesos(check.exceededBy)}',
                      'Lampas ng ${pesos(check.exceededBy)} sa limitasyon',
                    )
                  : t(
                      'Limit · ${pesos(limit)}',
                      'Limitasyon · ${pesos(limit)}',
                    ),
            ),
        ],
      ),
    );
  }
}
