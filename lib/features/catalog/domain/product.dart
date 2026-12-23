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

enum ProductConflict { duplicateName, duplicateBarcode, duplicateUnitLabel }

class ProductUnit {
  const ProductUnit({
    required this.id,
    required this.productId,
    required this.label,
    required this.piecesPerUnit,
    required this.price,
    this.barcode,
  });

  final String id;
  final String productId;
  final String label;
  final int piecesPerUnit;
  final int price;
  final String? barcode;

  bool get isBase => piecesPerUnit == 1;
}

enum ProductValidationError {
  blankName,
  invalidPrice,
  invalidUnitCost,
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
    this.units = const [],
    this.inventoryValue,
    this.movingAverageCost,
    this.latestPieceCost,
    this.archivedAt,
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
  final List<ProductUnit> units;
  final int? inventoryValue;
  final int? movingAverageCost;
  final int? latestPieceCost;
  final int? archivedAt;

  bool get isArchived => archivedAt != null;

  List<ProductUnit> get allUnits => units.isNotEmpty
      ? units
      : [
          ProductUnit(
            id: unitId,
            productId: id,
            label: 'piece',
            piecesPerUnit: 1,
            price: price,
            barcode: barcode,
          ),
        ];

  List<ProductUnit> get packUnits =>
      allUnits.where((u) => !u.isBase).toList(growable: false);

  bool get hasPackUnits => allUnits.any((u) => !u.isBase);

  bool get isOutOfStock => tracked && (available ?? 0) <= 0;

  bool get isLowStock =>
      tracked &&
      lowStockThreshold != null &&
      (available ?? 0) < lowStockThreshold!;

  /// True when stock is positive (> 0) but below the low-stock alert threshold.
  bool get isLowStockOnly => isLowStock && !isOutOfStock;

  /// True when a tracked product has stock on hand (> 0) without a known cost.
  bool get hasMissingCost =>
      tracked && (available ?? 0) > 0 && inventoryValue == null;

  /// True when a tracked product is low on stock or at/below zero pieces and
  /// needs the owner's attention in Inventory.
  bool get needsInventoryAttention =>
      tracked && (isLowStock || (available ?? 0) <= 0);

  Product toSaleProduct() => (name: name, price: price);

  UnitSaleLine toUnitSaleLine(ProductUnit unit) => UnitSaleLine(
    unitId: unit.id,
    productId: id,
    productName: name,
    unitLabel: unit.label,
    factor: unit.piecesPerUnit,
    price: unit.price,
  );
}

class NewProductInput {
  const NewProductInput({
    required this.name,
    required this.price,
    required this.tracked,
    this.unitCost,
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
  final int? unitCost;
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
  String unitCostText = '',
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

  int? unitCost;
  final trimmedCost = unitCostText.trim();
  if (trimmedCost.isNotEmpty) {
    unitCost = parseCash(trimmedCost);
    if (unitCost == null || unitCost <= 0) {
      return (value: null, error: ProductValidationError.invalidUnitCost);
    }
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
      unitCost: unitCost,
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

class UpdateProductInput {
  const UpdateProductInput({
    required this.name,
    this.category,
    this.favorite = false,
    this.imageKey,
    this.lowStockThreshold,
    this.barcode,
  });

  final String name;
  final String? category;
  final bool favorite;
  final String? imageKey;
  final int? lowStockThreshold;
  final String? barcode;
}

({UpdateProductInput? value, ProductValidationError? error})
validateProductUpdateInput({
  required String name,
  required bool tracked,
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
  int? threshold;
  if (tracked) {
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
    value: UpdateProductInput(
      name: cleanName,
      category: cleanCategory.isEmpty ? null : cleanCategory,
      favorite: favorite,
      imageKey: imageKey,
      lowStockThreshold: threshold,
      barcode: cleanBarcode.isEmpty ? null : cleanBarcode,
    ),
    error: null,
  );
}
