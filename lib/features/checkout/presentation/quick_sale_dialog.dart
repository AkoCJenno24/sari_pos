import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import '../domain/quick_sale.dart';

Future<QuickSaleLine?> showQuickSaleDialog(BuildContext context) =>
    showDialog<QuickSaleLine>(
      context: context,
      builder: (_) => const _QuickSaleDialog(),
    );

class _QuickSaleDialog extends StatefulWidget {
  const _QuickSaleDialog();

  @override
  State<_QuickSaleDialog> createState() => _QuickSaleDialogState();
}

class _QuickSaleDialogState extends State<_QuickSaleDialog> {
  final _price = TextEditingController();
  final _name = TextEditingController();
  final _cost = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _price.dispose();
    _name.dispose();
    _cost.dispose();
    super.dispose();
  }

  void _submit() {
    final t = Language.of(context);
    final result = validateQuickSaleInput(
      id: const Uuid().v4(),
      priceText: _price.text,
      name: _name.text,
      costText: _cost.text,
    );
    if (result.error != null) {
      setState(() {
        _error = result.error == QuickSaleValidationError.invalidPrice
            ? t(
                'Enter a selling price above ₱0.00.',
                'Maglagay ng presyong mas mataas sa ₱0.00.',
              )
            : t(
                'Enter a valid unit cost or leave it blank.',
                'Maglagay ng tamang puhunan o iwang blangko.',
              );
      });
      return;
    }
    Navigator.pop(context, result.value);
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return AlertDialog(
      title: Text(t('Quick Sale', 'Mabilisang benta')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(8),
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
              key: const ValueKey('quick-sale-price'),
              controller: _price,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: t('Selling price (₱)', 'Presyo ng benta (₱)'),
                border: const OutlineInputBorder(),
              ),
            ),
            gap,
            TextField(
              key: const ValueKey('quick-sale-name'),
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: t('Item name (optional)', 'Pangalan (opsyonal)'),
                border: const OutlineInputBorder(),
              ),
            ),
            gap,
            TextField(
              key: const ValueKey('quick-sale-cost'),
              controller: _cost,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: t('Unit cost (₱, optional)', 'Puhunan (opsyonal)'),
                helperText: t(
                  'Leave blank if cost is unknown.',
                  'Iwang blangko kung hindi alam ang puhunan.',
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t('Cancel', 'Kanselahin')),
        ),
        FilledButton(
          key: const ValueKey('quick-sale-submit'),
          onPressed: _submit,
          child: Text(t('Add to sale', 'Idagdag')),
        ),
      ],
    );
  }
}
