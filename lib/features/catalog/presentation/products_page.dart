import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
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
  });

  final StoreWorkspace workspace;
  final bool initialLowStockOnly;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  late bool _lowStockOnly = widget.initialLowStockOnly;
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
              builder: (_) => AddProductPage(widget.workspace),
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
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ChoiceChip(
                    label: Text('${t("All", "Lahat")} (${all.length})'),
                    selected: !_lowStockOnly,
                    onSelected: (_) => setState(() => _lowStockOnly = false),
                  ),
                  ChoiceChip(
                    label: Text('${t("Low stock", "Mababa")} ($lowCount)'),
                    selected: _lowStockOnly,
                    onSelected: (_) => setState(() => _lowStockOnly = true),
                  ),
                  ActionChip(
                    key: const ValueKey('receive-stock-button'),
                    avatar: Icon(
                      Icons.local_shipping_outlined,
                      size: 18,
                      color: context.colors.primaryStrong,
                    ),
                    label: Text(t('Receive Stock', 'Mag-restock')),
                    onPressed: () async {
                      final saved = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute<bool>(
                          builder: (_) => ReceiveStockPage(widget.workspace),
                        ),
                      );
                      if (saved == true && mounted) _reload();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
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
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 56),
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

class _ProductCard extends StatelessWidget {
  const _ProductCard(this.product, {required this.onTap});
  final StoreProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final visual = productVisual(product.imageKey);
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
              CircleAvatar(
                backgroundColor: visual.bg,
                radius: 24,
                child: Icon(visual.icon, color: visual.fg, size: 28),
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
  const ProductUnitsPage(this.workspace, this.initialProduct, {super.key});
  final StoreWorkspace workspace;
  final StoreProduct initialProduct;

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
  const AddProductPage(this.workspace, {super.key});
  final StoreWorkspace workspace;

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _category = TextEditingController();
  final _barcode = TextEditingController();
  final _openingStock = TextEditingController();
  final _threshold = TextEditingController();

  bool _favorite = false;
  bool _tracked = false;
  String? _imageKey;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _category.dispose();
    _barcode.dispose();
    _openingStock.dispose();
    _threshold.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final t = Language.of(context);
    final result = validateProductInput(
      name: _name.text,
      priceText: _price.text,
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
                    'Only name and selling price are required. Cost is optional and added later.',
                    'Pangalan at presyo lang ang kailangan. Opsyonal ang puhunan.',
                  ),
                ),
                const SizedBox(height: 12),
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: context.colors.dangerSoft,
                      borderRadius: corners,
                    ),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: context.colors.danger,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  gap,
                ],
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
                  decoration: InputDecoration(
                    labelText: t('Selling price (₱)', 'Presyo ng benta (₱)'),
                    hintText: '15.00',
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
