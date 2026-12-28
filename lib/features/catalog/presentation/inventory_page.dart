import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../application/store_workspace.dart';
import '../domain/product.dart';
import '../domain/product_category.dart';
import 'categories_page.dart';
import 'product_icons.dart';
import 'receive_stock_page.dart';
import 'stock_adjustment_page.dart';

enum InventoryFilter { all, attention, lowOnly, outOfStock, missingCost }

/// Dedicated Inventory screen handling all stock operations:
/// stock levels, total inventory value, low/out-of-stock alerts,
/// Receive Stock (purchases), and Adjust Stock / Record Loss.
class InventoryPage extends StatefulWidget {
  const InventoryPage(
    this.workspace, {
    super.key,
    this.initialFilter = InventoryFilter.all,
  });

  final StoreWorkspace workspace;
  final InventoryFilter initialFilter;

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  late InventoryFilter _filter = widget.initialFilter;
  final TextEditingController _search = TextEditingController();
  late Future<
    ({List<StoreProduct> products, Map<String, String> categoryColors})
  >
  _dataFuture = _loadData();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<({List<StoreProduct> products, Map<String, String> categoryColors})>
  _loadData() async {
    final products = await widget.workspace.listProducts();
    final categories = await widget.workspace.listProductCategories();
    return (
      products: products,
      categoryColors: {
        for (final cat in categories)
          normalizeCategoryName(cat.name).toLowerCase(): cat.colorKey,
      },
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
    final c = context.colors;

    return DemoPage(
      title: t('Inventory', 'Imbentaryo'),
      showBottomNav: false,
      back: () => Navigator.maybePop(context),
      child: FutureBuilder<({List<StoreProduct> products, Map<String, String> categoryColors})>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: ListView(
                shrinkWrap: true,
                children: [
                  Text(
                    t(
                      'Cannot load inventory. Check device storage and retry.',
                      'Hindi mabuksan ang imbentaryo. Subukang muli.',
                    ),
                  ),
                  gap,
                  FilledButton(
                    onPressed: _reload,
                    child: Text(t('Retry', 'Subukang muli')),
                  ),
                ],
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const SariLoadingView();
          }
          final data = snapshot.data;
          final all = data?.products ?? const [];
          final categoryColors = data?.categoryColors ?? const {};
          final tracked = all.where((p) => p.tracked).toList();
          final untrackedCount = all.length - tracked.length;
          final outOfStockList = tracked.where((p) => p.isOutOfStock).toList();
          final lowOnlyList = tracked.where((p) => p.isLowStockOnly).toList();
          final attentionList = tracked
              .where((p) => p.needsInventoryAttention)
              .toList();
          final missingCostList = tracked
              .where((p) => p.hasMissingCost)
              .toList();
          final totalKnownValue = tracked.fold<int>(
            0,
            (sum, p) => sum + (p.inventoryValue ?? 0),
          );

          final baseVisible = switch (_filter) {
            InventoryFilter.all => tracked,
            InventoryFilter.attention => attentionList,
            InventoryFilter.lowOnly => lowOnlyList,
            InventoryFilter.outOfStock => outOfStockList,
            InventoryFilter.missingCost => missingCostList,
          };
          final query = _search.text.trim().toLowerCase();
          final visible = query.isEmpty
              ? baseVisible
              : baseVisible
                    .where(
                      (p) =>
                          p.name.toLowerCase().contains(query) ||
                          (p.category?.toLowerCase().contains(query) ??
                              false) ||
                          (p.barcode?.toLowerCase().contains(query) ?? false),
                    )
                    .toList();

          final showSubFilters =
              lowOnlyList.isNotEmpty ||
              outOfStockList.isNotEmpty ||
              missingCostList.isNotEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: corners,
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _InventoryStat(
                        key: const ValueKey('inventory-stat-low'),
                        label: t('Low stock', 'Mababa'),
                        value: '${lowOnlyList.length}',
                        valueColor: lowOnlyList.isNotEmpty
                            ? c.warning
                            : c.textPrimary,
                      ),
                    ),
                    Container(width: 1, height: 28, color: c.border),
                    Expanded(
                      child: _InventoryStat(
                        key: const ValueKey('inventory-stat-out'),
                        label: t('Out of stock', 'Ubos na'),
                        value: '${outOfStockList.length}',
                        valueColor: outOfStockList.isNotEmpty
                            ? c.danger
                            : c.textPrimary,
                      ),
                    ),
                    Container(width: 1, height: 28, color: c.border),
                    Expanded(
                      flex: 2,
                      child: _InventoryStat(
                        key: const ValueKey('inventory-stat-known-value'),
                        label: t('Known value', 'Alam na halaga'),
                        value: pesos(totalKnownValue),
                        valueColor: c.primaryStrong,
                      ),
                    ),
                  ],
                ),
              ),
              if (missingCostList.isNotEmpty) ...[
                const SizedBox(height: 8),
                Material(
                  color: c.warningSoft,
                  borderRadius: controlCorners,
                  child: InkWell(
                    key: const ValueKey('inventory-missing-cost-banner'),
                    borderRadius: controlCorners,
                    onTap: () => setState(
                      () => _filter = _filter == InventoryFilter.missingCost
                          ? InventoryFilter.all
                          : InventoryFilter.missingCost,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 17,
                            color: c.warning,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              t(
                                '${missingCostList.length} in-stock ${missingCostList.length == 1 ? 'item is' : 'items are'} missing cost and excluded from known value.',
                                '${missingCostList.length} panindang may stock ang walang puhunan at hindi kasama sa alam na halaga.',
                              ),
                              style: TextStyle(
                                color: c.warning,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Icon(
                            _filter == InventoryFilter.missingCost
                                ? Icons.close
                                : Icons.chevron_right,
                            size: 18,
                            color: c.warning,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              if (tracked.length > 3 || _search.text.isNotEmpty) ...[
                TextField(
                  key: const ValueKey('inventory-search'),
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search),
                    hintText: t(
                      'Search inventory...',
                      'Maghanap sa imbentaryo...',
                    ),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: t('Clear search', 'Burahin'),
                            onPressed: () {
                              _search.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _InventoryToolbarButton(
                      key: const ValueKey('inventory-filter-all'),
                      label: '${t("All", "Lahat")} (${tracked.length})',
                      selected: _filter == InventoryFilter.all,
                      onTap: () =>
                          setState(() => _filter = InventoryFilter.all),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 4,
                    child: _InventoryToolbarButton(
                      key: const ValueKey('inventory-filter-low-stock'),
                      label:
                          '${t("Low / Out", "Kulang")} (${attentionList.length})',
                      selected: _filter == InventoryFilter.attention,
                      dangerAccent: attentionList.isNotEmpty,
                      onTap: () =>
                          setState(() => _filter = InventoryFilter.attention),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 5,
                    child: _InventoryToolbarButton(
                      key: const ValueKey('receive-stock-button'),
                      icon: Icons.local_shipping_outlined,
                      label: t('Receive Stock', 'Mag-restock'),
                      selected: false,
                      accent: true,
                      onTap: () async {
                        final saved = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute<bool>(
                            builder: (_) => ReceiveStockPage(widget.workspace),
                          ),
                        );
                        if (saved == true && mounted) _reload();
                      },
                    ),
                  ),
                ],
              ),
              if (showSubFilters) ...[
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      if (lowOnlyList.isNotEmpty) ...[
                        ChoiceChip(
                          key: const ValueKey('inventory-filter-low-only'),
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            '${t("Low stock", "Mababa")} (${lowOnlyList.length})',
                          ),
                          selected: _filter == InventoryFilter.lowOnly,
                          onSelected: (selected) => setState(
                            () => _filter = selected
                                ? InventoryFilter.lowOnly
                                : InventoryFilter.all,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      if (outOfStockList.isNotEmpty) ...[
                        ChoiceChip(
                          key: const ValueKey('inventory-filter-out-only'),
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            '${t("Out of stock", "Ubos na")} (${outOfStockList.length})',
                          ),
                          selected: _filter == InventoryFilter.outOfStock,
                          onSelected: (selected) => setState(
                            () => _filter = selected
                                ? InventoryFilter.outOfStock
                                : InventoryFilter.all,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      if (missingCostList.isNotEmpty)
                        ChoiceChip(
                          key: const ValueKey('inventory-filter-missing-cost'),
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            '${t("Missing cost", "Walang puhunan")} (${missingCostList.length})',
                          ),
                          selected: _filter == InventoryFilter.missingCost,
                          onSelected: (selected) => setState(
                            () => _filter = selected
                                ? InventoryFilter.missingCost
                                : InventoryFilter.all,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Expanded(
                child: visible.isEmpty
                    ? SariEmptyState(
                        icon: _filter == InventoryFilter.all
                            ? Icons.warehouse_outlined
                            : Icons.check_circle_outline_rounded,
                        title: switch (_filter) {
                          InventoryFilter.all => t(
                            'No stock-tracked products yet. Enable stock tracking in Products to manage inventory here.',
                            'Wala pang panindang may stock tracking. I-on ito sa Products.',
                          ),
                          InventoryFilter.attention => t(
                            'No low or out-of-stock items right now.',
                            'Walang kulang o ubos na stock ngayon.',
                          ),
                          InventoryFilter.lowOnly => t(
                            'No low-stock items right now.',
                            'Walang mababang stock ngayon.',
                          ),
                          InventoryFilter.outOfStock => t(
                            'No out-of-stock items right now.',
                            'Walang ubos na stock ngayon.',
                          ),
                          InventoryFilter.missingCost => t(
                            'All in-stock items have known costs.',
                            'Lahat ng may stock ay may alam na puhunan.',
                          ),
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount:
                            visible.length + (untrackedCount > 0 ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          if (index == visible.length) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                t(
                                  '$untrackedCount untracked ${untrackedCount == 1 ? 'product is' : 'products are'} managed in Products without stock counts.',
                                  '$untrackedCount paninda ang hindi binibilang ang stock (nasa Products).',
                                ),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: c.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          }
                          final prod = visible[index];
                          final catColor = prod.category == null
                              ? null
                              : resolveCategoryColorKey(
                                  prod.category!,
                                  customColors: categoryColors,
                                );
                          return _InventoryCard(
                            prod,
                            categoryColorKey: catColor,
                            onTap: () async {
                              final adjusted = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute<bool>(
                                  builder: (_) => StockAdjustmentPage(
                                    widget.workspace,
                                    prod,
                                  ),
                                ),
                              );
                              if (adjusted == true && mounted) _reload();
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InventoryStat extends StatelessWidget {
  const _InventoryStat({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                color: c.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? c.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InventoryToolbarButton extends StatelessWidget {
  const _InventoryToolbarButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.accent = false,
    this.dangerAccent = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool accent;
  final bool dangerAccent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final scheme = Theme.of(context).colorScheme;
    final bg = selected
        ? (dangerAccent ? c.danger : c.primary)
        : (accent ? c.primarySoft : c.surface);
    final fg = selected
        ? (dangerAccent ? scheme.onError : c.onPrimary)
        : (accent
              ? c.primaryStrong
              : (dangerAccent ? c.danger : c.textPrimary));
    final borderColor = selected
        ? (dangerAccent ? c.danger : c.primary)
        : (accent
              ? c.primary.withValues(alpha: 0.35)
              : (dangerAccent ? c.danger.withValues(alpha: 0.4) : c.border));

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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

class _InventoryCard extends StatelessWidget {
  const _InventoryCard(
    this.product, {
    required this.onTap,
    this.categoryColorKey,
  });

  final StoreProduct product;
  final VoidCallback onTap;
  final String? categoryColorKey;

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final available = product.available ?? 0;
    final isNegative = available < 0;
    final isZero = available == 0;
    final isOutOrNegative = product.isOutOfStock;
    final isLowOnly = product.isLowStockOnly;
    final missingCost = product.hasMissingCost;
    final borderColor = isOutOrNegative
        ? c.danger
        : (isLowOnly ? c.warning : c.border);
    final pillBg = isOutOrNegative
        ? c.dangerSoft
        : (isLowOnly ? c.warningSoft : c.elevatedSurface);
    final pillFg = isOutOrNegative
        ? c.danger
        : (isLowOnly ? c.warning : c.textPrimary);

    return Material(
      color: c.surface,
      borderRadius: corners,
      child: InkWell(
        key: ValueKey('inventory-card-${product.name}'),
        borderRadius: corners,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: corners,
            border: Border.all(
              color: borderColor,
              width: (isOutOrNegative || isLowOnly) ? 2 : 1,
            ),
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
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.strongStyle.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (isNegative)
                          Container(
                            key: ValueKey(
                              'inventory-badge-shortage-${product.name}',
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: c.dangerSoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              t('Shortage', 'Kulang (negatibo)'),
                              style: TextStyle(
                                color: c.danger,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                        else if (isZero)
                          Container(
                            key: ValueKey(
                              'inventory-badge-out-${product.name}',
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: c.dangerSoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              t('Out of stock', 'Ubos na'),
                              style: TextStyle(
                                color: c.danger,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                        else if (isLowOnly)
                          Container(
                            key: ValueKey(
                              'inventory-badge-low-${product.name}',
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: c.warningSoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${t("Low stock", "Mababa")} (< ${product.lowStockThreshold})',
                              style: TextStyle(
                                color: c.warning,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (missingCost)
                          Container(
                            key: ValueKey(
                              'inventory-badge-missing-cost-${product.name}',
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: c.warningSoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              t('Missing cost', 'Walang puhunan'),
                              style: TextStyle(
                                color: c.warning,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (product.category != null)
                          CategoryBadge(
                            name: product.category!,
                            colorKey:
                                categoryColorKey ??
                                resolveCategoryColorKey(product.category!),
                          ),
                        if (!missingCost && product.movingAverageCost != null)
                          Text(
                            '${t("Avg", "Puhunan")} ${pesos(product.movingAverageCost!)}',
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$available ${t("pcs", "piraso")}',
                      style: TextStyle(
                        color: pillFg,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    t('Adjust ›', 'Ayusin ›'),
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
