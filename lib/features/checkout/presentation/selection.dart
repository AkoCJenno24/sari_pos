import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/barcode_scanner.dart';
import '../../catalog/application/store_workspace.dart';
import '../../catalog/domain/product.dart';
import '../../catalog/domain/product_search.dart';
import '../../catalog/presentation/product_icons.dart';
import '../application/checkout.dart';
import '../data/catalog.dart';
import '../domain/sale.dart';
import 'payment.dart';
import 'quick_sale_dialog.dart';
import 'receipt.dart';

class Selection extends StatefulWidget {
  const Selection(
    this.checkout, {
    super.key,
    this.scanner = const OfflineBarcodeScanner(),
  });
  final Checkout checkout;
  final BarcodeScanner scanner;

  @override
  State<Selection> createState() => _SelectionState();
}

class _SelectionState extends State<Selection> {
  Checkout get checkout => widget.checkout;
  final _search = TextEditingController();
  Future<List<StoreProduct>>? _catalogFuture;
  bool _favoritesOnly = false;
  String? _selectedCategory;
  bool _initializedTab = false;
  String? _scannerNotice;

  @override
  void initState() {
    super.initState();
    if (checkout.store case final StoreWorkspace workspace) {
      _catalogFuture = workspace.listProducts();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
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

  void _syncInitialTab(List<StoreProduct> products) {
    if (_initializedTab) return;
    _initializedTab = true;
    // Open on favorites when any favorite item exists; otherwise show all.
    _favoritesOnly = products.any((p) => p.favorite);
  }

  Future<void> _scanBarcode(List<StoreProduct> products) async {
    final t = Language.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await widget.scanner.scan(context);
    if (!mounted) return;

    switch (result.status) {
      case ScanStatus.cancelled:
        return;
      case ScanStatus.permissionDenied:
      case ScanStatus.unavailable:
        setState(() {
          _scannerNotice = t(
            'Camera access is unavailable. Use name search or tap items below.',
            'Hindi magamit ang camera. Maghanap gamit ang pangalan o pumili sa ibaba.',
          );
        });
        return;
      case ScanStatus.scanned:
        final code = result.code ?? '';
        final match = findUnitByBarcode(products, code);
        setState(() => _scannerNotice = null);
        if (match == null) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                t(
                  'No product found for barcode $code.',
                  'Walang panindang tugma sa barcode $code.',
                ),
              ),
            ),
          );
          return;
        }
        if (match.unit.isBase) {
          checkout.add(match.product.toSaleProduct());
        } else {
          checkout.addUnit(match.product.toUnitSaleLine(match.unit));
        }
        final addedLabel = match.unit.isBase
            ? match.product.name
            : '${match.product.name} (${match.unit.label})';
        messenger.showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            content: Text(t('Added 1 $addedLabel', 'Nadagdag: 1 $addedLabel')),
          ),
        );
    }
  }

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
        final empty = sale.isEmpty;
        return PopScope<void>(
          canPop: empty || sale.completed,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _discard(context);
          },
          child: DemoPage(
            title: t.newSale,
            showBottomNav: false,
            back: () => Navigator.maybePop(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: FutureBuilder<List<StoreProduct>>(
                    future: _catalogFuture,
                    builder: (context, snapshot) {
                      final loaded = _catalogFuture == null
                          ? _fallbackProducts()
                          : snapshot.data;
                      if (loaded != null) _syncInitialTab(loaded);
                      final products = loaded ?? _fallbackProducts();
                      final categories = extractCategories(products);
                      final filtered = filterProducts(
                        products,
                        favoritesOnly: _favoritesOnly,
                        category: _selectedCategory,
                        query: _search.text,
                      );

                      return ListView(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  key: const ValueKey('product-search'),
                                  controller: _search,
                                  onChanged: (_) => setState(() {}),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    hintText: t(
                                      'Search name or barcode',
                                      'Maghanap ng paninda',
                                    ),
                                    prefixIcon: const Icon(Icons.search),
                                    suffixIcon: _search.text.isNotEmpty
                                        ? IconButton(
                                            key: const ValueKey(
                                              'clear-product-search',
                                            ),
                                            tooltip: t('Clear', 'Burahin'),
                                            onPressed: () {
                                              _search.clear();
                                              setState(() {});
                                            },
                                            icon: const Icon(Icons.close),
                                          )
                                        : null,
                                    border: const OutlineInputBorder(
                                      borderRadius: corners,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filledTonal(
                                key: const ValueKey('scan-barcode'),
                                style: IconButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                ),
                                tooltip: t(
                                  'Scan barcode',
                                  'I-scan ang barcode',
                                ),
                                onPressed: () => _scanBarcode(products),
                                icon: const Icon(Icons.qr_code_scanner),
                              ),
                            ],
                          ),
                          if (_scannerNotice != null) ...[
                            gap,
                            Container(
                              key: const ValueKey('scanner-notice'),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: context.colors.dangerSoft,
                                borderRadius: corners,
                              ),
                              child: Text(
                                _scannerNotice!,
                                style: TextStyle(color: context.colors.danger),
                              ),
                            ),
                          ],
                          gap,
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                ActionChip(
                                  key: const ValueKey('quick-sale-button'),
                                  avatar: const Icon(Icons.bolt, size: 18),
                                  label: Text(
                                    t('Quick Sale', 'Mabilisang benta'),
                                  ),
                                  onPressed: () async {
                                    final line = await showQuickSaleDialog(
                                      context,
                                    );
                                    if (line != null && mounted) {
                                      checkout.addQuick(line);
                                    }
                                  },
                                ),
                                const SizedBox(width: 8),
                                ChoiceChip(
                                  key: const ValueKey('filter-favorites'),
                                  label: Text(t('Favorites', 'Paborito')),
                                  selected:
                                      _search.text.trim().isEmpty &&
                                      _favoritesOnly,
                                  onSelected: (_) => setState(() {
                                    _search.clear();
                                    _favoritesOnly = true;
                                    _selectedCategory = null;
                                  }),
                                ),
                                const SizedBox(width: 8),
                                ChoiceChip(
                                  key: const ValueKey('filter-all'),
                                  label: Text(t('All', 'Lahat')),
                                  selected:
                                      _search.text.trim().isEmpty &&
                                      !_favoritesOnly &&
                                      _selectedCategory == null,
                                  onSelected: (_) => setState(() {
                                    _search.clear();
                                    _favoritesOnly = false;
                                    _selectedCategory = null;
                                  }),
                                ),
                                for (final category in categories) ...[
                                  const SizedBox(width: 8),
                                  ChoiceChip(
                                    key: ValueKey('filter-cat-$category'),
                                    label: Text(category),
                                    selected:
                                        _search.text.trim().isEmpty &&
                                        !_favoritesOnly &&
                                        _selectedCategory == category,
                                    onSelected: (_) => setState(() {
                                      _search.clear();
                                      _favoritesOnly = false;
                                      _selectedCategory = category;
                                    }),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          gap,
                          if (filtered.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child: Column(
                                children: [
                                  Text(
                                    t(
                                      'No matching products.',
                                      'Walang nahanap na paninda.',
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  gap,
                                  TextButton(
                                    onPressed: () => setState(() {
                                      _search.clear();
                                      _favoritesOnly = false;
                                      _selectedCategory = null;
                                    }),
                                    child: Text(
                                      t('Show all items', 'Ipakita lahat'),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            LayoutBuilder(
                              builder: (context, box) {
                                final single =
                                    MediaQuery.textScalerOf(context).scale(18) >
                                    26;
                                return Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final product in filtered)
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
                if (sale.quickItems.isNotEmpty) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final entry in sale.quickItems.entries) ...[
                          InputChip(
                            label: Text(
                              '${entry.value}× ${entry.key.name ?? t("Quick Sale", "Mabilisang benta")} (${pesos(entry.key.price * entry.value)})',
                            ),
                            onDeleted: () => checkout.removeQuick(entry.key),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                  gap,
                ],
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

  Future<void> _pickUnit(BuildContext context) async {
    final t = Language.of(context);
    final chosen = await showModalBottomSheet<ProductUnit>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${product.name} · ${t("Select unit", "Pumili ng unit")}',
                style: strong,
              ),
              gap,
              for (final unit in product.allUnits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton(
                    key: ValueKey('pick-unit-${unit.label}'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 52),
                    ),
                    onPressed: () => Navigator.pop(sheet, unit),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            unit.isBase
                                ? '${unit.label} (1 pc)'
                                : '${unit.label} (${unit.piecesPerUnit} pcs)',
                            style: context.strongStyle,
                          ),
                        ),
                        MoneyText(
                          pesos(unit.price),
                          style: context.strongStyle.copyWith(
                            color: context.colors.primaryStrong,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen == null) return;
    HapticFeedback.lightImpact();
    if (chosen.isBase) {
      checkout.add(product.toSaleProduct());
    } else {
      checkout.addUnit(product.toUnitSaleLine(chosen));
    }
  }

  @override
  Widget build(BuildContext context) {
    final saleProduct = product.toSaleProduct();
    final baseQty = sale.items[saleProduct] ?? 0;
    final packQty = sale.unitItems.entries
        .where((e) => e.key.productId == product.id)
        .fold(0, (sum, e) => sum + e.value);
    final q = baseQty + packQty;
    final t = Language.of(context);
    final c = context.colors;
    return Semantics(
      button: true,
      liveRegion: q > 0,
      label:
          '${product.name}, ${pesos(product.price)}, $q ${t("selected", "napili")}',
      child: Material(
        color: q > 0 ? c.primarySoft : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: corners,
          side: BorderSide(color: q > 0 ? c.primary : c.border, width: 2),
        ),
        child: InkWell(
          borderRadius: corners,
          onTap: () {
            HapticFeedback.lightImpact();
            if (product.hasPackUnits) {
              _pickUnit(context);
            } else {
              checkout.add(saleProduct);
            }
          },
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (product.favorite)
                        Icon(Icons.star, color: c.warning, size: 18)
                      else
                        const SizedBox(width: 18),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: q > 0 ? c.primary : c.badgeBg,
                          borderRadius: innerCorners,
                        ),
                        child: Text(
                          q > 0 ? '× $q' : '+',
                          style: context.strongStyle.copyWith(
                            fontSize: 15,
                            color: q > 0 ? c.onPrimary : c.badgeFg,
                          ),
                        ),
                      ),
                    ],
                  ),
                  ProductAvatar(
                    imageKey: product.imageKey,
                    radius: 32,
                    iconSize: 40,
                  ),
                  gap,
                  Text(product.name, style: context.strongStyle),
                  Text(
                    pesos(product.price),
                    style: TextStyle(
                      color: c.primaryStrong,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (product.hasPackUnits)
                    Text(
                      t('+ pack units', '+ may pack'),
                      style: TextStyle(color: c.textSecondary, fontSize: 12),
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
