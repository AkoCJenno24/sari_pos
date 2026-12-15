import 'package:material_ui/material_ui.dart';

import '../../app/design.dart';
import '../../core/money.dart';
import '../../l10n/language.dart';
import '../catalog/application/barcode_scanner.dart';
import '../catalog/application/store_workspace.dart';
import '../catalog/presentation/products_page.dart';
import '../checkout/application/checkout.dart';
import '../checkout/presentation/selection.dart';
import 'domain/daily_summary.dart';

class Dashboard extends StatefulWidget {
  const Dashboard(
    this.checkout, {
    super.key,
    this.scanner = const OfflineBarcodeScanner(),
  });
  final Checkout checkout;
  final BarcodeScanner scanner;
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  Checkout get checkout => widget.checkout;
  StoreWorkspace? get _workspace => checkout.store is StoreWorkspace
      ? checkout.store as StoreWorkspace
      : null;

  late Future<DailySummary>? _summaryFuture = _loadSummary();

  Future<DailySummary>? _loadSummary() {
    final workspace = _workspace;
    if (workspace != null) return workspace.dailySummary();
    final store = checkout.store;
    if (store == null) return null;
    return store.latest().then(
      (receipt) => DailySummary(businessDate: '', lastReceipt: receipt),
    );
  }

  void _refresh() {
    if (checkout.store == null) return;
    setState(() {
      _summaryFuture = _loadSummary();
    });
  }

  void _showComingSoon(BuildContext context, String english, String filipino) {
    final t = Language.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t(english, filipino))));
  }

  @override
  Widget build(BuildContext context) {
    if (_summaryFuture == null) {
      return ValueListenableBuilder(
        valueListenable: checkout,
        builder: (context, _, _) => home(
          context,
          DailySummary(businessDate: '', lastReceipt: checkout.lastReceipt),
        ),
      );
    }
    return FutureBuilder<DailySummary>(
      future: _summaryFuture,
      builder: (context, snapshot) {
        final t = Language.of(context);
        if (snapshot.hasError) {
          return DemoPage(
            child: Center(
              child: ListView(
                shrinkWrap: true,
                children: [
                  Text(
                    t(
                      'Cannot open local sales. Check device storage and retry.',
                      'Hindi mabuksan ang mga benta. Tingnan ang espasyo at subukang muli.',
                    ),
                  ),
                  gap,
                  FilledButton(
                    onPressed: _refresh,
                    child: Text(t('Retry', 'Subukang muli')),
                  ),
                ],
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const DemoPage(
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final data = snapshot.data ?? const DailySummary(businessDate: '');
        return ValueListenableBuilder(
          valueListenable: checkout,
          builder: (context, _, _) => home(
            context,
            DailySummary(
              businessDate: data.businessDate,
              saleCount: data.saleCount,
              salesTotal: data.salesTotal,
              knownProfit: data.knownProfit,
              unknownCostSales: data.unknownCostSales,
              expensesTotal: data.expensesTotal,
              cashMovement: data.cashMovement,
              gcashTotal: data.gcashTotal,
              mayaTotal: data.mayaTotal,
              hasOpeningCash: data.hasOpeningCash,
              outstandingUtang: data.outstandingUtang,
              lowStockCount: data.lowStockCount,
              lastReceipt: checkout.lastReceipt ?? data.lastReceipt,
            ),
          ),
        );
      },
    );
  }

  Widget home(BuildContext context, DailySummary summary) {
    final t = Language.of(context);
    final receipt = summary.lastReceipt;
    final workspace = _workspace;
    final largeText = MediaQuery.textScalerOf(context).scale(16) > 19;

    return DemoPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 12, bottom: 12),
              children: [
                Text(t('Home', 'Simula'), style: strong),
                if (receipt != null) ...[
                  gap,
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
                          '${t("Last saved sale", "Huling benta")} #${receipt.sequence}',
                          style: strong,
                        ),
                        Text(
                          '${t.total} ${pesos(receipt.total)} · ${t.cash} ${pesos(receipt.received)}',
                        ),
                        Text(
                          '${t.change} ${pesos(receipt.change)}',
                          style: strong,
                        ),
                      ],
                    ),
                  ),
                ],
                gap,
                Container(
                  decoration: const BoxDecoration(
                    color: teal,
                    borderRadius: corners,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      Text(
                        t("Today's sales", 'Benta ngayong araw'),
                        style: const TextStyle(color: mint, fontSize: 16),
                      ),
                      MoneyText(
                        pesos(summary.salesTotal),
                        style: amount.copyWith(
                          color: Colors.white,
                          fontSize: 34,
                        ),
                      ),
                      Text(
                        t(
                          '${summary.saleCount} ${summary.saleCount == 1 ? 'sale' : 'sales'}',
                          '${summary.saleCount} benta',
                        ),
                        style: const TextStyle(
                          color: gold,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const AspectRatio(
                        aspectRatio: 2.6,
                        child: CustomPaint(painter: _Shop()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, box) {
                    final cardWidth = largeText
                        ? box.maxWidth
                        : (box.maxWidth - 8) / 2;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          child: _MetricCard(
                            label: t('Known profit', 'Tubo'),
                            value: pesos(summary.knownProfit),
                            subtitle: summary.hasMissingCosts
                                ? t(
                                    '${pesos(summary.unknownCostSales)} missing cost',
                                    '${pesos(summary.unknownCostSales)} walang puhunan',
                                  )
                                : null,
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _MetricCard(
                            label: t('Expenses', 'Gastos'),
                            value: pesos(summary.expensesTotal),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _MetricCard(
                            label: summary.hasOpeningCash
                                ? t('Expected cash', 'Inaasahang cash')
                                : t('Cash movement', 'Galaw ng cash'),
                            value: summary.hasOpeningCash
                                ? pesos(summary.cashMovement)
                                : signedPesos(summary.cashMovement),
                            subtitle: summary.hasOpeningCash
                                ? null
                                : t('No opening cash', 'Walang panukli'),
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _MetricCard(
                            label: t('Utang', 'Utang'),
                            value: pesos(summary.outstandingUtang),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (summary.hasDigitalReceipts) ...[
                  const SizedBox(height: 12),
                  Container(
                    key: const ValueKey('digital-receipts-card'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: corners,
                      border: Border.all(color: const Color(0xffc6ddd5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t('Digital receipts', 'Bayad sa e-wallet'),
                          style: strong,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'GCash ${pesos(summary.gcashTotal)}',
                                style: const TextStyle(
                                  color: teal,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'Maya ${pesos(summary.mayaTotal)}',
                                style: const TextStyle(
                                  color: teal,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          t(
                            'Totals only · no wallet balance',
                            'Kabuuan lang · walang wallet balance',
                          ),
                          style: const TextStyle(
                            color: Color(0xff526b65),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (summary.lowStockCount > 0 && workspace != null) ...[
                  const SizedBox(height: 12),
                  Material(
                    color: const Color(0xffffede7),
                    borderRadius: corners,
                    child: InkWell(
                      key: const ValueKey('low-stock-alert'),
                      borderRadius: corners,
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => ProductsPage(
                              workspace,
                              initialLowStockOnly: true,
                            ),
                          ),
                        );
                        if (mounted) _refresh();
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                t(
                                  '${summary.lowStockCount} low-stock ${summary.lowStockCount == 1 ? 'item' : 'items'}',
                                  '${summary.lowStockCount} panindang mababa ang stock',
                                ),
                                style: const TextStyle(
                                  color: error,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: error),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (workspace != null)
                      OutlinedButton.icon(
                        key: const ValueKey('shortcut-products'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => ProductsPage(workspace),
                            ),
                          );
                          if (mounted) _refresh();
                        },
                        icon: const Icon(Icons.inventory_2_outlined),
                        label: Text(t('Products', 'Paninda')),
                      ),
                    OutlinedButton.icon(
                      key: const ValueKey('shortcut-utang'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () => _showComingSoon(
                        context,
                        'Utang tracking is coming in the next milestone.',
                        'Susunod na idadagdag ang Utang.',
                      ),
                      icon: const Icon(Icons.people_outline),
                      label: Text(t('Utang', 'Utang')),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('shortcut-expenses'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () => _showComingSoon(
                        context,
                        'Expense recording is coming in the next milestone.',
                        'Susunod na idadagdag ang Gastos.',
                      ),
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: Text(t('Expenses', 'Gastos')),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const Icon(
                    Icons.offline_bolt_outlined,
                    color: teal,
                    size: 28,
                  ),
                  title: Text(
                    t('Works offline', 'Gumagana kahit offline'),
                    style: strong,
                  ),
                  subtitle: Text(
                    checkout.store != null
                        ? t(
                            'Practice only. Demo sales are saved on this device.',
                            'Pagsasanay lang. Dito sa device naka-save ang mga benta.',
                          )
                        : t(
                            'Use sample items and pretend cash. Sales disappear when you close the demo.',
                            'Mga halimbawa lang ang paninda at pera. Mawawala ang benta kapag isinara ang demo.',
                          ),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          gap,
          FilledButton.icon(
            onPressed: () async {
              checkout.reset();
              await Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => Selection(checkout, scanner: widget.scanner),
                ),
              );
              if (mounted) _refresh();
            },
            icon: const Icon(Icons.add),
            label: Text(t.newSale),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value, this.subtitle});

  final String label;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: corners,
      border: Border.all(color: const Color(0xffc6ddd5)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: ink, fontSize: 14)),
        const SizedBox(height: 4),
        MoneyText(value, style: strong.copyWith(fontSize: 20)),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: const TextStyle(color: Color(0xff526b65), fontSize: 12),
          ),
        ],
      ],
    ),
  );
}

// A small storefront drawn locally so the demo needs no downloaded artwork.
class _Shop extends CustomPainter {
  const _Shop();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 320);
    final p = Paint();
    void box(double x, double y, double w, double h, Color color) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), p..color = color);
    canvas.drawCircle(const Offset(242, 50), 35, p..color = gold);
    for (final x in [30.0, 290.0]) {
      canvas.drawCircle(Offset(x, 145), 34, p..color = const Color(0xff49ab88));
      canvas.drawCircle(Offset(x, 158), 20, p..color = mint);
    }
    box(64, 58, 192, 102, mint);
    box(80, 78, 100, 64, ink);
    box(192, 78, 48, 82, ink);
    box(198, 86, 36, 40, teal);
    box(74, 138, 112, 8, gold);
    for (var i = 0; i < 6; i++) {
      box(
        87 + i * 15.0,
        110 - i % 3 * 5,
        10,
        28 + i % 3 * 5,
        i.isEven ? gold : mint,
      );
    }
    for (var i = 0; i < 9; i++) {
      final color = i.isEven ? gold : Colors.white;
      final x = 52 + i * 24.0;
      canvas.drawPath(
        Path()
          ..moveTo(x, 53)
          ..lineTo(70 + i * 20, 18)
          ..lineTo(90 + i * 20, 18)
          ..lineTo(x + 24, 53)
          ..close(),
        p..color = color,
      );
      canvas.drawCircle(Offset(x + 12, 53), 12, p);
    }
  }

  @override
  bool shouldRepaint(_Shop oldDelegate) => false;
}
