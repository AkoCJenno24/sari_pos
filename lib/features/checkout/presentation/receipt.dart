import 'package:flutter/material.dart';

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
    final c = context.colors;
    final saved = checkout.lastReceipt;
    final total = saved?.total ?? sale.total;
    final received = saved?.received ?? sale.received!;
    final change = saved?.change ?? sale.balance!;
    final cardBg = sale.isUtang && !sale.isPartialUtang
        ? c.warningSoft
        : sale.isWallet
        ? c.infoSoft
        : c.primarySoft;
    final highlightColor = sale.isUtang && !sale.isPartialUtang
        ? c.warning
        : sale.isWallet
        ? c.info
        : c.primaryStrong;
    return PopScope<void>(
      canPop: false,
      child: DemoPage(
        showBottomNav: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                children: [
                  const SizedBox(height: 20),
                  Center(
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: cardBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 52,
                        color: highlightColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t('Sale complete', 'Tapos na ang benta'),
                    style: context.titleStyle,
                    textAlign: TextAlign.center,
                  ),
                  if (saved != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${t("Saved on device", "Naka-save sa device")} #${saved.sequence}',
                      textAlign: TextAlign.center,
                      style: context.captionStyle,
                    ),
                  ],
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: corners,
                      border: Border.all(
                        color: highlightColor.withValues(alpha: 0.22),
                      ),
                      boxShadow: context.cardShadow,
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
                            style: context.strongStyle,
                          ),
                          MoneyText(
                            pesos(total),
                            style: context.amountStyle.copyWith(
                              fontSize: 36,
                              color: highlightColor,
                            ),
                          ),
                          Text(
                            '${t("Paid now", "Bayad ngayon")}: ${pesos(sale.paidNow)} · ${t("Added to Utang", "Nadagdag sa Utang")}: ${pesos(sale.utangAmount)}',
                            style: context.strongStyle,
                          ),
                        ] else if (sale.isUtang) ...[
                          Text(
                            '${t("Utang", "Utang")} · ${sale.customerNickname ?? ''}',
                            style: context.strongStyle,
                          ),
                          MoneyText(
                            pesos(total),
                            style: context.amountStyle.copyWith(
                              fontSize: 42,
                              color: highlightColor,
                            ),
                          ),
                          Text(
                            t(
                              'Added to customer utang · ₱0.00 cash received',
                              'Nadagdag sa utang · ₱0.00 natanggap na cash',
                            ),
                            style: TextStyle(
                              fontSize: 14,
                              color: c.textPrimary,
                            ),
                          ),
                        ] else if (sale.isWallet) ...[
                          Text(
                            sale.method == PaymentMethod.gcash
                                ? 'GCash'
                                : 'Maya',
                            style: context.strongStyle,
                          ),
                          MoneyText(
                            pesos(total),
                            style: context.amountStyle.copyWith(
                              fontSize: 42,
                              color: highlightColor,
                            ),
                          ),
                          Text(
                            t(
                              'Verified by owner · no cash drawer change',
                              'Nakumpirma · walang galaw sa cash drawer',
                            ),
                            style: TextStyle(
                              fontSize: 14,
                              color: c.textPrimary,
                            ),
                          ),
                          if (sale.reference.trim().isNotEmpty)
                            Text(
                              '${t("Reference", "Reference")}: ${sale.reference.trim()}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: c.textPrimary,
                              ),
                            ),
                        ] else ...[
                          Text(t.change, style: context.strongStyle),
                          MoneyText(
                            pesos(change),
                            style: context.amountStyle.copyWith(
                              fontSize: 42,
                              color: highlightColor,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: _DashedDivider(
                              color: highlightColor.withValues(alpha: 0.3),
                            ),
                          ),
                          for (final entry in [
                            (t.total, total),
                            (t.cash, received),
                          ])
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      entry.$1,
                                      style: const TextStyle(fontSize: 15),
                                    ),
                                  ),
                                  Flexible(
                                    child: MoneyText(
                                      pesos(entry.$2),
                                      style: context.strongStyle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                        if (!sale.isEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: _DashedDivider(
                              color: highlightColor.withValues(alpha: 0.3),
                            ),
                          ),
                          for (final line in sale.items.entries)
                            Text(
                              '${line.value} × ${line.key.name} · ${pesos(line.key.price * line.value)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: c.textPrimary,
                              ),
                            ),
                          for (final line in sale.unitItems.entries)
                            Text(
                              '${line.value} × ${line.key.displayName} · ${pesos(line.key.price * line.value)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: c.textPrimary,
                              ),
                            ),
                          for (final line in sale.quickItems.entries)
                            Text(
                              '${line.value} × ${line.key.name ?? t("Quick Sale", "Mabilisang benta")} · ${pesos(line.key.price * line.value)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: c.textPrimary,
                              ),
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

class _DashedDivider extends StatelessWidget {
  const _DashedDivider({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const dashWidth = 6.0;
      const dashSpace = 4.0;
      final count = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(
          count > 0 ? count : 1,
          (_) => Container(width: dashWidth, height: 1, color: color),
        ),
      );
    },
  );
}
