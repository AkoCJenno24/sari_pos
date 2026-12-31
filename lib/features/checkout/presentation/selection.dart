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
  List<StoreProduct>? _cachedProducts;
  bool _favoritesOnly = false;
  String? _selectedCategory;
  bool _initializedTab = false;
  String? _scannerNotice;

  Future<List<StoreProduct>> _loadCatalog(StoreWorkspace workspace) async {
    final list = await workspace.listProducts();
    _cachedProducts = list;
    return list;
  }

  @override
  void initState() {
    super.initState();
    if (checkout.store case final StoreWorkspace workspace) {
      _catalogFuture = _loadCatalog(workspace);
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

  void _chooseFilter({bool favorites = false, String? category}) {
    FocusScope.of(context).unfocus();
    setState(() {
      _search.clear();
      _favoritesOnly = favorites;
      _selectedCategory = category;
      _scannerNotice = null;
    });
  }

  ContinuousScanFeedback _applyScannedBarcode(
    Language t,
    List<StoreProduct> products,
    String code,
  ) {
    final match = findUnitByBarcode(products, code);
    if (match == null) {
      return (
        found: false,
        message: t(
          'No product found for barcode $code.',
          'Walang panindang tugma sa barcode $code.',
        ),
      );
    }
    if (match.unit.isBase) {
      checkout.add(match.product.toSaleProduct());
    } else {
      checkout.addUnit(match.product.toUnitSaleLine(match.unit));
    }
    final addedLabel = match.unit.isBase
        ? match.product.name
        : '${match.product.name} (${match.unit.label})';
    return (
      found: true,
      message: t('Added 1 $addedLabel', 'Nadagdag: 1 $addedLabel'),
    );
  }

  Future<void> _scanBarcode(List<StoreProduct> products) async {
    final t = Language.of(context);
    final messenger = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus();

    if (widget.scanner case final ContinuousBarcodeScanner continuous) {
      final status = await continuous.scanContinuous(
        context,
        onCode: (code) {
          if (mounted && _scannerNotice != null) {
            setState(() => _scannerNotice = null);
          }
          return _applyScannedBarcode(t, products, code);
        },
        summaryListenable: checkout,
        summaryBuilder: () {
          final sale = checkout.value;
          final count = sale.count;
          if (count == 0) {
            return t('Scan items to add', 'Mag-scan ng paninda');
          }
          return t(
            '$count ${count == 1 ? 'item' : 'items'} · ${pesos(sale.total)}',
            '$count piraso · ${pesos(sale.total)}',
          );
        },
      );
      if (!mounted) return;
      if (status == ScanStatus.permissionDenied ||
          status == ScanStatus.unavailable) {
        setState(() {
          _scannerNotice = t(
            'Camera access is unavailable. Use name search or tap items below.',
            'Hindi magamit ang camera. Maghanap gamit ang pangalan o pumili sa ibaba.',
          );
        });
      }
      return;
    }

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
        setState(() => _scannerNotice = null);
        final feedback = _applyScannedBarcode(t, products, code);
        messenger.showSnackBar(
          SnackBar(
            duration: Duration(seconds: feedback.found ? 2 : 4),
            content: Text(feedback.message),
          ),
        );
    }
  }

  Widget _catalog(AsyncSnapshot<List<StoreProduct>> snapshot, Sale sale) {
    final t = Language.of(context);
    if (snapshot.hasError && _cachedProducts == null) {
      return SariEmptyState(
        icon: Icons.error_outline_rounded,
        title: t('Could not load products.', 'Hindi mabuksan ang mga paninda.'),
        subtitle: t(
          'Check device storage and retry.',
          'Tingnan ang espasyo at subukang muli.',
        ),
        actionLabel: t('Retry', 'Subukang muli'),
        onAction: _refreshStock,
      );
    }
    // The built-in demo catalog is only for sessions without a workspace.
    final products = _catalogFuture == null
        ? _fallbackProducts()
        : (snapshot.data ?? _cachedProducts);
    if (products == null) {
      return const SariLoadingView();
    }
    _syncInitialTab(products);
    final columns = MediaQuery.textScalerOf(context).scale(18) > 26 ? 1 : 2;

    final categories = extractCategories(products);
    final filtered = filterProducts(
      products,
      favoritesOnly: _favoritesOnly,
      category: _selectedCategory,
      query: _search.text,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _searchBar(products),
        gap,
        Expanded(
          child: CustomScrollView(
            key: ValueKey((_search.text, _favoritesOnly, _selectedCategory)),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: _catalogActions(categories, filtered.isEmpty),
              ),
              SliverList.builder(
                itemCount: (filtered.length + columns - 1) ~/ columns,
                itemBuilder: (context, index) {
                  final start = index * columns;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _Tile(filtered[start], sale, checkout),
                          ),
                          if (columns == 2) ...[
                            gap,
                            Expanded(
                              child: start + 1 < filtered.length
                                  ? _Tile(filtered[start + 1], sale, checkout)
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _searchBar(List<StoreProduct> products) {
    final t = Language.of(context);
    return Row(
      children: [
        Expanded(
          child: TextField(
            key: const ValueKey('product-search'),
            controller: _search,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {
              _scannerNotice = null;
            }),
            decoration: InputDecoration(
              isDense: true,
              constraints: const BoxConstraints(minHeight: 48),
              hintText: t('Search items...', 'Maghanap ng paninda...'),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isNotEmpty
                  ? IconButton(
                      key: const ValueKey('clear-product-search'),
                      tooltip: t('Clear', 'Burahin'),
                      onPressed: () {
                        _search.clear();
                        FocusScope.of(context).unfocus();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    )
                  : null,
              border: const OutlineInputBorder(borderRadius: corners),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          key: const ValueKey('scan-barcode'),
          style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
          tooltip: t('Scan barcode', 'I-scan ang barcode'),
          onPressed: () => _scanBarcode(products),
          icon: const Icon(Icons.qr_code_scanner),
        ),
      ],
    );
  }

  Widget _catalogActions(List<String> categories, bool empty) {
    final t = Language.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        if (_search.text.trim().isEmpty || empty) ...[
          OutlinedButton.icon(
            key: const ValueKey('quick-sale-button'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(48, 44),
              backgroundColor: context.colors.surface,
            ),
            icon: const Icon(Icons.add, size: 19),
            label: Text(t('Quick Sale', 'Mabilisang benta')),
            onPressed: () async {
              FocusScope.of(context).unfocus();
              final line = await showQuickSaleDialog(context);
              if (line != null && mounted) {
                checkout.addQuick(line);
              }
            },
          ),
          gap,
        ],
        if (_search.text.trim().isEmpty) ...[
          Builder(
            builder: (context) {
              final c = context.colors;
              Widget chip({
                required Key key,
                required String label,
                required bool selected,
                required VoidCallback onSelected,
              }) => ChoiceChip(
                key: key,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                side: BorderSide(
                  color: selected ? c.primary : c.border,
                  width: selected ? 1.5 : 1,
                ),
                label: Text(
                  label,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? c.primaryStrong : c.textPrimary,
                  ),
                ),
                selected: selected,
                onSelected: (_) => onSelected(),
              );
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    chip(
                      key: const ValueKey('filter-favorites'),
                      label: t('Favorites', 'Paborito'),
                      selected: _favoritesOnly,
                      onSelected: () => _chooseFilter(favorites: true),
                    ),
                    gap,
                    chip(
                      key: const ValueKey('filter-all'),
                      label: t('All', 'Lahat'),
                      selected: !_favoritesOnly && _selectedCategory == null,
                      onSelected: () => _chooseFilter(),
                    ),
                    for (final category in categories) ...[
                      gap,
                      chip(
                        key: ValueKey('filter-cat-$category'),
                        label: category,
                        selected: _selectedCategory == category,
                        onSelected: () => _chooseFilter(category: category),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          gap,
        ],
        if (empty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                Text(
                  t('No matching products.', 'Walang nahanap na paninda.'),
                  textAlign: TextAlign.center,
                ),
                gap,
                TextButton(
                  onPressed: () => _chooseFilter(),
                  child: Text(t('Show all items', 'Ipakita lahat')),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _refreshStock() {
    if (checkout.store case final StoreWorkspace workspace) {
      setState(() {
        _catalogFuture = _loadCatalog(workspace);
      });
    }
  }

  Future<void> _review() async {
    final previousReceipt = checkout.lastReceipt?.id;
    await Navigator.push(context, PaymentRoute(checkout));
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    // New Sale from a receipt returns to this same selection route.
    if (checkout.value.isEmpty && checkout.lastReceipt?.id != previousReceipt) {
      _refreshStock();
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
            return Receipt(
              sale,
              checkout,
              onNewSale: () {
                checkout.reset();
                _refreshStock();
              },
            );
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
                      return _catalog(snapshot, sale);
                    },
                  ),
                ),
                if (sale.quickItems.isNotEmpty &&
                    MediaQuery.viewInsetsOf(context).bottom == 0) ...[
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
                const Divider(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Row(
                    children: [
                      Icon(
                        Icons.shopping_basket_outlined,
                        color: context.colors.primaryStrong,
                        size: 21,
                      ),
                      gap,
                      Expanded(
                        child: Text(
                          t(
                            '${sale.count} ${sale.count == 1 ? 'item' : 'items'}',
                            '${sale.count} piraso',
                          ),
                          style: context.strongStyle.copyWith(fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: MoneyText(
                            pesos(sale.total),
                            style: context.kpiAmountStyle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                gap,
                FilledButton(
                  onPressed: empty ? null : _review,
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
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                product.name,
                style: context.strongStyle.copyWith(fontSize: 17),
              ),
              const SizedBox(height: 2),
              Text(
                t('Select unit to add', 'Pumili ng unit na idadagdag'),
                style: context.captionStyle,
              ),
              const SizedBox(height: 12),
              for (final unit in product.allUnits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton(
                    key: ValueKey('pick-unit-${unit.label}'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () => Navigator.pop(sheet, unit),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            unit.isBase
                                ? t(
                                    '${unit.label} (1 pc)',
                                    '${unit.label} (1 piraso)',
                                  )
                                : t(
                                    '${unit.label} (${unit.piecesPerUnit} pcs)',
                                    '${unit.label} (${unit.piecesPerUnit} piraso)',
                                  ),
                            style: context.strongStyle.copyWith(fontSize: 15.5),
                          ),
                        ),
                        const SizedBox(width: 12),
                        MoneyText(
                          pesos(unit.price),
                          style: context.strongStyle.copyWith(
                            fontSize: 16,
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
    if (chosen == null || !context.mounted) return;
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
    final t = Language.of(context);
    final c = context.colors;
    final packs = sale.unitItems.entries.where(
      (e) => e.key.productId == product.id,
    );
    final q = baseQty + packs.fold<int>(0, (total, e) => total + e.value);
    final units = [
      if (baseQty > 0)
        t('$baseQty ${baseQty == 1 ? 'pc' : 'pcs'}', '$baseQty piraso'),
      for (final entry in packs) '${entry.value} × ${entry.key.unitLabel}',
    ].join(' · ');
    final available = product.available;
    final stock = !product.tracked || available == null
        ? null
        : available <= 0
        ? t('Out of stock', 'Ubos na')
        : t(
                '$available ${available == 1 ? 'pc' : 'pcs'}',
                '$available piraso',
              ) +
              (product.isLowStock ? t(' · Low', ' · Kaunti') : '');
    final isOutOfStock = product.tracked && available != null && available <= 0;
    void decrementOne() {
      HapticFeedback.selectionClick();
      if (baseQty > 0) {
        checkout.remove(saleProduct);
      } else if (packs.isNotEmpty) {
        checkout.removeUnit(packs.last.key);
      }
    }

    return Semantics(
      button: true,
      label:
          '${product.name}, ${pesos(product.price)}, $q ${t("selected", "napili")}, ${stock ?? ""}, $units',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: corners,
          boxShadow: context.cardShadow,
        ),
        child: Material(
          color: q > 0 ? c.primarySoft : c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: corners,
            side: BorderSide(
              color: q > 0
                  ? c.primary
                  : isOutOfStock
                  ? c.danger.withValues(alpha: 0.45)
                  : c.border,
              width: q > 0 ? 2 : 1.2,
            ),
          ),
          child: InkWell(
            borderRadius: corners,
            onTap: () {
              FocusScope.of(context).unfocus();
              HapticFeedback.lightImpact();
              if (product.hasPackUnits) {
                _pickUnit(context);
              } else {
                checkout.add(saleProduct);
              }
            },
            onLongPress: q > 0 ? decrementOne : null,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ProductAvatar(
                        imageKey: product.imageKey,
                        radius: 17,
                        iconSize: 20,
                      ),
                      if (product.favorite) ...[
                        const SizedBox(width: 3),
                        Icon(Icons.star, color: c.warning, size: 14),
                      ],
                      const SizedBox(width: 4),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (q > 0) ...[
                                  Material(
                                    color: c.surface,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: innerCorners,
                                      side: BorderSide(
                                        color: c.primary.withValues(alpha: 0.4),
                                      ),
                                    ),
                                    child: InkWell(
                                      key: ValueKey('dec-${product.name}'),
                                      borderRadius: innerCorners,
                                      onTap: decrementOne,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 4,
                                        ),
                                        child: Icon(
                                          Icons.remove,
                                          size: 16,
                                          color: c.primaryStrong,
                                          semanticLabel: t(
                                            'Remove one',
                                            'Magbawas ng isa',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Container(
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
                                      fontSize: 14,
                                      color: q > 0 ? c.onPrimary : c.badgeFg,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  gap,
                  ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.strongStyle.copyWith(
                            fontSize: 15,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        MoneyText(
                          pesos(product.price),
                          style: context.strongStyle.copyWith(
                            color: c.primaryStrong,
                            fontSize: 17,
                          ),
                        ),
                        if (stock != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            stock,
                            style: context.captionStyle.copyWith(
                              color: isOutOfStock
                                  ? c.danger
                                  : product.needsInventoryAttention
                                  ? c.warning
                                  : c.textSecondary,
                              fontWeight: isOutOfStock
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                        if (product.hasPackUnits) ...[
                          const SizedBox(height: 2),
                          Text(
                            q > 0
                                ? '${t("In cart", "Napili")}: $units'
                                : t('+ pack units', '+ may pack'),
                            style: context.captionStyle.copyWith(
                              color: q > 0 ? c.primaryStrong : c.textMuted,
                              fontWeight: q > 0
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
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
