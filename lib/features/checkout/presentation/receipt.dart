import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../application/checkout.dart';
import '../domain/sale.dart';

class Receipt extends StatelessWidget {
  const Receipt(this.sale, this.checkout, {super.key, required this.onNewSale});
  final Sale sale;
  final Checkout checkout;
  final VoidCallback onNewSale;

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final saved = checkout.lastReceipt;
    final total = saved?.total ?? sale.total;
    final received = saved?.received ?? sale.received!;
    final change = saved?.change ?? sale.balance!;
    return PopScope<void>(
      canPop: false,
      child: DemoPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                children: [
                  const SizedBox(height: 24),
                  if (saved != null)
                    Text(
                      '${t("Saved on device", "Naka-save sa device")} #${saved.sequence}',
                      textAlign: TextAlign.center,
                    ),
                  const Icon(Icons.check_circle, size: 56, color: teal),
                  gap,
                  Text(
                    t('Demo sale complete', 'Tapos na ang demo'),
                    style: strong,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: mint,
                      borderRadius: corners,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (sale.isPartialUtang) ...[
                          Text(
                            '${sale.method == PaymentMethod.cash
                                ? 'Cash'
                                : sale.method == PaymentMethod.gcash
                                ? 'GCash'
                                : 'Maya'} + Utang · ${sale.customerNickname ?? ''}',
                            style: strong,
                          ),
                          MoneyText(
                            pesos(total),
                            style: amount.copyWith(fontSize: 36, color: teal),
                          ),
                          Text(
                            '${t("Paid now", "Bayad ngayon")}: ${pesos(sale.paidNow)} · ${t("Added to Utang", "Nadagdag sa Utang")}: ${pesos(sale.utangAmount)}',
                            style: strong,
                          ),
                        ] else if (sale.isUtang) ...[
                          Text(
                            '${t("Utang", "Utang")} · ${sale.customerNickname ?? ''}',
                            style: strong,
                          ),
                          MoneyText(
                            pesos(total),
                            style: amount.copyWith(fontSize: 42, color: teal),
                          ),
                          Text(
                            t(
                              'Added to customer utang · ₱0.00 cash received',
                              'Nadagdag sa utang · ₱0.00 natanggap na cash',
                            ),
                            style: const TextStyle(fontSize: 14, color: ink),
                          ),
                        ] else if (sale.isWallet) ...[
                          Text(
                            sale.method == PaymentMethod.gcash
                                ? 'GCash'
                                : 'Maya',
                            style: strong,
                          ),
                          MoneyText(
                            pesos(total),
                            style: amount.copyWith(fontSize: 42, color: teal),
                          ),
                          Text(
                            t(
                              'Verified by owner · no cash drawer change',
                              'Nakumpirma · walang galaw sa cash drawer',
                            ),
                            style: const TextStyle(fontSize: 14, color: ink),
                          ),
                          if (sale.reference.trim().isNotEmpty)
                            Text(
                              '${t("Reference", "Reference")}: ${sale.reference.trim()}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: ink,
                              ),
                            ),
                        ] else ...[
                          Text(t.change, style: strong),
                          MoneyText(
                            pesos(change),
                            style: amount.copyWith(fontSize: 42, color: teal),
                          ),
                          const Divider(),
                          for (final entry in [
                            (t.total, total),
                            (t.cash, received),
                          ])
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.$1,
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),
                                Flexible(
                                  child: MoneyText(
                                    pesos(entry.$2),
                                    style: strong,
                                  ),
                                ),
                              ],
                            ),
                        ],
                        if (!sale.isEmpty) ...[
                          const Divider(),
                          for (final line in sale.items.entries)
                            Text(
                              '${line.value} × ${line.key.name} · ${pesos(line.key.price * line.value)}',
                              style: const TextStyle(fontSize: 14, color: ink),
                            ),
                          for (final line in sale.unitItems.entries)
                            Text(
                              '${line.value} × ${line.key.displayName} · ${pesos(line.key.price * line.value)}',
                              style: const TextStyle(fontSize: 14, color: ink),
                            ),
                          for (final line in sale.quickItems.entries)
                            Text(
                              '${line.value} × ${line.key.name ?? t("Quick Sale", "Mabilisang benta")} · ${pesos(line.key.price * line.value)}',
                              style: const TextStyle(fontSize: 14, color: ink),
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            FilledButton(onPressed: onNewSale, child: Text(t.newSale)),
            gap,
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () {
                checkout.reset();
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: Text(t('Back to Dashboard', 'Bumalik sa Simula')),
            ),
          ],
        ),
      ),
    );
  }
}
