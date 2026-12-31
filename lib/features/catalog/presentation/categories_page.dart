import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import '../application/store_workspace.dart';
import '../domain/product_category.dart';

/// Light- and Dark-Mode accessible colors for a category badge key.
({Color bg, Color fg, Color swatch}) categoryBadgeStyle(
  String colorKey, {
  required bool dark,
}) => sariCategoryPalette(colorKey, dark: dark);

/// Compact colored category pill used on product cards and detail summaries.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.name, required this.colorKey});

  final String name;
  final String colorKey;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final palette = categoryBadgeStyle(colorKey, dark: dark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: palette.fg,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CategoryColorPicker extends StatelessWidget {
  const _CategoryColorPicker({
    required this.selectedKey,
    required this.onSelected,
    this.enabled = true,
  });

  final String selectedKey;
  final ValueChanged<String> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final key in kCategoryColorKeys)
          _ColorSwatchDot(
            key: ValueKey('category-color-$key'),
            color: categoryBadgeStyle(key, dark: dark).swatch,
            selected: selectedKey == key,
            onTap: enabled ? () => onSelected(key) : null,
          ),
      ],
    );
  }
}

class _ColorSwatchDot extends StatelessWidget {
  const _ColorSwatchDot({
    super.key,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: InkResponse(
      onTap: onTap,
      radius: 22,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: selected
                  ? Border.all(color: context.colors.textPrimary, width: 2.5)
                  : null,
            ),
            child: selected
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
        ),
      ),
    ),
  );
}

/// Prompts the user to add a single new product category (with color) and
/// returns the saved category name, or `null` if cancelled.
Future<String?> showQuickAddCategoryDialog(
  BuildContext context,
  StoreWorkspace workspace,
) {
  final t = Language.of(context);
  return showDialog<String>(
    context: context,
    builder: (_) => _CategoryNameDialog(
      title: t('New Category', 'Bagong Kategorya'),
      confirmLabel: t('Add', 'Idagdag'),
      hintText: t('e.g. Frozen, Bakery', 'hal. Frozen, Tinapay'),
      fieldKey: const ValueKey('quick-add-category-field'),
      confirmKey: const ValueKey('quick-add-category-save'),
      initialColorKey: 'emerald',
      onSubmit: (clean, colorKey) async {
        await workspace.addProductCategory(clean, colorKey: colorKey);
        return clean;
      },
    ),
  );
}

class _CategoryNameDialog extends StatefulWidget {
  const _CategoryNameDialog({
    required this.title,
    required this.confirmLabel,
    required this.fieldKey,
    required this.confirmKey,
    required this.onSubmit,
    required this.initialColorKey,
    this.initialValue = '',
    this.hintText,
  });

  final String title;
  final String confirmLabel;
  final ValueKey<String> fieldKey;
  final ValueKey<String> confirmKey;
  final Future<String> Function(String cleanName, String colorKey) onSubmit;
  final String initialColorKey;
  final String initialValue;
  final String? hintText;

  @override
  State<_CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<_CategoryNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );
  late String _colorKey = widget.initialColorKey;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final t = Language.of(context);
    final clean = normalizeCategoryName(_controller.text);
    if (clean.isEmpty) {
      setState(() {
        _error = t(
          'Enter a category name.',
          'Ilagay ang pangalan ng kategorya.',
        );
      });
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await widget.onSubmit(clean, _colorKey);
      if (mounted) Navigator.pop(context, saved);
    } on CategoryConflict {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = t(
          'That category already exists.',
          'May ganito nang kategorya.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = t(
          'Could not save category. Please retry.',
          'Hindi na-save ang kategorya. Subukang muli.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: widget.fieldKey,
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: t('Category name', 'Pangalan ng kategorya'),
                hintText: widget.hintText,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              t('Badge color', 'Kulay ng badge'),
              style: TextStyle(
                color: context.colors.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            _CategoryColorPicker(
              selectedKey: _colorKey,
              enabled: !_saving,
              onSelected: (k) => setState(() => _colorKey = k),
            ),
            if (_error != null) ...[
              gap,
              Text(
                _error!,
                style: TextStyle(
                  color: context.colors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(t('Cancel', 'Kanselahin')),
        ),
        FilledButton(
          key: widget.confirmKey,
          onPressed: _saving ? null : _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

class CategoriesPage extends StatefulWidget {
  const CategoriesPage(this.workspace, {super.key});

  final StoreWorkspace workspace;

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final _newController = TextEditingController();
  late Future<List<ProductCategorySummary>> _categoriesFuture = widget.workspace
      .listProductCategories();
  String _newColorKey = 'emerald';
  bool _changed = false;
  bool _busy = false;
  String? _addError;

  @override
  void dispose() {
    _newController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _categoriesFuture = widget.workspace.listProductCategories();
    });
  }

  Future<void> _addCategory() async {
    if (_busy) return;
    final t = Language.of(context);
    final clean = normalizeCategoryName(_newController.text);
    if (clean.isEmpty) {
      setState(() {
        _addError = t(
          'Enter a category name.',
          'Ilagay ang pangalan ng kategorya.',
        );
      });
      return;
    }
    setState(() {
      _busy = true;
      _addError = null;
    });
    try {
      await widget.workspace.addProductCategory(clean, colorKey: _newColorKey);
      _newController.clear();
      _changed = true;
      _reload();
    } on CategoryConflict {
      if (!mounted) return;
      setState(() {
        _addError = t(
          'That category already exists.',
          'May ganito nang kategorya.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _addError = t(
          'Could not save category. Please retry.',
          'Hindi na-save ang kategorya. Subukang muli.',
        );
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _renameCategory(ProductCategorySummary cat) async {
    if (_busy) return;
    final t = Language.of(context);
    final renamed = await showDialog<String>(
      context: context,
      builder: (_) => _CategoryNameDialog(
        title: t('Edit Category', 'Ayusin ang Kategorya'),
        confirmLabel: t('Save', 'I-save'),
        initialValue: cat.name,
        initialColorKey: cat.colorKey,
        fieldKey: const ValueKey('rename-category-field'),
        confirmKey: const ValueKey('confirm-rename-category'),
        onSubmit: (clean, colorKey) async {
          await widget.workspace.renameProductCategory(
            cat.name,
            clean,
            colorKey: colorKey,
          );
          return clean;
        },
      ),
    );
    if (renamed != null && mounted) {
      _changed = true;
      _reload();
    }
  }

  Future<void> _deleteCategory(ProductCategorySummary cat) async {
    if (_busy) return;
    final t = Language.of(context);
    final c = context.colors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Delete "${cat.name}"?', 'Burahin ang "${cat.name}"?')),
        content: Text(
          cat.productCount > 0
              ? t(
                  '${cat.productCount} ${cat.productCount == 1 ? 'product uses' : 'products use'} "${cat.name}". Deleting this category will set them to Uncategorized. Products and sales history stay safe.',
                  '${cat.productCount} paninda ang gumagamit ng "${cat.name}". Magiging Walang Kategorya ang mga ito, pero ligtas ang mga paninda at benta.',
                )
              : t(
                  'Remove "${cat.name}" from your category list?',
                  'Alisin ang "${cat.name}" sa listahan ng kategorya?',
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t('Cancel', 'Kanselahin')),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete-category'),
            style: FilledButton.styleFrom(backgroundColor: c.danger),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Delete', 'Burahin')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.workspace.deleteProductCategory(cat.name);
      if (!mounted) return;
      _changed = true;
      _reload();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;

    return DemoPage(
      title: t('Product Categories', 'Mga Kategorya'),
      showBottomNav: false,
      back: () => Navigator.pop(context, _changed),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    Expanded(
                      child: TextField(
                        key: const ValueKey('new-category-field'),
                        controller: _newController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _addCategory(),
                        onChanged: (_) {
                          if (_addError != null) {
                            setState(() => _addError = null);
                          }
                        },
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: t(
                            'Add category',
                            'Magdagdag ng kategorya',
                          ),
                          hintText: t('e.g. Frozen', 'hal. Frozen'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      key: const ValueKey('add-category-button'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(64, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: _busy ? null : _addCategory,
                      child: Text(t('Add', 'Add')),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _CategoryColorPicker(
                  selectedKey: _newColorKey,
                  enabled: !_busy,
                  onSelected: (k) => setState(() => _newColorKey = k),
                ),
                if (_addError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _addError!,
                    style: TextStyle(
                      color: c.danger,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<List<ProductCategorySummary>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return SariEmptyState(
                    icon: Icons.error_outline_rounded,
                    title: t(
                      'Cannot load categories. Please retry.',
                      'Hindi mabuksan ang mga kategorya. Subukang muli.',
                    ),
                    actionLabel: t('Retry', 'Subukang muli'),
                    onAction: _reload,
                  );
                }
                final categories = snapshot.data ?? const [];
                if (categories.isEmpty) {
                  return Center(
                    child: Text(
                      t(
                        'No categories yet. Add one above.',
                        'Wala pang kategorya. Magdagdag sa itaas.',
                      ),
                      style: TextStyle(color: c.textSecondary),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: corners,
                        border: Border.all(color: c.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CategoryBadge(
                                  name: cat.name,
                                  colorKey: cat.colorKey,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  cat.productCount == 0
                                      ? t(
                                          'No products yet',
                                          'Wala pang paninda',
                                        )
                                      : t(
                                          '${cat.productCount} ${cat.productCount == 1 ? 'product' : 'products'}',
                                          '${cat.productCount} paninda',
                                        ),
                                  style: TextStyle(
                                    color: c.textSecondary,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            key: ValueKey('rename-category-${cat.name}'),
                            tooltip: t('Edit', 'Ayusin'),
                            onPressed: _busy
                                ? null
                                : () => _renameCategory(cat),
                            icon: Icon(
                              Icons.edit_outlined,
                              color: c.textSecondary,
                              size: 20,
                            ),
                          ),
                          IconButton(
                            key: ValueKey('delete-category-${cat.name}'),
                            tooltip: t('Delete', 'Burahin'),
                            onPressed: _busy
                                ? null
                                : () => _deleteCategory(cat),
                            icon: Icon(
                              Icons.delete_outline,
                              color: c.danger,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
