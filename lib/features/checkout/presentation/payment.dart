import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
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

Future<void> _submit(BuildContext context, Checkout checkout) async {
  // The form is replaced by progress while the store is writing.
  final messenger = ScaffoldMessenger.of(context);
  final t = Language.of(context);
  try {
    await checkout.confirm();
  } on SaleConflict catch (conflict) {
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

class Payment extends StatelessWidget {
  const Payment(this.checkout, {super.key});
  final Checkout checkout;

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final sale = checkout.value;
    return PopScope<void>(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) checkout.clearCash();
      },
      child: DemoPage(
        back: () => Navigator.maybePop(context),
        child: Builder(
          builder: (context) {
            final pendingDecimal =
                sale.cash.endsWith('.') && parseCash('${sale.cash}0') != null;
            final invalid =
                sale.cash.isNotEmpty &&
                sale.received == null &&
                !pendingDecimal;
            final lines = ListView(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.review,
                        style: strong,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      t(
                        '${sale.count} ${sale.count == 1 ? 'item' : 'items'}',
                        '${sale.count} piraso',
                      ),
                      style: const TextStyle(
                        color: teal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                for (final line in sale.items.entries)
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              line.key.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${pesos(line.key.price)} · ${pesos(line.key.price * line.value)}',
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: t(
                          'Remove one ${line.key.name}',
                          'Bawasan ang ${line.key.name}',
                        ),
                        onPressed: () {
                          checkout.remove(line.key);
                          if (checkout.value.isEmpty) {
                            Navigator.pop(context);
                          }
                        },
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Flexible(child: Text('${line.value}', style: strong)),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: t(
                          'Add one ${line.key.name}',
                          'Dagdagan ang ${line.key.name}',
                        ),
                        onPressed: () => checkout.add(line.key),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                for (final line in sale.quickItems.entries)
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              line.key.name ??
                                  t('Quick Sale', 'Mabilisang benta'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${pesos(line.key.price)} · ${pesos(line.key.price * line.value)}',
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: t(
                          'Remove one ${line.key.name ?? 'Quick Sale'}',
                          'Bawasan ang ${line.key.name ?? 'Mabilisang benta'}',
                        ),
                        onPressed: () {
                          checkout.removeQuick(line.key);
                          if (checkout.value.isEmpty) {
                            Navigator.pop(context);
                          }
                        },
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Flexible(child: Text('${line.value}', style: strong)),
                      IconButton(
                        tooltip: t(
                          'Add one ${line.key.name ?? 'Quick Sale'}',
                          'Dagdagan ang ${line.key.name ?? 'Mabilisang benta'}',
                        ),
                        onPressed: () => checkout.addQuick(line.key),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
              ],
            );
            final methodLabel = switch (sale.method) {
              PaymentMethod.cash => t('Cash', 'Cash'),
              PaymentMethod.gcash => 'GCash',
              PaymentMethod.maya => 'Maya',
            };
            final methodSelector = <Widget>[
              Wrap(
                spacing: 6,
                children: [
                  for (final m in PaymentMethod.values)
                    ChoiceChip(
                      key: ValueKey('method-${m.name}'),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      label: Text(switch (m) {
                        PaymentMethod.cash => 'Cash',
                        PaymentMethod.gcash => 'GCash',
                        PaymentMethod.maya => 'Maya',
                      }),
                      selected: sale.method == m,
                      onSelected: (_) => checkout.selectMethod(m),
                    ),
                ],
              ),
              const SizedBox(height: 4),
            ];
            final walletControls = <Widget>[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: mint,
                  borderRadius: corners,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${t.total} · $methodLabel',
                      style: const TextStyle(
                        color: teal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    MoneyText(pesos(sale.total)),
                    Text(
                      t(
                        'No cash drawer change. Verify transfer outside this app.',
                        'Walang galaw sa cash drawer. Suriin ang transfer bago kumpirmahin.',
                      ),
                      style: const TextStyle(fontSize: 13, color: ink),
                    ),
                  ],
                ),
              ),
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
                  border: const OutlineInputBorder(),
                ),
              ),
              CheckboxListTile(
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
              ),
              gap,
              FilledButton(
                onPressed: sale.canConfirm
                    ? () => _submit(context, checkout)
                    : null,
                child: Text(
                  t('Confirm $methodLabel', 'Kumpirmahin ang $methodLabel'),
                ),
              ),
            ];

            return LayoutBuilder(
              builder: (context, box) {
                final compact = box.maxHeight < 540;
                final keyHeight = compact ? 40.0 : 48.0;
                final cashControls = <Widget>[
                  _Summary(sale, compact: compact),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.cash),
                            MoneyText(
                              sale.cash.isEmpty ? '—' : '₱${sale.cash}',
                              style: strong,
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: TextButton(
                          onPressed: checkout.exact,
                          child: Text(
                            t('Exact Amount', 'Eksaktong halaga'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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
                        style: const TextStyle(color: error),
                      ),
                    ),
                  for (final row in ['123', '456', '789', '.0<'])
                    Row(
                      children: [
                        for (final key in row.split(''))
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(1),
                              child: Material(
                                color: Colors.white,
                                borderRadius: corners,
                                child: InkWell(
                                  key: ValueKey('cash-$key'),
                                  borderRadius: corners,
                                  onTap: key == '<'
                                      ? checkout.delete
                                      : () => checkout.key(key),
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
                                              color: ink,
                                            )
                                          : Text(key, style: amount),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  SizedBox(height: compact ? 4 : 8),
                  FilledButton(
                    onPressed: sale.canConfirm
                        ? () => _submit(context, checkout)
                        : null,
                    child: Text(t('Confirm cash', 'Kumpirmahin')),
                  ),
                ];
                final activeControls = <Widget>[
                  ...methodSelector,
                  ...(sale.isWallet ? walletControls : cashControls),
                ];
                final large = MediaQuery.textScalerOf(context).scale(16) > 19;
                if (large ||
                    box.maxHeight <
                        (sale.cash.length > 8
                            ? 560
                            : invalid
                            ? 476
                            : 460)) {
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: large ? 220 : 128, child: lines),
                        ...activeControls,
                      ],
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: lines),
                    ...activeControls,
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
    final balance = sale.balance;
    final short = balance != null && balance < 0;
    final color = short ? error : teal;
    final stacked =
        MediaQuery.textScalerOf(context).scale(16) > 19 || sale.cash.length > 8;
    final fields = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(t.total), MoneyText(pesos(sale.total))],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            short ? t('Short', 'Kulang') : t.change,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
          MoneyText(
            balance == null ? '—' : pesos(balance.abs()),
            style: amount.copyWith(color: color),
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
          color: short ? const Color(0xffffede7) : mint,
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
