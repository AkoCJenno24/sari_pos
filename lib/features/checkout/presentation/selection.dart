import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../../catalog/domain/product.dart';
import '../../catalog/presentation/product_icons.dart';
import '../application/checkout.dart';
import '../data/catalog.dart';
import '../domain/sale.dart';
import 'payment.dart';
import 'receipt.dart';

class Selection extends StatefulWidget {
  const Selection(this.checkout, {super.key});
  final Checkout checkout;

  @override
  State<Selection> createState() => _SelectionState();
}

class _SelectionState extends State<Selection> {
  Checkout get checkout => widget.checkout;
  Future<List<StoreProduct>>? _catalogFuture;

  @override
  void initState() {
    super.initState();
    if (checkout.store case final StoreWorkspace workspace) {
      _catalogFuture = workspace.listProducts();
    }
  }

  List<StoreProduct> _fallbackProducts() => [
    for (final p in catalog)
      StoreProduct(
        id: p.name,
        unitId: p.name,
        name: p.name,
        price: p.price,
        tracked: false,
        imageKey: p.name.toLowerCase(),
      ),
  ];

  Future<void> _discard(BuildContext context) async {
    final t = Language.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Discard this sale?', 'Alisin ang bentang ito?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t('Keep selling', 'Magpatuloy')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Discard', 'Alisin')),
          ),
        ],
      ),
    );
    if (discard == true && context.mounted) {
      checkout.reset();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return ValueListenableBuilder(
      valueListenable: checkout,
      builder: (context, sale, _) {
        // If the payment route was removed externally, the checkout still
        // owns the pending attempt and the resulting receipt.
        if (ModalRoute.isCurrentOf(context) == true) {
          if (sale.completed) {
            return Receipt(sale, checkout, onNewSale: checkout.reset);
          }
          if (checkout.locked) return PaymentProgress(checkout);
        }
        final empty = sale.items.isEmpty;
        return PopScope<void>(
          canPop: empty || sale.completed,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _discard(context);
          },
          child: DemoPage(
            back: () => Navigator.maybePop(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: FutureBuilder<List<StoreProduct>>(
                    future: _catalogFuture,
                    builder: (context, snapshot) {
                      final products = _catalogFuture == null
                          ? _fallbackProducts()
                          : snapshot.data ?? _fallbackProducts();
                      return ListView(
                        children: [
                          Text(t.newSale, style: amount),
                          gap,
                          Text(
                            t(
                              'Tap an item to add one piece.',
                              'Pindutin para magdagdag ng isa.',
                            ),
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 16),
                          LayoutBuilder(
                            builder: (context, box) {
                              final single =
                                  MediaQuery.textScalerOf(context).scale(18) >
                                  26;
                              return Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final product in products)
                                    SizedBox(
                                      width: single
                                          ? box.maxWidth
                                          : (box.maxWidth - 8) / 2,
                                      child: _Tile(product, sale, checkout),
                                    ),
                                ],
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Semantics(
                  liveRegion: true,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          t(
                            '${sale.count} ${sale.count == 1 ? 'item' : 'items'}',
                            '${sale.count} piraso',
                          ),
                          style: strong,
                        ),
                      ),
                      Flexible(child: MoneyText(pesos(sale.total))),
                    ],
                  ),
                ),
                gap,
                FilledButton(
                  onPressed: empty
                      ? null
                      : () {
                          Navigator.push(context, PaymentRoute(checkout));
                        },
                  child: Text(t.review),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.product, this.sale, this.checkout);
  final StoreProduct product;
  final Sale sale;
  final Checkout checkout;
  @override
  Widget build(BuildContext context) {
    final saleProduct = product.toSaleProduct();
    final q = sale.items[saleProduct] ?? 0;
    final t = Language.of(context);
    final visual = productVisual(product.imageKey);
    return Semantics(
      button: true,
      liveRegion: q > 0,
      label:
          '${product.name}, ${pesos(product.price)}, $q ${t("selected", "napili")}',
      child: Material(
        color: q > 0 ? mint : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: corners,
          side: BorderSide(
            color: q > 0 ? teal : const Color(0xffc6ddd5),
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: corners,
          onTap: () => checkout.add(saleProduct),
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (product.favorite)
                        const Icon(
                          Icons.star,
                          color: Color(0xffd49400),
                          size: 18,
                        )
                      else
                        const SizedBox(width: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: q > 0 ? teal : gold,
                          borderRadius: corners,
                        ),
                        child: Text(
                          q > 0 ? '× $q' : '+',
                          style: strong.copyWith(
                            color: q > 0 ? Colors.white : ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  CircleAvatar(
                    backgroundColor: visual.bg,
                    radius: 32,
                    child: Icon(visual.icon, size: 40, color: visual.fg),
                  ),
                  gap,
                  Text(product.name, style: strong),
                  Text(
                    pesos(product.price),
                    style: const TextStyle(color: teal, fontSize: 18),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
