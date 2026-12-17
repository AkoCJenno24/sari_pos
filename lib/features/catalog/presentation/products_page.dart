import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../application/barcode_scanner.dart';
import '../application/product_photo_picker.dart';
import '../application/store_workspace.dart';
import '../domain/inventory_cost.dart';
import '../domain/product.dart';
import 'product_icons.dart';
import 'receive_stock_page.dart';
import 'stock_adjustment_page.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage(
    this.workspace, {
    super.key,
    this.initialLowStockOnly = false,
    this.scanner = const OfflineBarcodeScanner(),
    this.photoPicker,
  });

  final StoreWorkspace workspace;
  final bool initialLowStockOnly;
  final BarcodeScanner scanner;
  final ProductPhotoPicker? photoPicker;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  late bool _lowStockOnly = widget.initialLowStockOnly;
  bool _gridView = false;
  late Future<List<StoreProduct>> _products = widget.workspace.listProducts();

  void _reload() {
    setState(() {
      _products = widget.workspace.listProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Products', 'Paninda'),
      activeTab: AppTab.products,
      back: () => Navigator.maybePop(context),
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
      child: FutureBuilder<List<StoreProduct>>(
        future: _products,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: ListView(
                shrinkWrap: true,
                children: [
                  Text(
                    t(
                      'Cannot load products. Check device storage and retry.',
                      'Hindi mabuksan ang mga paninda. Subukang muli.',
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
          final all = snapshot.data ?? const [];
          final lowCount = all.where((p) => p.isLowStock).length;
          final visible = _lowStockOnly
              ? all.where((p) => p.isLowStock).toList()
              : all;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _ProductToolbarButton(
                      key: const ValueKey('filter-all-products'),
                      label: '${t("All", "Lahat")} (${all.length})',
                      selected: !_lowStockOnly,
                      onTap: () => setState(() => _lowStockOnly = false),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 4,
                    child: _ProductToolbarButton(
                      key: const ValueKey('filter-low-stock'),
                      label: '${t("Low stock", "Mababa")} ($lowCount)',
                      selected: _lowStockOnly,
                      onTap: () => setState(() => _lowStockOnly = true),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 5,
                    child: _ProductToolbarButton(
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
              const SizedBox(height: 8),
              Row(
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
                  const Spacer(),
                  _ViewModeToggle(
                    gridView: _gridView,
                    onChanged: (grid) => setState(() => _gridView = grid),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: visible.isEmpty
                    ? Center(
                        child: Text(
                          _lowStockOnly
                              ? t(
                                  'No low-stock products right now.',
                                  'Walang panindang mababa ang stock ngayon.',
                                )
                              : t(
                                  'No products yet. Tap + to add your first item.',
                                  'Wala pang paninda. Pindutin ang + para magdagdag.',
                                ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : _gridView
                    ? GridView.builder(
                        padding: const EdgeInsets.only(bottom: 72),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              mainAxisExtent: 186,
                            ),
                        itemCount: visible.length,
                        itemBuilder: (context, index) => _ProductGridCard(
                          visible[index],
                          onTap: () async {
                            final changed = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute<bool>(
                                builder: (_) => ProductUnitsPage(
                                  widget.workspace,
                                  visible[index],
                                  scanner: widget.scanner,
                                ),
                              ),
                            );
                            if (changed == true && mounted) _reload();
                          },
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 72),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) => _ProductCard(
                          visible[index],
                          onTap: () async {
                            final changed = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute<bool>(
                                builder: (_) => ProductUnitsPage(
                                  widget.workspace,
                                  visible[index],
                                  scanner: widget.scanner,
                                ),
                              ),
                            );
                            if (changed == true && mounted) _reload();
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
    this.accent = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bg = selected ? c.primary : (accent ? c.primarySoft : c.surface);
    final fg = selected
        ? c.onPrimary
        : (accent ? c.primaryStrong : c.textPrimary);
    final borderColor = selected
        ? c.primary
        : (accent ? c.primary.withValues(alpha: 0.35) : c.border);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 8),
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
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Icon(
              icon,
              size: 18,
              color: selected ? c.primary : c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductGridCard extends StatelessWidget {
  const _ProductGridCard(this.product, {required this.onTap});
  final StoreProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    return Material(
      color: c.surface,
      borderRadius: corners,
      child: InkWell(
        key: ValueKey('product-card-${product.name}'),
        borderRadius: corners,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: corners,
            border: Border.all(
              color: product.isLowStock ? c.warning : c.border,
              width: product.isLowStock ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductAvatar(
                    imageKey: product.imageKey,
                    radius: 22,
                    iconSize: 24,
                  ),
                  const Spacer(),
                  if (product.favorite)
                    Icon(Icons.star, color: c.warning, size: 18),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.strongStyle.copyWith(fontSize: 14.5),
                  ),
                ),
              ),
              const SizedBox(height: 4),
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
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: product.isLowStock ? c.warningSoft : c.elevatedSurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  product.tracked
                      ? '${product.available ?? 0} ${t("pcs", "piraso")}'
                      : t('Untracked', 'Hindi binibilang'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: product.isLowStock ? c.warning : c.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard(this.product, {required this.onTap});
  final StoreProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    return Material(
      color: c.surface,
      borderRadius: corners,
      child: InkWell(
        key: ValueKey('product-card-${product.name}'),
        borderRadius: corners,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: corners,
            border: Border.all(
              color: product.isLowStock ? c.warning : c.border,
              width: product.isLowStock ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              ProductAvatar(
                imageKey: product.imageKey,
                radius: 24,
                iconSize: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(product.name, style: context.strongStyle),
                        ),
                        if (product.favorite)
                          Icon(Icons.star, color: c.warning, size: 20),
                      ],
                    ),
                    Text(
                      pesos(product.price),
                      style: TextStyle(
                        color: c.primaryStrong,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          product.tracked
                              ? '${product.available ?? 0} ${t("pcs", "piraso")}'
                              : t('Untracked', 'Hindi binibilang'),
                          style: TextStyle(
                            color: product.isLowStock
                                ? c.warning
                                : c.textPrimary,
                            fontWeight: product.isLowStock
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        if (product.movingAverageCost != null)
                          Text(
                            '· ${t("Avg", "Puhunan")} ${pesos(product.movingAverageCost!)}',
                            style: TextStyle(color: c.textSecondary),
                          ),
                        if (product.category != null)
                          Text(
                            '· ${product.category!}',
                            style: TextStyle(color: c.textSecondary),
                          ),
                        if (product.barcode != null)
                          Text(
                            '· ${product.barcode!}',
                            style: TextStyle(color: c.textSecondary),
                          ),
                      ],
                    ),
                    if (product.hasPackUnits)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          product.packUnits
                              .map(
                                (u) =>
                                    '${u.label} (${u.piecesPerUnit} pcs) ${pesos(u.price)}',
                              )
                              .join(' · '),
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    if (product.isLowStock)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: c.warningSoft,
                            borderRadius: corners,
                          ),
                          child: Text(
                            '${t("Low stock", "Mababa ang stock")} (< ${product.lowStockThreshold})',
                            style: TextStyle(
                              color: c.warning,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: c.textSecondary),
            ],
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
  });
  final StoreWorkspace workspace;
  final StoreProduct initialProduct;
  final BarcodeScanner scanner;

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
            content: Column(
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
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (dialogError != null) ...[
                  gap,
                  Text(dialogError!, style: const TextStyle(color: error)),
                ],
              ],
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

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: _product.name,
      activeTab: AppTab.products,
      showBottomNav: false,
      back: () => Navigator.pop(context, _changed),
      child: ListView(
        children: [
          Text(
            _product.tracked
                ? '${t("On hand", "Stock")}: ${_product.available ?? 0} ${t("pcs", "piraso")}'
                      '${_product.movingAverageCost != null ? ' · ${t("Avg cost", "Average na puhunan")}: ${pesos(_product.movingAverageCost!)}/pc' : ''}'
                : t('Untracked stock', 'Hindi binibilang ang stock'),
            style: strong,
          ),
          if (_product.tracked) ...[
            gap,
            OutlinedButton.icon(
              key: const ValueKey('adjust-stock-button'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () async {
                final adjusted = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute<bool>(
                    builder: (_) =>
                        StockAdjustmentPage(widget.workspace, _product),
                  ),
                );
                if (adjusted == true && mounted) {
                  _changed = true;
                  await _refreshProduct();
                }
              },
              icon: const Icon(Icons.tune),
              label: Text(
                t('Adjust Stock / Record Loss', 'Ayusin ang stock / Lugi'),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            t('Selling units & prices', 'Mga unit at presyo'),
            style: strong,
          ),
          gap,
          for (final unit in _product.allUnits)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.all(12),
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
                          Text(
                            unit.isBase
                                ? '${unit.label} (1 pc)'
                                : '${unit.label} (${unit.piecesPerUnit} pcs)',
                            style: context.strongStyle,
                          ),
                          Text(
                            pesos(unit.price),
                            style: TextStyle(
                              color: context.colors.primaryStrong,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (unit.barcode != null) Text(unit.barcode!),
                        ],
                      ),
                    ),
                    TextButton(
                      key: ValueKey('edit-price-${unit.label}'),
                      onPressed: () => _editPrice(unit),
                      child: Text(t('Edit price', 'Palitan')),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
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
                  t('Add pack unit (Tingi)', 'Magdagdag ng pack unit'),
                  style: context.strongStyle,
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
                    border: const OutlineInputBorder(),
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
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: t('Pieces / pack', 'Piraso / pack'),
                          border: const OutlineInputBorder(),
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
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: t('Pack price (₱)', 'Presyo (₱)'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                gap,
                TextField(
                  key: const ValueKey('pack-barcode'),
                  controller: _barcode,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: t('Barcode (optional)', 'Barcode (opsyonal)'),
                    border: const OutlineInputBorder(),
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
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _unitCost = TextEditingController();
  final _category = TextEditingController();
  final _barcode = TextEditingController();
  final _openingStock = TextEditingController();
  final _threshold = TextEditingController();

  late final ProductPhotoPicker _photoPicker =
      widget.photoPicker ?? createDefaultProductPhotoPicker();

  bool _favorite = false;
  bool _tracked = false;
  String? _imageKey;
  String? _error;
  bool _saving = false;
  bool _pickingPhoto = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _unitCost.dispose();
    _category.dispose();
    _barcode.dispose();
    _openingStock.dispose();
    _threshold.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(PhotoSource source) async {
    if (_saving || _pickingPhoto) return;
    final t = Language.of(context);
    setState(() => _pickingPhoto = true);
    try {
      final savedKey = await _photoPicker.pickAndSave(source);
      if (!mounted) return;
      if (savedKey != null) {
        setState(() => _imageKey = savedKey);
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
      category: _category.text,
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

    return DemoPage(
      title: t('Add Product', 'Magdagdag ng paninda'),
      activeTab: AppTab.products,
      showBottomNav: false,
      back: _saving ? null : () => Navigator.maybePop(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              children: [
                Text(
                  t(
                    'Only name and selling price are required. Photo, cost, and barcode are optional.',
                    'Pangalan at presyo lang ang kailangan. Opsyonal ang larawan, puhunan, at barcode.',
                  ),
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 12),
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.dangerSoft,
                      borderRadius: corners,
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
                // Product Photo Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: corners,
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    children: [
                      ProductAvatar(
                        key: const ValueKey('product-photo-preview'),
                        imageKey: _imageKey,
                        radius: 32,
                        iconSize: 34,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t(
                                'Product photo (optional)',
                                'Larawan ng paninda (opsyonal)',
                              ),
                              style: context.strongStyle.copyWith(fontSize: 14),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                OutlinedButton.icon(
                                  key: const ValueKey('product-photo-camera'),
                                  style: OutlinedButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed: _saving || _pickingPhoto
                                      ? null
                                      : () => _pickPhoto(PhotoSource.camera),
                                  icon: const Icon(
                                    Icons.camera_alt_outlined,
                                    size: 16,
                                  ),
                                  label: Text(t('Camera', 'Camera')),
                                ),
                                OutlinedButton.icon(
                                  key: const ValueKey('product-photo-gallery'),
                                  style: OutlinedButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed: _saving || _pickingPhoto
                                      ? null
                                      : () => _pickPhoto(PhotoSource.gallery),
                                  icon: const Icon(
                                    Icons.photo_library_outlined,
                                    size: 16,
                                  ),
                                  label: Text(t('Gallery', 'Gallery')),
                                ),
                                if (hasPhoto)
                                  TextButton.icon(
                                    key: const ValueKey('product-photo-remove'),
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                      foregroundColor: c.danger,
                                    ),
                                    onPressed: _saving
                                        ? null
                                        : () =>
                                              setState(() => _imageKey = null),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 16,
                                    ),
                                    label: Text(t('Remove', 'Alisin')),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('product-name'),
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: t('Product name', 'Pangalan ng paninda'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                gap,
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
                    border: const OutlineInputBorder(),
                  ),
                ),
                gap,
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
                    border: const OutlineInputBorder(),
                  ),
                ),
                gap,
                TextField(
                  key: const ValueKey('product-category'),
                  controller: _category,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: t('Category (optional)', 'Kategorya (opsyonal)'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                gap,
                TextField(
                  key: const ValueKey('product-barcode'),
                  controller: _barcode,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: t('Barcode (optional)', 'Barcode (opsyonal)'),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      key: const ValueKey('scan-product-barcode'),
                      tooltip: t('Scan barcode', 'I-scan ang barcode'),
                      icon: Icon(Icons.qr_code_scanner, color: c.primary),
                      onPressed: _saving ? null : _scanBarcode,
                    ),
                  ),
                ),
                gap,
                Text(t('Icon (optional)', 'Larawan (opsyonal)'), style: strong),
                gap,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final key in productIcons)
                      ChoiceChip(
                        key: ValueKey('icon-$key'),
                        avatar: Icon(productVisual(key).icon, size: 18),
                        label: Text(key),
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
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  gap,
                  TextField(
                    key: const ValueKey('product-threshold'),
                    controller: _threshold,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: t(
                        'Low-stock alert below (optional)',
                        'Babala kapag mas mababa sa (opsyonal)',
                      ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
          gap,
          FilledButton(
            key: const ValueKey('save-product'),
            onPressed: _saving ? null : _save,
            child: Text(t('Save Product', 'I-save ang paninda')),
          ),
        ],
      ),
    );
  }
}
