import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import '../application/barcode_scanner.dart';
import '../application/product_photo_picker.dart';
import '../application/store_workspace.dart';
import '../domain/product.dart';
import '../domain/product_category.dart';
import 'categories_page.dart';
import 'product_icons.dart';
import 'product_photo_crop_page.dart';

class EditProductPage extends StatefulWidget {
  const EditProductPage(
    this.workspace,
    this.product, {
    super.key,
    this.scanner = const OfflineBarcodeScanner(),
    this.photoPicker,
  });

  final StoreWorkspace workspace;
  final StoreProduct product;
  final BarcodeScanner scanner;
  final ProductPhotoPicker? photoPicker;

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  static const _kAddCategorySentinel = '__sari_add_new_category__';

  late final TextEditingController _name = TextEditingController(
    text: widget.product.name,
  );
  late final TextEditingController _barcode = TextEditingController(
    text: widget.product.barcode ?? '',
  );
  late final TextEditingController _threshold = TextEditingController(
    text: widget.product.lowStockThreshold?.toString() ?? '',
  );

  late final ProductPhotoPicker _photoPicker =
      widget.photoPicker ?? createDefaultProductPhotoPicker();

  List<String> _categories = List<String>.of(kDefaultProductCategories);
  late String? _selectedCategory = widget.product.category;
  late bool _favorite = widget.product.favorite;
  late String? _imageKey = widget.product.imageKey;
  Uint8List? _rawPhotoBytes;
  String? _error;
  bool _saving = false;
  bool _pickingPhoto = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _name.dispose();
    _barcode.dispose();
    _threshold.dispose();
    super.dispose();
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
    final result = validateProductUpdateInput(
      name: _name.text,
      tracked: widget.product.tracked,
      category: _selectedCategory ?? '',
      favorite: _favorite,
      imageKey: _imageKey,
      lowStockThresholdText: _threshold.text,
      barcode: _barcode.text,
    );
    if (result.error != null) {
      setState(() {
        _error = switch (result.error!) {
          ProductValidationError.blankName => t(
            'Enter a product name.',
            'Ilagay ang pangalan ng paninda.',
          ),
          ProductValidationError.invalidThreshold => t(
            'Alert threshold must be a whole number (0 or more).',
            'Buong numero lang ang babala sa stock (0 pataas).',
          ),
          _ => t('Check your product details.', 'Tingnan ang mga detalye.'),
        };
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await widget.workspace.updateProduct(
        widget.product.id,
        result.value!,
      );
      if (mounted) Navigator.pop(context, updated);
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
          'Could not update product. Check storage and retry.',
          'Hindi na-update ang paninda. Subukang muli.',
        );
      });
    }
  }

  bool get _hasUnsavedChanges {
    final p = widget.product;
    return _name.text.trim() != p.name ||
        _barcode.text.trim() != (p.barcode ?? '') ||
        _threshold.text.trim() !=
            (p.lowStockThreshold != null ? '${p.lowStockThreshold}' : '') ||
        _selectedCategory != p.category ||
        _imageKey != p.imageKey ||
        _favorite != p.favorite;
  }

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
        title: Text(t('Discard changes?', 'Itapon ang mga pagbabago?')),
        content: Text(
          t(
            'Your edits to this product have not been saved.',
            'Hindi pa naka-save ang mga pagbabago sa panindang ito.',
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
    final hasPhoto = isProductPhotoKey(_imageKey);

    return PopScope(
      canPop: !_saving && !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: DemoPage(
        title: t('Edit Product', 'Ayusin ang Paninda'),
        showBottomNav: false,
        back: _saving ? null : _confirmExit,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.only(top: 6, bottom: 16),
                children: [
                  TextField(
                    key: const ValueKey('edit-product-name'),
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: t('Product name', 'Pangalan ng paninda'),
                    ),
                  ),
                  const SizedBox(height: 12),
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
                                  imageKey: _imageKey,
                                  radius: 24,
                                  iconSize: 26,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t('Product photo', 'Larawan ng paninda'),
                                    style: context.strongStyle.copyWith(
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  if (hasPhoto && _rawPhotoBytes == null)
                                    Text(
                                      t(
                                        'Choose Camera or Gallery to replace & crop.',
                                        'Pumili ng Camera o Gallery para palitan at i-crop.',
                                      ),
                                      style: TextStyle(
                                        color: c.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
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
                              key: const ValueKey('edit-product-category'),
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
                        tooltip: t('Manage categories', 'Ayusin ang kategorya'),
                        onPressed: _saving ? null : _openCategoriesManager,
                        icon: Icon(Icons.tune, color: c.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('edit-product-barcode'),
                    controller: _barcode,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: t('Barcode (optional)', 'Barcode (opsyonal)'),
                      suffixIcon: IconButton(
                        key: const ValueKey('scan-edit-product-barcode'),
                        tooltip: t('Scan barcode', 'I-scan ang barcode'),
                        icon: Icon(Icons.qr_code_scanner, color: c.primary),
                        onPressed: _saving ? null : _scanBarcode,
                      ),
                    ),
                  ),
                  if (widget.product.tracked) ...[
                    const SizedBox(height: 12),
                    TextField(
                      key: const ValueKey('edit-product-threshold'),
                      controller: _threshold,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: t(
                          'Low-stock alert threshold (optional)',
                          'Babala kapag mababa ang stock (opsyonal)',
                        ),
                      ),
                    ),
                  ],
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
                    key: const ValueKey('edit-product-favorite'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(t('Favorite item', 'Paboritong paninda')),
                    value: _favorite,
                    onChanged: (v) => setState(() => _favorite = v),
                  ),
                  const SizedBox(height: 12),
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
                      key: const ValueKey('save-edited-product'),
                      onPressed: _saving ? null : _save,
                      child: Text(
                        _saving
                            ? t('Saving...', 'Sine-save...')
                            : t('Save Changes', 'I-save ang pagbabago'),
                      ),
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
