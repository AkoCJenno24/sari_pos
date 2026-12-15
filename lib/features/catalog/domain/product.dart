import '../../../core/money.dart';
import '../../checkout/domain/sale.dart';

const productIcons = <String>[
  'coffee',
  'soap',
  'drink',
  'snack',
  'canned',
  'grocery',
];

enum ProductConflict { duplicateName, duplicateBarcode }

enum ProductValidationError {
  blankName,
  invalidPrice,
  missingOpeningStock,
  invalidOpeningStock,
  invalidThreshold,
}

class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.unitId,
    required this.name,
    required this.price,
    required this.tracked,
    this.available,
    this.category,
    this.favorite = false,
    this.imageKey,
    this.lowStockThreshold,
    this.barcode,
  });

  final String id;
  final String unitId;
  final String name;
  final int price;
  final bool tracked;
  final int? available;
  final String? category;
  final bool favorite;
  final String? imageKey;
  final int? lowStockThreshold;
  final String? barcode;

  bool get isLowStock =>
      tracked &&
      lowStockThreshold != null &&
      (available ?? 0) < lowStockThreshold!;

  Product toSaleProduct() => (name: name, price: price);
}

class NewProductInput {
  const NewProductInput({
    required this.name,
    required this.price,
    required this.tracked,
    this.openingStock,
    this.category,
    this.favorite = false,
    this.imageKey,
    this.lowStockThreshold,
    this.barcode,
  });

  final String name;
  final int price;
  final bool tracked;
  final int? openingStock;
  final String? category;
  final bool favorite;
  final String? imageKey;
  final int? lowStockThreshold;
  final String? barcode;
}

final _wholeNumber = RegExp(r'^[0-9]+$');

int? parseWholeCount(String input) {
  final trimmed = input.trim();
  if (!_wholeNumber.hasMatch(trimmed)) return null;
  final value = int.tryParse(trimmed);
  return value != null && value <= maxCentavos ? value : null;
}

({NewProductInput? value, ProductValidationError? error}) validateProductInput({
  required String name,
  required String priceText,
  required bool tracked,
  String openingStockText = '',
  String category = '',
  bool favorite = false,
  String? imageKey,
  String lowStockThresholdText = '',
  String barcode = '',
}) {
  final cleanName = name.trim();
  if (cleanName.isEmpty) {
    return (value: null, error: ProductValidationError.blankName);
  }
  final price = parseCash(priceText.trim());
  if (price == null || price <= 0) {
    return (value: null, error: ProductValidationError.invalidPrice);
  }

  int? openingStock;
  int? threshold;
  if (tracked) {
    final trimmedOpening = openingStockText.trim();
    if (trimmedOpening.isEmpty) {
      return (value: null, error: ProductValidationError.missingOpeningStock);
    }
    openingStock = parseWholeCount(trimmedOpening);
    if (openingStock == null) {
      return (value: null, error: ProductValidationError.invalidOpeningStock);
    }
    final trimmedThreshold = lowStockThresholdText.trim();
    if (trimmedThreshold.isNotEmpty) {
      threshold = parseWholeCount(trimmedThreshold);
      if (threshold == null) {
        return (value: null, error: ProductValidationError.invalidThreshold);
      }
    }
  }

  final cleanCategory = category.trim();
  final cleanBarcode = barcode.trim();
  return (
    value: NewProductInput(
      name: cleanName,
      price: price,
      tracked: tracked,
      openingStock: openingStock,
      category: cleanCategory.isEmpty ? null : cleanCategory,
      favorite: favorite,
      imageKey: imageKey,
      lowStockThreshold: threshold,
      barcode: cleanBarcode.isEmpty ? null : cleanBarcode,
    ),
    error: null,
  );
}
