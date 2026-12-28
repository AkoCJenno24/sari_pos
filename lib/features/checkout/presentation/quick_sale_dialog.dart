import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import '../domain/quick_sale.dart';

Future<QuickSaleLine?> showQuickSaleDialog(BuildContext context) =>
    showEntrySheet<QuickSaleLine>(context, child: const _QuickSaleDialog());

class _QuickSaleDialog extends StatefulWidget {
  const _QuickSaleDialog();

  @override
  State<_QuickSaleDialog> createState() => _QuickSaleDialogState();
}

class _QuickSaleDialogState extends State<_QuickSaleDialog> {
  final _price = TextEditingController();
  final _name = TextEditingController();
  final _cost = TextEditingController();
  QuickSaleValidationError? _error;
  final _priceFocus = FocusNode();
  final _costFocus = FocusNode();

  @override
  void dispose() {
    _priceFocus.dispose();
    _costFocus.dispose();
    _price.dispose();
    _name.dispose();
    _cost.dispose();
    super.dispose();
  }

  void _submit() {
    final result = validateQuickSaleInput(
      id: const Uuid().v4(),
      priceText: _price.text,
      name: _name.text,
      costText: _cost.text,
    );
    if (result.error != null) {
      setState(() => _error = result.error);
      final focus = result.error == QuickSaleValidationError.invalidPrice
          ? _priceFocus
          : _costFocus;
      focus.requestFocus();
      return;
    }
    Navigator.pop(context, result.value);
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return EntryForm(
      fields: [
        Text(
          t('Quick Sale', 'Mabilisang benta'),
          style: context.strongStyle.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const ValueKey('quick-sale-price'),
          controller: _price,
          focusNode: _priceFocus,
          style: context.kpiAmountStyle,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            errorMaxLines: 3,
            errorText: _error == QuickSaleValidationError.invalidPrice
                ? t(
                    'Enter a selling price above ₱0.00.',
                    'Maglagay ng presyong mas mataas sa ₱0.00.',
                  )
                : null,
            labelText: t('Selling price (₱)', 'Presyo ng benta (₱)'),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('quick-sale-name'),
          controller: _name,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: t('Item name (optional)', 'Pangalan (opsyonal)'),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('quick-sale-cost'),
          controller: _cost,
          focusNode: _costFocus,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: t('Unit cost (₱, optional)', 'Puhunan (opsyonal)'),
            errorMaxLines: 3,
            errorText: _error == QuickSaleValidationError.invalidCost
                ? t(
                    'Enter a valid unit cost or leave it blank.',
                    'Maglagay ng tamang puhunan o iwang blangko.',
                  )
                : null,
            helperMaxLines: 2,
            helperText: t(
              'Leave blank if cost is unknown.',
              'Iwang blangko kung hindi alam ang puhunan.',
            ),
          ),
        ),
      ],
      submitKey: const ValueKey('quick-sale-submit'),
      label: t('Add to sale', 'Idagdag'),
      onSubmit: _submit,
    );
  }
}
