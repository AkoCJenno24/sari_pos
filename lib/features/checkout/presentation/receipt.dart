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
    final compact = MediaQuery.sizeOf(context).height < 650;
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
                  SizedBox(height: compact ? 8 : 20),
                  Center(
                    child: Container(
                      width: compact ? 48 : 64,
                      height: compact ? 48 : 64,
                      decoration: BoxDecoration(
                        color: cardBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: compact ? 36 : 46,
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
                  SizedBox(height: compact ? 10 : 18),
                  Container(
                    padding: EdgeInsets.all(compact ? 12 : 18),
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

                        if (sale.isPartialUtang &&
                            sale.isWallet &&
                            sale.reference.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${t("Reference", "Reference")}: ${sale.reference.trim()}',
                              style: context.captionStyle,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!sale.isEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      t('Items sold', 'Mga binenta'),
                      style: context.strongStyle,
                    ),
                    gap,
                    Container(
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: corners,
                        border: Border.all(color: c.border),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final line in [
                            for (final e in sale.items.entries)
                              (e.value, e.key.name, e.key.price),
                            for (final e in sale.unitItems.entries)
                              (e.value, e.key.displayName, e.key.price),
                            for (final e in sale.quickItems.entries)
                              (
                                e.value,
                                e.key.name ??
                                    t('Quick Sale', 'Mabilisang benta'),
                                e.key.price,
                              ),
                          ])
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${line.$1} × ${line.$2}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  MoneyText(
                                    pesos(line.$3 * line.$1),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: c.textPrimary,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    gap,
                  ],
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: onNewSale,
              icon: const Icon(Icons.add),
              label: Text(t.newSale),
            ),
            gap,
            OutlinedButton.icon(
              icon: const Icon(Icons.home_outlined),
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () {
                checkout.reset();
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              label: Text(t('Back to Dashboard', 'Bumalik sa Simula')),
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
