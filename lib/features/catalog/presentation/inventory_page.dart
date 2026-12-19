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

enum InventoryFilter { all, attention }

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
  late Future<
    ({List<StoreProduct> products, Map<String, String> categoryColors})
  >
  _dataFuture = _loadData();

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
      child:
          FutureBuilder<
            ({List<StoreProduct> products, Map<String, String> categoryColors})
          >(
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
                return const Center(child: CircularProgressIndicator());
              }
              final data = snapshot.data;
              final all = data?.products ?? const [];
              final categoryColors = data?.categoryColors ?? const {};
              final tracked = all.where((p) => p.tracked).toList();
              final untrackedCount = all.length - tracked.length;
              final attentionList = tracked
                  .where((p) => p.needsInventoryAttention)
                  .toList();
              final totalValue = tracked.fold<int>(
                0,
                (sum, p) => sum + (p.inventoryValue ?? 0),
              );

              final visible = _filter == InventoryFilter.attention
                  ? attentionList
                  : tracked;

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
                            label: t('Tracked', 'Binibilang'),
                            value: '${tracked.length}',
                          ),
                        ),
                        Container(width: 1, height: 28, color: c.border),
                        Expanded(
                          child: _InventoryStat(
                            label: t('Low / Out', 'Kulang'),
                            value: '${attentionList.length}',
                            valueColor: attentionList.isNotEmpty
                                ? c.danger
                                : c.textPrimary,
                          ),
                        ),
                        Container(width: 1, height: 28, color: c.border),
                        Expanded(
                          flex: 2,
                          child: _InventoryStat(
                            label: t('Stock value', 'Halaga ng stock'),
                            value: pesos(totalValue),
                            valueColor: c.primaryStrong,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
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
                          onTap: () => setState(
                            () => _filter = InventoryFilter.attention,
                          ),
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
                                builder: (_) =>
                                    ReceiveStockPage(widget.workspace),
                              ),
                            );
                            if (saved == true && mounted) _reload();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: visible.isEmpty
                        ? SariEmptyState(
                            icon: _filter == InventoryFilter.attention
                                ? Icons.check_circle_outline_rounded
                                : Icons.warehouse_outlined,
                            title: _filter == InventoryFilter.attention
                                ? t(
                                    'No low or out-of-stock items right now.',
                                    'Walang kulang o ubos na stock ngayon.',
                                  )
                                : t(
                                    'No stock-tracked products yet. Enable stock tracking in Products to manage inventory here.',
                                    'Wala pang panindang may stock tracking. I-on ito sa Products.',
                                  ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount:
                                visible.length + (untrackedCount > 0 ? 1 : 0),
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              if (index == visible.length) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: c.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = selected
        ? (dangerAccent ? c.danger : c.primary)
        : (accent ? c.primarySoft : c.surface);
    final fg = selected
        ? (dangerAccent
              ? (isDark ? const Color(0xFF450A0A) : Colors.white)
              : c.onPrimary)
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
          constraints: const BoxConstraints(minHeight: 44),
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
    final isOutOrNegative = available <= 0;
    final isLow = product.isLowStock;
    final borderColor = isOutOrNegative
        ? c.danger
        : (isLow ? c.warning : c.border);
    final pillBg = isOutOrNegative
        ? c.dangerSoft
        : (isLow ? c.warningSoft : c.elevatedSurface);
    final pillFg = isOutOrNegative
        ? c.danger
        : (isLow ? c.warning : c.textPrimary);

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
              width: (isOutOrNegative || isLow) ? 2 : 1,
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
                        if (isLow)
                          Container(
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
                        if (product.category != null)
                          CategoryBadge(
                            name: product.category!,
                            colorKey:
                                categoryColorKey ??
                                resolveCategoryColorKey(product.category!),
                          ),
                        if (product.movingAverageCost != null)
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
