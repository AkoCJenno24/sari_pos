import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../application/store_workspace.dart';
import '../domain/product.dart';
import 'product_icons.dart';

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
      back: () => Navigator.maybePop(context),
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
              Text(t('Products', 'Paninda'), style: amount),
              gap,
              Wrap(
                spacing: 8,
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
                ],
              ),
              gap,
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
                                  'No products yet. Add your first item below.',
                                  'Wala pang paninda. Magdagdag sa ibaba.',
                                ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.separated(
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => gap,
                        itemBuilder: (context, index) =>
                            _ProductCard(visible[index]),
                      ),
              ),
              gap,
              FilledButton.icon(
                onPressed: () async {
                  final added = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute<bool>(
                      builder: (_) => AddProductPage(widget.workspace),
                    ),
                  );
                  if (added == true && mounted) _reload();
                },
                icon: const Icon(Icons.add),
                label: Text(t('Add Product', 'Magdagdag ng paninda')),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard(this.product);
  final StoreProduct product;

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final visual = productVisual(product.imageKey);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: corners,
        border: Border.all(
          color: product.isLowStock ? error : const Color(0xffc6ddd5),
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
                    Expanded(child: Text(product.name, style: strong)),
                    if (product.favorite)
                      const Icon(
                        Icons.star,
                        color: Color(0xffd49400),
                        size: 20,
                      ),
                  ],
                ),
                Text(
                  pesos(product.price),
                  style: const TextStyle(
                    color: teal,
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
                        color: product.isLowStock ? error : ink,
                        fontWeight: product.isLowStock
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    if (product.category != null)
                      Text(
                        '· ${product.category!}',
                        style: const TextStyle(color: ink),
                      ),
                    if (product.barcode != null)
                      Text(
                        '· ${product.barcode!}',
                        style: const TextStyle(color: ink),
                      ),
                  ],
                ),
                if (product.isLowStock)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: const BoxDecoration(
                        color: Color(0xffffede7),
                        borderRadius: corners,
                      ),
                      child: Text(
                        '${t("Low stock", "Mababa ang stock")} (< ${product.lowStockThreshold})',
                        style: const TextStyle(
                          color: error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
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
      back: _saving ? null : () => Navigator.maybePop(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              children: [
                Text(t('Add Product', 'Magdagdag ng paninda'), style: amount),
                gap,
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
                    decoration: const BoxDecoration(
                      color: Color(0xffffede7),
                      borderRadius: corners,
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: error,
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
