import 'dart:typed_data';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../history/domain/phase3_extensions.dart';
import '../application/barcode_scanner.dart';
import '../application/product_photo_picker.dart';
import '../application/store_workspace.dart';
import '../domain/inventory_cost.dart';
import '../domain/product.dart';
import '../domain/product_category.dart';
import '../domain/product_search.dart';
import 'categories_page.dart';
import 'edit_product_page.dart';
import 'inventory_page.dart';
import 'product_icons.dart';
import 'product_photo_crop_page.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage(
    this.workspace, {
    super.key,
    this.scanner = const OfflineBarcodeScanner(),
    this.photoPicker,
    this.showBackButton = true,
    this.refreshTick,
  });

  final StoreWorkspace workspace;
  final BarcodeScanner scanner;
  final ProductPhotoPicker? photoPicker;
  final bool showBackButton;
  final ValueListenable<int>? refreshTick;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final _search = TextEditingController();
  String _query = '';
  String? _selectedCategory;
  bool _favoritesOnly = false;
  bool _gridView = false;
  late Future<
    ({
      List<StoreProduct> products,
      List<StoreProduct> archived,
      Map<String, String> categoryColors,
    })
  >
  _dataFuture = _loadData();
  ({
    List<StoreProduct> products,
    List<StoreProduct> archived,
    Map<String, String> categoryColors,
  })?
  _cachedData;

  @override
  void initState() {
    super.initState();
    widget.refreshTick?.addListener(_onExternalRefresh);
  }

  @override
  void didUpdateWidget(ProductsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTick != widget.refreshTick) {
      oldWidget.refreshTick?.removeListener(_onExternalRefresh);
      widget.refreshTick?.addListener(_onExternalRefresh);
    }
  }

  void _onExternalRefresh() {
    if (mounted) _reload();
  }

  @override
  void dispose() {
    widget.refreshTick?.removeListener(_onExternalRefresh);
    _search.dispose();
    super.dispose();
  }

  Future<void> _scanSearchBarcode() async {
    final t = Language.of(context);
    final scan = await widget.scanner.scan(context);
    if (!mounted) return;
    if (scan.status == ScanStatus.scanned &&
        (scan.code?.trim().isNotEmpty ?? false)) {
      final code = scan.code!.trim();
      setState(() {
        _search.text = code;
        _query = code;
      });
    } else if (scan.status == ScanStatus.permissionDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'Camera permission denied. Type the barcode in search.',
              'Walang pahintulot sa camera. I-type na lang ang barcode sa search.',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _openCategoriesManager() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => CategoriesPage(widget.workspace)),
    );
    if (mounted) _reload();
  }

  Future<
    ({
      List<StoreProduct> products,
      List<StoreProduct> archived,
      Map<String, String> categoryColors,
    })
  >
  _loadData() async {
    final allProducts = await widget.workspace.listProducts(
      includeArchived: true,
    );
    final categories = await widget.workspace.listProductCategories();
    final result = (
      products: [
        for (final p in allProducts)
          if (p.archivedAt == null) p,
      ],
      archived: [
        for (final p in allProducts)
          if (p.archivedAt != null) p,
      ],
      categoryColors: {
        for (final cat in categories)
          normalizeCategoryName(cat.name).toLowerCase(): cat.colorKey,
      },
    );
    _cachedData = result;
    return result;
  }

  Future<void> _showArchivedSheet(List<StoreProduct> archived) async {
    final t = Language.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t('Archived Products', 'Mga naka-archive na paninda'),
                style: context.strongStyle.copyWith(fontSize: 17),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: archived.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final p = archived[i];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: corners,
                        border: Border.all(color: context.colors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name, style: context.strongStyle),
                                Text(
                                  pesos(p.price),
                                  style: TextStyle(
                                    color: context.colors.textSecondary,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          FilledButton.tonal(
                            key: ValueKey('restore-product-${p.name}'),
                            onPressed: () async {
                              await widget.workspace.restoreProduct(p.id);
                              if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                              if (!mounted) return;
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    t(
                                      'Restored ${p.name}.',
                                      'Naibalik ang ${p.name}.',
                                    ),
                                  ),
                                ),
                              );
                              _reload();
                            },
                            child: Text(t('Restore', 'Ibalik')),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _reload() {
    setState(() {
      _dataFuture = _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Products', 'Paninda'),
      activeTab: AppTab.products,
      back: widget.showBackButton ? () => Navigator.maybePop(context) : null,
      trailing: IconButton(
        key: const ValueKey('add-product-button'),
        tooltip: t('Add Product', 'Magdagdag ng paninda'),
        onPressed: () async {
          final added = await Navigator.push<bool>(
            context,
            MaterialPageRoute<bool>(
              builder: (_) => AddProductPage(
                widget.workspace,
                scanner: widget.scanner,
                photoPicker: widget.photoPicker,
              ),
            ),
          );
          if (added == true && mounted) _reload();
        },
        icon: Icon(
          Icons.add_circle_outline,
          color: context.colors.primary,
          size: 26,
        ),
      ),
      child:
          FutureBuilder<
            ({
              List<StoreProduct> products,
              List<StoreProduct> archived,
              Map<String, String> categoryColors,
            })
          >(
            future: _dataFuture,
            builder: (context, snapshot) {
              if (snapshot.hasError && _cachedData == null) {
                return SariEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: t(
                    'Cannot load products. Check device storage and retry.',
                    'Hindi mabuksan ang mga paninda. Subukang muli.',
                  ),
                  actionLabel: t('Retry', 'Subukang muli'),
                  onAction: _reload,
                );
              }
              if (snapshot.connectionState != ConnectionState.done &&
                  _cachedData == null) {
                return const SariLoadingView();
              }
              final data = snapshot.data ?? _cachedData;
              final all = data?.products ?? const [];
              final archived = data?.archived ?? const [];
              final categoryColors = data?.categoryColors ?? const {};
              final categories = extractCategories(all);
              final activeCategory =
                  _selectedCategory != null &&
                      categories.contains(_selectedCategory)
                  ? _selectedCategory
                  : null;
              final favCount = all.where((p) => p.favorite).length;
              final searched = _query.trim().isEmpty
                  ? all
                  : filterProducts(all, query: _query);
              final visible = searched.where((p) {
                if (_favoritesOnly && !p.favorite) return false;
                if (activeCategory != null &&
                    p.category?.trim().toLowerCase() !=
                        activeCategory.toLowerCase()) {
                  return false;
                }
                return true;
              }).toList();
              final hasActiveFilters =
                  _query.trim().isNotEmpty ||
                  _favoritesOnly ||
                  activeCategory != null;

              final textScale = MediaQuery.textScalerOf(context).scale(1.0);
              final gridExtent =
                  190.0 + ((textScale - 1.0).clamp(0.0, 0.8) * 70.0);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const ValueKey('products-search'),
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: t(
                        'Search products...',
                        'Hanapin ang paninda...',
                      ),
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_query.isNotEmpty)
                            IconButton(
                              key: const ValueKey('products-search-clear'),
                              tooltip: t('Clear search', 'Burahin ang hanap'),
                              onPressed: () {
                                _search.clear();
                                FocusScope.of(context).unfocus();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close, size: 18),
                            ),
                          IconButton(
                            key: const ValueKey('products-search-scan'),
                            tooltip: t('Scan barcode', 'I-scan ang barcode'),
                            onPressed: _scanSearchBarcode,
                            icon: Icon(
                              Icons.qr_code_scanner,
                              size: 20,
                              color: context.colors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _ProductToolbarButton(
                          key: const ValueKey('filter-all-products'),
                          label: '${t("All", "Lahat")} (${all.length})',
                          selected: !_favoritesOnly,
                          onTap: () {
                            FocusScope.of(context).unfocus();
                            setState(() => _favoritesOnly = false);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ProductToolbarButton(
                          key: const ValueKey('filter-favorite-products'),
                          icon: Icons.star_outline_rounded,
                          label: '${t("Favorites", "Paborito")} ($favCount)',
                          selected: _favoritesOnly,
                          onTap: () {
                            FocusScope.of(context).unfocus();
                            setState(() => _favoritesOnly = true);
                          },
                        ),
                      ),
                    ],
                  ),
                  if (categories.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            key: const ValueKey('products-category-all'),
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              t('All categories', 'Lahat ng kategorya'),
                            ),
                            selected: activeCategory == null,
                            onSelected: (_) {
                              FocusScope.of(context).unfocus();
                              setState(() => _selectedCategory = null);
                            },
                          ),
                          for (final cat in categories) ...[
                            const SizedBox(width: 6),
                            ChoiceChip(
                              key: ValueKey('products-category-$cat'),
                              visualDensity: VisualDensity.compact,
                              label: Text(cat),
                              selected: activeCategory == cat,
                              onSelected: (selected) {
                                FocusScope.of(context).unfocus();
                                setState(
                                  () =>
                                      _selectedCategory = selected ? cat : null,
                                );
                              },
                            ),
                          ],
                          const SizedBox(width: 6),
                          ActionChip(
                            key: const ValueKey('products-manage-categories'),
                            visualDensity: VisualDensity.compact,
                            avatar: Icon(
                              Icons.tune,
                              size: 16,
                              color: context.colors.primary,
                            ),
                            label: Text(t('Categories', 'Kategorya')),
                            onPressed: _openCategoriesManager,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              t(
                                '${visible.length} ${visible.length == 1 ? 'item' : 'items'}',
                                '${visible.length} paninda',
                              ),
                              style: TextStyle(
                                color: context.colors.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (archived.isNotEmpty)
                              TextButton.icon(
                                key: const ValueKey('show-archived-products'),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                onPressed: () => _showArchivedSheet(archived),
                                icon: const Icon(
                                  Icons.archive_outlined,
                                  size: 15,
                                ),
                                label: Text(
                                  t(
                                    'Archived (${archived.length})',
                                    'Naka-archive (${archived.length})',
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _ViewModeToggle(
                        gridView: _gridView,
                        onChanged: (grid) => setState(() => _gridView = grid),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: visible.isEmpty
                        ? SariEmptyState(
                            icon: hasActiveFilters
                                ? Icons.search_off_rounded
                                : Icons.inventory_2_outlined,
                            title: hasActiveFilters
                                ? (_favoritesOnly &&
                                          _query.trim().isEmpty &&
                                          activeCategory == null
                                      ? t(
                                          'No favorite products yet.',
                                          'Wala pang paboritong paninda.',
                                        )
                                      : t(
                                          'No matching products.',
                                          'Walang tugmang paninda.',
                                        ))
                                : t(
                                    'No products yet. Tap + to add your first item.',
                                    'Wala pang paninda. Pindutin ang + para magdagdag.',
                                  ),
                            subtitle: hasActiveFilters
                                ? (_favoritesOnly &&
                                          _query.trim().isEmpty &&
                                          activeCategory == null
                                      ? t(
                                          'Star your fastest-selling items to find them quickly.',
                                          'I-star ang mabiling paninda para mabilis mahanap.',
                                        )
                                      : t(
                                          'Try another keyword or clear your active filters.',
                                          'Subukan ang ibang salita o i-clear ang filter.',
                                        ))
                                : t(
                                    'Add items with prices so you can ring up sales in seconds.',
                                    'Magdagdag ng paninda at presyo para mabilis ang benta.',
                                  ),
                            actionLabel: hasActiveFilters
                                ? (_favoritesOnly &&
                                          _query.trim().isEmpty &&
                                          activeCategory == null
                                      ? null
                                      : t(
                                          'Clear filters',
                                          'I-clear ang filter',
                                        ))
                                : t('Add Product', 'Magdagdag ng paninda'),
                            onAction: hasActiveFilters
                                ? (_favoritesOnly &&
                                          _query.trim().isEmpty &&
                                          activeCategory == null
                                      ? null
                                      : () {
                                          _search.clear();
                                          setState(() {
                                            _query = '';
                                            _favoritesOnly = false;
                                            _selectedCategory = null;
                                          });
                                        })
                                : () async {
                                    final added = await Navigator.push<bool>(
                                      context,
                                      MaterialPageRoute<bool>(
                                        builder: (_) => AddProductPage(
                                          widget.workspace,
                                          scanner: widget.scanner,
                                          photoPicker: widget.photoPicker,
                                        ),
                                      ),
                                    );
                                    if (added == true && mounted) _reload();
                                  },
                          )
                        : RefreshIndicator(
                            onRefresh: () async {
                              final next = _loadData();
                              setState(() {
                                _dataFuture = next;
                              });
                              await next.then<void>((_) {}).catchError((_) {});
                            },
                            child: _gridView
                                ? GridView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.only(bottom: 16),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          mainAxisSpacing: 10,
                                          crossAxisSpacing: 10,
                                          mainAxisExtent: gridExtent,
                                        ),
                                    itemCount: visible.length,
                                    itemBuilder: (context, index) {
                                      final prod = visible[index];
                                      final catColor = prod.category == null
                                          ? null
                                          : resolveCategoryColorKey(
                                              prod.category!,
                                              customColors: categoryColors,
                                            );
                                      return _ProductGridCard(
                                        prod,
                                        categoryColorKey: catColor,
                                        onTap: () async {
                                          final changed =
                                              await Navigator.push<bool>(
                                                context,
                                                MaterialPageRoute<bool>(
                                                  builder: (_) =>
                                                      ProductUnitsPage(
                                                        widget.workspace,
                                                        prod,
                                                        scanner: widget.scanner,
                                                        photoPicker:
                                                            widget.photoPicker,
                                                        categoryColorKey:
                                                            catColor,
                                                      ),
                                                ),
                                              );
                                          if (changed == true && mounted)
                                            _reload();
                                        },
                                      );
                                    },
                                  )
                                : ListView.separated(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.only(bottom: 16),
                                    itemCount: visible.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 10),
                                    itemBuilder: (context, index) {
                                      final prod = visible[index];
                                      final catColor = prod.category == null
                                          ? null
                                          : resolveCategoryColorKey(
                                              prod.category!,
                                              customColors: categoryColors,
                                            );
                                      return _ProductCard(
                                        prod,
                                        categoryColorKey: catColor,
                                        onTap: () async {
                                          final changed =
                                              await Navigator.push<bool>(
                                                context,
                                                MaterialPageRoute<bool>(
                                                  builder: (_) =>
                                                      ProductUnitsPage(
                                                        widget.workspace,
                                                        prod,
                                                        scanner: widget.scanner,
                                                        photoPicker:
                                                            widget.photoPicker,
                                                        categoryColorKey:
                                                            catColor,
                                                      ),
                                                ),
                                              );
                                          if (changed == true && mounted)
                                            _reload();
                                        },
                                      );
                                    },
                                  ),
                          ),
                  ),
                ],
              );
            },
          ),
    );
  }
}

class _ProductToolbarButton extends StatelessWidget {
  const _ProductToolbarButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bg = selected ? c.primary : c.surface;
    final fg = selected ? c.onPrimary : c.textPrimary;
    final borderColor = selected ? c.primary : c.border;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 15, color: fg),
                  const SizedBox(width: 4),
                ],
                Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: fg,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ViewModeToggle extends StatelessWidget {
  const _ViewModeToggle({required this.gridView, required this.onChanged});

  final bool gridView;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      padding: const EdgeInsets.all(2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ViewModeOption(
            key: const ValueKey('products-view-list'),
            icon: Icons.view_list_rounded,
            tooltip: t('List view', 'Listahan'),
            selected: !gridView,
            onTap: () => onChanged(false),
          ),
          _ViewModeOption(
            key: const ValueKey('products-view-grid'),
            icon: Icons.grid_view_rounded,
            tooltip: t('Grid view', 'Grid'),
            selected: gridView,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _ViewModeOption extends StatelessWidget {
  const _ViewModeOption({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected ? c.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Icon(
              icon,
              size: 20,
              color: selected ? c.primary : c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductStockBadge extends StatelessWidget {
  const _ProductStockBadge(this.product);

  final StoreProduct product;

  @override
  Widget build(BuildContext context) {
    if (!product.tracked) return const SizedBox.shrink();
    final t = Language.of(context);
    final c = context.colors;
    final available = product.available ?? 0;
    final (String label, Color bg, Color fg) = product.isOutOfStock
        ? (
            available < 0
                ? t('Short ($available)', 'Kulang ($available)')
                : t('Out of stock', 'Ubos na'),
            c.dangerSoft,
            c.danger,
          )
        : product.isLowStockOnly
        ? (
            t('Low · $available', 'Mababa · $available'),
            c.warningSoft,
            c.warning,
          )
        : (
            t('$available pcs', '$available piraso'),
            c.elevatedSurface,
            c.textSecondary,
          );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _ProductGridCard extends StatelessWidget {
  const _ProductGridCard(
    this.product, {
    required this.onTap,
    this.categoryColorKey,
  });
  final StoreProduct product;
  final VoidCallback onTap;
  final String? categoryColorKey;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasBadges =
        product.category != null || product.hasPackUnits || product.tracked;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: corners,
            boxShadow: context.cardShadow,
          ),
          child: Material(
            color: c.surface,
            borderRadius: corners,
            child: InkWell(
              key: ValueKey('product-card-${product.name}'),
              borderRadius: corners,
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  borderRadius: corners,
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProductAvatar(
                          imageKey: product.imageKey,
                          radius: 20,
                          iconSize: 22,
                        ),
                        const Spacer(),
                        if (product.favorite)
                          Icon(Icons.star, color: c.warning, size: 18),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.strongStyle.copyWith(
                            fontSize: 14,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                    if (hasBadges) ...[
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 3,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (product.category != null)
                            CategoryBadge(
                              name: product.category!,
                              colorKey:
                                  categoryColorKey ??
                                  resolveCategoryColorKey(product.category!),
                            ),
                          if (product.tracked) _ProductStockBadge(product),
                          if (product.hasPackUnits)
                            Text(
                              '+${product.packUnits.length} ${product.packUnits.length == 1 ? 'pack' : 'packs'}',
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        pesos(product.price),
                        style: TextStyle(
                          color: c.primaryStrong,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard(
    this.product, {
    required this.onTap,
    this.categoryColorKey,
  });
  final StoreProduct product;
  final VoidCallback onTap;
  final String? categoryColorKey;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasBadges =
        product.category != null || product.hasPackUnits || product.tracked;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: corners,
            boxShadow: context.cardShadow,
          ),
          child: Material(
            color: c.surface,
            borderRadius: corners,
            child: InkWell(
              key: ValueKey('product-card-${product.name}'),
              borderRadius: corners,
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  borderRadius: corners,
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    ProductAvatar(
                      imageKey: product.imageKey,
                      radius: 22,
                      iconSize: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: product.name,
                              children: [
                                if (product.favorite)
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 4),
                                      child: Icon(
                                        Icons.star,
                                        color: c.warning,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.strongStyle.copyWith(
                              fontSize: 15,
                              height: 1.2,
                            ),
                          ),
                          if (hasBadges) ...[
                            const SizedBox(height: 5),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (product.category != null)
                                  CategoryBadge(
                                    name: product.category!,
                                    colorKey:
                                        categoryColorKey ??
                                        resolveCategoryColorKey(
                                          product.category!,
                                        ),
                                  ),
                                if (product.tracked)
                                  _ProductStockBadge(product),
                                if (product.hasPackUnits)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.elevatedSurface,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '+${product.packUnits.length} ${product.packUnits.length == 1 ? 'pack' : 'packs'}',
                                      style: TextStyle(
                                        color: c.textSecondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      pesos(product.price),
                      style: TextStyle(
                        color: c.primaryStrong,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProductUnitsPage extends StatefulWidget {
  const ProductUnitsPage(
    this.workspace,
    this.initialProduct, {
    super.key,
    this.scanner = const OfflineBarcodeScanner(),
    this.photoPicker,
    this.categoryColorKey,
  });
  final StoreWorkspace workspace;
  final StoreProduct initialProduct;
  final BarcodeScanner scanner;
  final ProductPhotoPicker? photoPicker;
  final String? categoryColorKey;

  @override
  State<ProductUnitsPage> createState() => _ProductUnitsPageState();
}

class _ProductUnitsPageState extends State<ProductUnitsPage> {
  final _label = TextEditingController();
  final _pieces = TextEditingController();
  final _price = TextEditingController();
  final _barcode = TextEditingController();

  late StoreProduct _product = widget.initialProduct;
  bool _changed = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _label.dispose();
    _pieces.dispose();
    _price.dispose();
    _barcode.dispose();
    super.dispose();
  }

  Future<void> _refreshProduct() async {
    final all = await widget.workspace.listProducts();
    final updated = all.where((p) => p.id == _product.id).firstOrNull;
    if (updated != null && mounted) {
      setState(() => _product = updated);
    }
  }

  Future<void> _addPackUnit() async {
    if (_saving) return;
    final t = Language.of(context);
    final result = validatePackUnitInput(
      label: _label.text,
      piecesPerUnitText: _pieces.text,
      priceText: _price.text,
      barcode: _barcode.text,
    );
    if (result.error != null) {
      setState(() {
        _error = switch (result.error!) {
          PackUnitValidationError.blankLabel => t(
            'Enter a pack name (for example: box, pack, case).',
            'Ilagay ang pangalan ng pack (hal. box, pack, case).',
          ),
          PackUnitValidationError.reservedBaseLabel => t(
            'Piece is already the base unit. Enter a pack name.',
            'Base unit na ang piece. Gumamit ng ibang pangalan.',
          ),
          PackUnitValidationError.invalidPiecesPerUnit => t(
            'Pieces per pack must be a whole number (2 or more).',
            'Buong numero lang ang laman ng pack (2 pataas).',
          ),
          PackUnitValidationError.invalidPrice => t(
            'Enter a valid selling price above ₱0.00.',
            'Maglagay ng tamang presyo na mas mataas sa ₱0.00.',
          ),
        };
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.workspace.addProductUnit(_product.id, result.value!);
      _label.clear();
      _pieces.clear();
      _price.clear();
      _barcode.clear();
      _changed = true;
      await _refreshProduct();
    } on ProductConflict catch (conflict) {
      if (!mounted) return;
      setState(() {
        _error = conflict == ProductConflict.duplicateBarcode
            ? t(
                'That barcode is already used by another unit.',
                'Ginagamit na ang barcode na ito.',
              )
            : t(
                'This product already has a unit with that name.',
                'May ganitong unit na ang panindang ito.',
              );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = t(
          'Could not save pack unit. Check storage and retry.',
          'Hindi na-save ang pack unit. Subukang muli.',
        );
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editPrice(ProductUnit unit) async {
    final t = Language.of(context);
    final controller = TextEditingController(text: decimalAmount(unit.price));
    String? dialogError;
    try {
      final newPrice = await showDialog<int>(
        context: context,
        builder: (dialog) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(
              t(
                'Update ${unit.label} price',
                'Baguhin ang presyo (${unit.label})',
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const ValueKey('edit-unit-price-field'),
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: t('Selling price (₱)', 'Presyo ng benta (₱)'),
                    ),
                  ),
                  if (dialogError != null) ...[
                    gap,
                    Text(
                      dialogError!,
                      style: TextStyle(color: context.colors.danger),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: Text(t('Cancel', 'Kanselahin')),
              ),
              FilledButton(
                key: const ValueKey('save-unit-price'),
                onPressed: () {
                  final parsed = parseCash(controller.text.trim());
                  if (parsed == null || parsed <= 0) {
                    setDialogState(() {
                      dialogError = t(
                        'Enter a valid price above ₱0.00.',
                        'Maglagay ng tamang presyo.',
                      );
                    });
                    return;
                  }
                  Navigator.pop(dialog, parsed);
                },
                child: Text(t('Save', 'I-save')),
              ),
            ],
          ),
        ),
      );
      if (newPrice == null || !mounted) return;
      await widget.workspace.updateUnitPrice(unit.id, newPrice);
      _changed = true;
      await _refreshProduct();
    } finally {
      controller.dispose();
    }
  }

  Future<void> _toggleFavorite() async {
    if (_saving) return;
    final res = validateProductUpdateInput(
      name: _product.name,
      tracked: _product.tracked,
      category: _product.category ?? '',
      favorite: !_product.favorite,
      imageKey: _product.imageKey,
      lowStockThresholdText: _product.lowStockThreshold != null
          ? '${_product.lowStockThreshold}'
          : '',
      barcode: _product.barcode ?? '',
    );
    if (res.value == null) return;
    setState(() => _saving = true);
    try {
      final updated = await widget.workspace.updateProduct(
        _product.id,
        res.value!,
      );
      if (!mounted) return;
      _changed = true;
      setState(() => _product = updated);
    } catch (_) {
      // Non-fatal: keep existing favorite state if local write fails.
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editProduct() async {
    final updated = await Navigator.push<StoreProduct>(
      context,
      MaterialPageRoute<StoreProduct>(
        builder: (_) => EditProductPage(
          widget.workspace,
          _product,
          scanner: widget.scanner,
          photoPicker: widget.photoPicker,
        ),
      ),
    );
    if (updated != null && mounted) {
      _changed = true;
      setState(() => _product = updated);
    }
  }

  Future<void> _deleteOrArchiveProduct() async {
    final t = Language.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(
          t('Delete "${_product.name}"?', 'Burahin ang "${_product.name}"?'),
        ),
        content: Text(
          t(
            'Unused products are deleted permanently. Products with sales or stock history can be archived once stock is cleared.',
            'Tuluyang mabubura ang hindi pa nagamit na paninda. Maaaring i-archive ang may benta kapag 0 na ang stock.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t('Cancel', 'Kanselahin')),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete-product'),
            style: dialogDangerButtonStyle(dialog),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Continue', 'Ituloy')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await widget.workspace.deleteProduct(_product.id);
      if (mounted) Navigator.pop(context, true);
    } on ArchiveConflict catch (conflict) {
      if (!mounted) return;
      if (conflict == ArchiveConflict.inUseCannotDelete) {
        try {
          await widget.workspace.archiveProduct(_product.id);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                t(
                  '"${_product.name}" was archived to preserve sales history.',
                  'Na-archive ang "${_product.name}" para mapanatili ang kasaysayan.',
                ),
              ),
            ),
          );
          Navigator.pop(context, true);
        } on ArchiveConflict {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                t(
                  'Clear remaining stock in Inventory before archiving this product.',
                  'I-clear muna ang natitirang stock sa Inventory bago i-archive.',
                ),
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    return DemoPage(
      title: _product.name,
      activeTab: AppTab.products,
      showBottomNav: false,
      back: () => Navigator.pop(context, _changed),
      trailing: IconButton(
        key: const ValueKey('toggle-product-favorite'),
        tooltip: _product.favorite
            ? t('Remove from favorites', 'Alisin sa paborito')
            : t('Add to favorites', 'Idagdag sa paborito'),
        onPressed: _saving ? null : _toggleFavorite,
        icon: Icon(
          _product.favorite ? Icons.star_rounded : Icons.star_outline_rounded,
          color: _product.favorite ? c.warning : c.textSecondary,
          size: 26,
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.only(top: 4, bottom: 16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: corners,
              border: Border.all(color: c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ProductAvatar(
                      imageKey: _product.imageKey,
                      radius: 26,
                      iconSize: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_product.category != null) ...[
                            CategoryBadge(
                              name: _product.category!,
                              colorKey:
                                  widget.categoryColorKey ??
                                  resolveCategoryColorKey(_product.category!),
                            ),
                            const SizedBox(height: 6),
                          ],
                          Text(
                            pesos(_product.price),
                            style: context.amountStyle.copyWith(
                              fontSize: 20,
                              color: c.primaryStrong,
                            ),
                          ),
                          if (_product.tracked)
                            InkWell(
                              key: const ValueKey('product-manage-inventory'),
                              borderRadius: BorderRadius.circular(6),
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        InventoryPage(widget.workspace),
                                  ),
                                );
                                if (mounted) {
                                  _changed = true;
                                  await _refreshProduct();
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Wrap(
                                  spacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      t(
                                        'On hand: ${_product.available ?? 0} pcs',
                                        'Stock: ${_product.available ?? 0} piraso',
                                      ),
                                      style: TextStyle(
                                        color: _product.isOutOfStock
                                            ? c.danger
                                            : (_product.isLowStockOnly
                                                  ? c.warning
                                                  : c.textSecondary),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '· ${t("Inventory", "Imbentaryo")} ›',
                                      style: TextStyle(
                                        color: c.primaryStrong,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            Text(
                              t(
                                'Untracked product',
                                'Hindi binibilang ang stock',
                              ),
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const ValueKey('edit-product-button'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: _editProduct,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(t('Edit', 'Ayusin'), maxLines: 1),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const ValueKey('delete-or-archive-product'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: c.danger,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: _deleteOrArchiveProduct,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(t('Delete', 'Burahin'), maxLines: 1),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            t('Selling units & prices', 'Mga unit at presyo'),
            style: context.strongStyle.copyWith(fontSize: 15.5),
          ),
          gap,
          for (final unit in _product.allUnits)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 12),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: corners,
                  border: Border.all(color: context.colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            unit.isBase
                                ? '${unit.label} (1 pc)'
                                : '${unit.label} (${unit.piecesPerUnit} pcs)',
                            style: context.strongStyle.copyWith(fontSize: 15),
                          ),
                        ),
                        TextButton(
                          key: ValueKey('edit-price-${unit.label}'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () => _editPrice(unit),
                          child: Text(t('Edit price', 'Palitan')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      unit.isBase
                          ? pesos(unit.price)
                          : '${pesos(unit.price)} · ~${pesos((unit.price + unit.piecesPerUnit ~/ 2) ~/ unit.piecesPerUnit)} / ${t("pc", "piraso")}',
                      style: TextStyle(
                        color: context.colors.primaryStrong,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (unit.barcode != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.view_week_outlined,
                            size: 15,
                            color: c.textMuted,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              unit.barcode!,
                              style: context.captionStyle.copyWith(
                                color: c.textSecondary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: corners,
              border: Border.all(color: context.colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t('Add pack / bulk unit', 'Magdagdag ng pack / kahon'),
                  style: context.strongStyle.copyWith(fontSize: 15.5),
                ),
                gap,
                if (_error != null) ...[
                  Text(
                    _error!,
                    style: TextStyle(
                      color: context.colors.danger,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  gap,
                ],
                TextField(
                  key: const ValueKey('pack-label'),
                  controller: _label,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: t(
                      'Pack name (e.g. box, case)',
                      'Pangalan ng pack',
                    ),
                  ),
                ),
                gap,
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const ValueKey('pack-pieces'),
                        controller: _pieces,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: t('Qty / pack', 'Laman / pack'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        key: const ValueKey('pack-price'),
                        controller: _price,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: t('Price (₱)', 'Presyo (₱)'),
                        ),
                      ),
                    ),
                  ],
                ),
                Builder(
                  builder: (context) {
                    final pcs = parsePositiveWhole(_pieces.text);
                    final pr = parseCash(_price.text.trim());
                    if (pcs == null || pcs < 2 || pr == null || pr <= 0) {
                      return const SizedBox.shrink();
                    }
                    final perPc = (pr + pcs ~/ 2) ~/ pcs;
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        t(
                          'Equivalent: ~${pesos(perPc)} / pc (base piece: ${pesos(_product.price)})',
                          'Katumbas: ~${pesos(perPc)} / piraso (tingi: ${pesos(_product.price)})',
                        ),
                        style: TextStyle(
                          color: context.colors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  },
                ),
                gap,
                TextField(
                  key: const ValueKey('pack-barcode'),
                  controller: _barcode,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: t('Barcode (optional)', 'Barcode (opsyonal)'),
                    suffixIcon: IconButton(
                      key: const ValueKey('scan-pack-barcode'),
                      tooltip: t('Scan barcode', 'I-scan ang barcode'),
                      icon: const Icon(Icons.qr_code_scanner),
                      onPressed: _saving
                          ? null
                          : () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final scan = await widget.scanner.scan(context);
                              if (!mounted) return;
                              if (scan.status == ScanStatus.scanned &&
                                  (scan.code?.trim().isNotEmpty ?? false)) {
                                setState(
                                  () => _barcode.text = scan.code!.trim(),
                                );
                              } else if (scan.status ==
                                  ScanStatus.permissionDenied) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      t(
                                        'Camera permission denied. Type the barcode manually.',
                                        'Walang pahintulot sa camera. I-type na lang ang barcode.',
                                      ),
                                    ),
                                  ),
                                );
                              }
                            },
                    ),
                  ),
                ),
                gap,
                FilledButton(
                  key: const ValueKey('save-pack-unit'),
                  onPressed: _saving ? null : _addPackUnit,
                  child: Text(t('Add Pack Unit', 'Idagdag ang pack')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AddProductPage extends StatefulWidget {
  const AddProductPage(
    this.workspace, {
    super.key,
    this.scanner = const OfflineBarcodeScanner(),
    this.photoPicker,
  });
  final StoreWorkspace workspace;
  final BarcodeScanner scanner;
  final ProductPhotoPicker? photoPicker;

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  static const _kAddCategorySentinel = '__sari_add_new_category__';

  final _name = TextEditingController();
  final _price = TextEditingController();
  final _unitCost = TextEditingController();
  final _barcode = TextEditingController();
  final _openingStock = TextEditingController();
  final _threshold = TextEditingController();

  late final ProductPhotoPicker _photoPicker =
      widget.photoPicker ?? createDefaultProductPhotoPicker();

  List<String> _categories = List<String>.of(kDefaultProductCategories);
  String? _selectedCategory;
  bool _favorite = false;
  bool _tracked = false;
  String? _imageKey;
  Uint8List? _rawPhotoBytes;
  String? _error;
  bool _saving = false;
  bool _pickingPhoto = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories({String? selectAfterLoad}) async {
    try {
      final list = await widget.workspace.listProductCategories();
      if (!mounted) return;
      final names = list.map((c) => c.name).toList();
      setState(() {
        _categories = names;
        if (selectAfterLoad != null && names.contains(selectAfterLoad)) {
          _selectedCategory = selectAfterLoad;
        } else if (_selectedCategory != null &&
            !names.contains(_selectedCategory)) {
          _selectedCategory = null;
        }
      });
    } catch (_) {
      // Keep current list if loading fails.
    }
  }

  Future<void> _onCategorySelected(String? value) async {
    if (value == _kAddCategorySentinel) {
      // Wait one microtask/frame so the dropdown menu route finishes popping.
      await Future<void>.delayed(Duration.zero);
      if (!mounted) return;
      final created = await showQuickAddCategoryDialog(
        context,
        widget.workspace,
      );
      if (created != null && mounted) {
        await _loadCategories(selectAfterLoad: created);
      }
      return;
    }
    setState(() => _selectedCategory = value);
  }

  Future<void> _openCategoriesManager() async {
    if (_saving) return;
    await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => CategoriesPage(widget.workspace)),
    );
    if (mounted) await _loadCategories();
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _unitCost.dispose();
    _barcode.dispose();
    _openingStock.dispose();
    _threshold.dispose();
    super.dispose();
  }

  Future<void> _cropAndSaveRawBytes(Uint8List rawBytes) async {
    final croppedBytes = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute<Uint8List>(
        builder: (_) => ProductPhotoCropPage(imageBytes: rawBytes),
      ),
    );
    if (!mounted || croppedBytes == null) return;
    final savedKey = await _photoPicker.saveImageBytes(croppedBytes);
    if (!mounted) return;
    if (savedKey != null) {
      setState(() {
        _rawPhotoBytes = rawBytes;
        _imageKey = savedKey;
      });
    }
  }

  Future<void> _pickPhoto(PhotoSource source) async {
    if (_saving || _pickingPhoto) return;
    final t = Language.of(context);
    setState(() => _pickingPhoto = true);
    try {
      final rawBytes = await _photoPicker.pickImageBytes(source);
      if (!mounted) return;
      if (rawBytes != null) {
        await _cropAndSaveRawBytes(rawBytes);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'Could not load product photo. Check camera/gallery permissions.',
              'Hindi makuha ang larawan. Tingnan ang pahintulot sa camera/gallery.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  Future<void> _adjustPhoto() async {
    final raw = _rawPhotoBytes;
    if (_saving || _pickingPhoto || raw == null) return;
    setState(() => _pickingPhoto = true);
    try {
      await _cropAndSaveRawBytes(raw);
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  Future<void> _scanBarcode() async {
    if (_saving) return;
    final t = Language.of(context);
    final scan = await widget.scanner.scan(context);
    if (!mounted) return;
    if (scan.status == ScanStatus.scanned &&
        (scan.code?.trim().isNotEmpty ?? false)) {
      setState(() => _barcode.text = scan.code!.trim());
    } else if (scan.status == ScanStatus.permissionDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'Camera permission denied. Type the barcode manually.',
              'Walang pahintulot sa camera. I-type na lang ang barcode.',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final t = Language.of(context);
    final result = validateProductInput(
      name: _name.text,
      priceText: _price.text,
      unitCostText: _unitCost.text,
      tracked: _tracked,
      openingStockText: _openingStock.text,
      category: _selectedCategory ?? '',
      favorite: _favorite,
      imageKey: _imageKey,
      lowStockThresholdText: _threshold.text,
      barcode: _barcode.text,
    );
    if (result.error != null) {
      setState(() => _error = _validationMessage(t, result.error!));
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.workspace.addProduct(result.value!);
      if (mounted) Navigator.pop(context, true);
    } on ProductConflict catch (conflict) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = conflict == ProductConflict.duplicateBarcode
            ? t(
                'That barcode is already used by another product.',
                'Ginagamit na ng ibang paninda ang barcode na ito.',
              )
            : t(
                'A product with that name already exists.',
                'May paninda nang kapareho ng pangalan na ito.',
              );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = t(
          'Could not save product. Check storage and retry.',
          'Hindi na-save ang paninda. Subukang muli.',
        );
      });
    }
  }

  String _validationMessage(Language t, ProductValidationError err) =>
      switch (err) {
        ProductValidationError.blankName => t(
          'Enter a product name.',
          'Ilagay ang pangalan ng paninda.',
        ),
        ProductValidationError.invalidPrice => t(
          'Enter a valid selling price above ₱0.00.',
          'Maglagay ng tamang presyo na mas mataas sa ₱0.00.',
        ),
        ProductValidationError.invalidUnitCost => t(
          'Enter a valid unit cost above ₱0.00, or leave blank.',
          'Maglagay ng tamang puhunan na mas mataas sa ₱0.00, o iwang blangko.',
        ),
        ProductValidationError.missingOpeningStock => t(
          'Opening stock is required when stock tracking is on.',
          'Kailangan ang panimulang stock kapag binibilang ang stock.',
        ),
        ProductValidationError.invalidOpeningStock => t(
          'Opening stock must be a whole number (0 or more).',
          'Buong numero lang ang panimulang stock (0 pataas).',
        ),
        ProductValidationError.invalidThreshold => t(
          'Alert threshold must be a whole number (0 or more).',
          'Buong numero lang ang babala sa stock (0 pataas).',
        ),
      };

  bool get _hasUnsavedChanges =>
      _name.text.trim().isNotEmpty ||
      _price.text.trim().isNotEmpty ||
      _unitCost.text.trim().isNotEmpty ||
      _barcode.text.trim().isNotEmpty ||
      _openingStock.text.trim().isNotEmpty ||
      _threshold.text.trim().isNotEmpty ||
      _selectedCategory != null ||
      _imageKey != null ||
      _favorite ||
      _tracked;

  Future<void> _confirmExit() async {
    if (_saving) return;
    if (!_hasUnsavedChanges) {
      Navigator.pop(context);
      return;
    }
    final t = Language.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Discard new product?', 'Itapon ang bagong paninda?')),
        content: Text(
          t(
            'Your product details have not been saved.',
            'Hindi pa naka-save ang mga detalye ng paninda.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t('Keep editing', 'Ituloy')),
          ),
          FilledButton(
            style: dialogConfirmButtonStyle(dialog),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Discard', 'Itapon')),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final parsedPrice = parseCash(_price.text.trim());
    final parsedCost = parseCash(_unitCost.text.trim());
    final int? estProfit =
        (parsedPrice != null &&
            parsedPrice > 0 &&
            parsedCost != null &&
            parsedCost > 0)
        ? parsedPrice - parsedCost
        : null;
    final hasPhoto = isProductPhotoKey(_imageKey);

    return PopScope(
      canPop: !_saving && !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: DemoPage(
        title: t('Add Product', 'Magdagdag ng paninda'),
        activeTab: AppTab.products,
        showBottomNav: false,
        back: _saving ? null : _confirmExit,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.only(top: 4, bottom: 16),
                children: [
                  Text(
                    t(
                      'Only name and selling price are required.',
                      'Pangalan at presyo lang ang kailangan.',
                    ),
                    style: TextStyle(color: c.textSecondary, fontSize: 12.5),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const ValueKey('product-name'),
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: t('Product name', 'Pangalan ng paninda'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('product-price'),
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: t('Selling price (₱)', 'Presyo ng benta (₱)'),
                      hintText: '15.00',
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Product Photo Card
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: corners,
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Semantics(
                              button: hasPhoto && _rawPhotoBytes != null,
                              label: t('Product photo', 'Larawan ng paninda'),
                              child: GestureDetector(
                                onTap: hasPhoto && _rawPhotoBytes != null
                                    ? _adjustPhoto
                                    : null,
                                child: ProductAvatar(
                                  key: const ValueKey('product-photo-preview'),
                                  imageKey: _imageKey,
                                  radius: 24,
                                  iconSize: 26,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                t(
                                  'Product photo (optional)',
                                  'Larawan ng paninda (opsyonal)',
                                ),
                                style: context.strongStyle.copyWith(
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                key: const ValueKey('product-photo-camera'),
                                style: OutlinedButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  minimumSize: const Size(0, 42),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                onPressed: _saving || _pickingPhoto
                                    ? null
                                    : () => _pickPhoto(PhotoSource.camera),
                                icon: const Icon(
                                  Icons.camera_alt_outlined,
                                  size: 16,
                                ),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(t('Camera', 'Camera')),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                key: const ValueKey('product-photo-gallery'),
                                style: OutlinedButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  minimumSize: const Size(0, 42),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                onPressed: _saving || _pickingPhoto
                                    ? null
                                    : () => _pickPhoto(PhotoSource.gallery),
                                icon: const Icon(
                                  Icons.photo_library_outlined,
                                  size: 16,
                                ),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(t('Gallery', 'Gallery')),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (hasPhoto) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              if (_rawPhotoBytes != null)
                                Expanded(
                                  child: OutlinedButton.icon(
                                    key: const ValueKey('product-photo-adjust'),
                                    style: OutlinedButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                      minimumSize: const Size(0, 40),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                    ),
                                    onPressed: _saving || _pickingPhoto
                                        ? null
                                        : _adjustPhoto,
                                    icon: const Icon(Icons.crop, size: 16),
                                    label: Text(t('Adjust', 'Ayusin')),
                                  ),
                                ),
                              if (_rawPhotoBytes != null)
                                const SizedBox(width: 8),
                              Expanded(
                                child: TextButton.icon(
                                  key: const ValueKey('product-photo-remove'),
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    minimumSize: const Size(0, 40),
                                    foregroundColor: c.danger,
                                  ),
                                  onPressed: _saving
                                      ? null
                                      : () => setState(() {
                                          _imageKey = null;
                                          _rawPhotoBytes = null;
                                        }),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 16,
                                  ),
                                  label: Text(t('Remove', 'Alisin')),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('product-unit-cost'),
                    controller: _unitCost,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: t(
                        'Unit cost (₱, optional)',
                        'Puhunan bawat piraso (₱, opsyonal)',
                      ),
                      hintText: '12.00',
                      helperText: estProfit != null
                          ? t(
                              'Est. profit: ${signedPesos(estProfit)} / pc',
                              'Tantyang tubo: ${signedPesos(estProfit)} / piraso',
                            )
                          : null,
                      helperStyle: TextStyle(
                        color: estProfit != null && estProfit >= 0
                            ? c.success
                            : c.danger,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: t(
                              'Category (optional)',
                              'Kategorya (opsyonal)',
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String?>(
                              key: const ValueKey('product-category'),
                              isExpanded: true,
                              isDense: true,
                              hint: Text(
                                t('Choose Category', 'Pumili ng kategorya'),
                                style: TextStyle(color: c.textSecondary),
                              ),
                              value: _categories.contains(_selectedCategory)
                                  ? _selectedCategory
                                  : null,
                              items: [
                                DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text(
                                    t('Choose Category', 'Pumili ng kategorya'),
                                    style: TextStyle(color: c.textSecondary),
                                  ),
                                ),
                                for (final cat in _categories)
                                  DropdownMenuItem<String?>(
                                    value: cat,
                                    child: Text(
                                      cat,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                DropdownMenuItem<String?>(
                                  key: const ValueKey(
                                    'dropdown-add-new-category',
                                  ),
                                  value: _kAddCategorySentinel,
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.add_circle_outline,
                                        size: 18,
                                        color: c.primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          t(
                                            'Add new category...',
                                            'Magdagdag ng kategorya...',
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: c.primaryStrong,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              onChanged: _saving ? null : _onCategorySelected,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        key: const ValueKey('manage-categories-button'),
                        tooltip: t('Manage categories', 'Ayusin ang kategorya'),
                        onPressed: _saving ? null : _openCategoriesManager,
                        icon: Icon(Icons.tune, color: c.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('product-barcode'),
                    controller: _barcode,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: t('Barcode (optional)', 'Barcode (opsyonal)'),
                      suffixIcon: IconButton(
                        key: const ValueKey('scan-product-barcode'),
                        tooltip: t('Scan barcode', 'I-scan ang barcode'),
                        icon: Icon(Icons.qr_code_scanner, color: c.primary),
                        onPressed: _saving ? null : _scanBarcode,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    t('Icon (optional)', 'Icon (opsyonal)'),
                    style: context.strongStyle.copyWith(fontSize: 15),
                  ),
                  gap,
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final key in productIcons)
                        ChoiceChip(
                          key: ValueKey('icon-$key'),
                          showCheckmark: false,
                          avatar: Icon(
                            productVisual(key).icon,
                            size: 18,
                            color: _imageKey == key
                                ? c.primaryStrong
                                : c.textSecondary,
                          ),
                          side: BorderSide(
                            color: _imageKey == key ? c.primary : c.border,
                            width: _imageKey == key ? 1.5 : 1,
                          ),
                          label: Text(
                            productIconLabel(key, t.call),
                            style: TextStyle(
                              fontWeight: _imageKey == key
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: _imageKey == key
                                  ? c.primaryStrong
                                  : c.textPrimary,
                            ),
                          ),
                          selected: _imageKey == key,
                          onSelected: (selected) =>
                              setState(() => _imageKey = selected ? key : null),
                        ),
                    ],
                  ),
                  gap,
                  SwitchListTile(
                    key: const ValueKey('product-favorite'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(t('Favorite item', 'Paboritong paninda')),
                    value: _favorite,
                    onChanged: (v) => setState(() => _favorite = v),
                  ),
                  SwitchListTile(
                    key: const ValueKey('product-tracked'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(t('Track stock', 'Bilangin ang stock')),
                    subtitle: Text(
                      t(
                        'Requires an opening piece count.',
                        'Kailangan ng panimulang bilang ng piraso.',
                      ),
                    ),
                    value: _tracked,
                    onChanged: (v) => setState(() => _tracked = v),
                  ),
                  if (_tracked) ...[
                    gap,
                    TextField(
                      key: const ValueKey('product-opening-stock'),
                      controller: _openingStock,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: t(
                          'Opening stock (pieces)',
                          'Panimulang stock (piraso)',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const ValueKey('product-threshold'),
                      controller: _threshold,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: t(
                          'Low-stock alert below (optional)',
                          'Babala kapag mas mababa sa (opsyonal)',
                        ),
                      ),
                    ),
                    if (_unitCost.text.trim().isEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        t(
                          'Tip: Add a unit cost above to include this stock in known inventory value.',
                          'Tip: Maglagay ng puhunan sa itaas para maisama sa alam na halaga ng stock.',
                        ),
                        style: TextStyle(color: c.textSecondary, fontSize: 12),
                      ),
                    ],
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: c.dangerSoft,
                        borderRadius: controlCorners,
                      ),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: c.danger,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    gap,
                  ],
                  SafeArea(
                    top: false,
                    child: FilledButton(
                      key: const ValueKey('save-product'),
                      onPressed: _saving ? null : _save,
                      child: Text(t('Save Product', 'I-save ang paninda')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
