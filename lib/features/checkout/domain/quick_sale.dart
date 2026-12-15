import '../../../core/money.dart';

enum QuickSaleValidationError { invalidPrice, invalidCost }

class QuickSaleLine {
  const QuickSaleLine({
    required this.id,
    required this.price,
    this.name,
    this.cost,
  });

  final String id;
  final int price;
  final String? name;
  final int? cost;

  @override
  bool operator ==(Object other) =>
      other is QuickSaleLine &&
      other.id == id &&
      other.price == price &&
      other.name == name &&
      other.cost == cost;

  @override
  int get hashCode => Object.hash(id, price, name, cost);
}

({QuickSaleLine? value, QuickSaleValidationError? error})
validateQuickSaleInput({
  required String id,
  required String priceText,
  String name = '',
  String costText = '',
}) {
  final price = parseCash(priceText.trim());
  if (price == null || price <= 0) {
    return (value: null, error: QuickSaleValidationError.invalidPrice);
  }

  int? cost;
  final cleanCost = costText.trim();
  if (cleanCost.isNotEmpty) {
    cost = parseCash(cleanCost);
    if (cost == null || cost < 0) {
      return (value: null, error: QuickSaleValidationError.invalidCost);
    }
  }

  final cleanName = name.trim();
  return (
    value: QuickSaleLine(
      id: id,
      price: price,
      name: cleanName.isEmpty ? null : cleanName,
      cost: cost,
    ),
    error: null,
  );
}
