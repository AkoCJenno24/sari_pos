import 'product.dart';

List<String> extractCategories(Iterable<StoreProduct> products) {
  final set = <String>{};
  for (final product in products) {
    final cat = product.category?.trim();
    if (cat != null && cat.isNotEmpty) set.add(cat);
  }
  final list = set.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return list;
}

List<StoreProduct> filterProducts(
  List<StoreProduct> products, {
  bool favoritesOnly = false,
  String? category,
  String query = '',
}) {
  final cleanQuery = query.trim().toLowerCase();
  if (cleanQuery.isNotEmpty) {
    return products.where((p) {
      if (p.name.toLowerCase().contains(cleanQuery)) return true;
      if (p.category != null &&
          p.category!.toLowerCase().contains(cleanQuery)) {
        return true;
      }
      if (p.barcode != null && p.barcode!.toLowerCase().contains(cleanQuery)) {
        return true;
      }
      if (p.allUnits.any(
        (u) =>
            u.barcode != null && u.barcode!.toLowerCase().contains(cleanQuery),
      )) {
        return true;
      }
      return false;
    }).toList();
  }

  if (favoritesOnly) {
    return products.where((p) => p.favorite).toList();
  }

  final cleanCategory = category?.trim().toLowerCase();
  if (cleanCategory != null && cleanCategory.isNotEmpty) {
    return products
        .where((p) => p.category?.trim().toLowerCase() == cleanCategory)
        .toList();
  }

  return List.of(products);
}

StoreProduct? findByBarcode(Iterable<StoreProduct> products, String rawCode) {
  final code = rawCode.trim();
  if (code.isEmpty) return null;
  for (final product in products) {
    if (product.barcode?.trim() == code) return product;
    if (product.allUnits.any((u) => u.barcode?.trim() == code)) return product;
  }
  return null;
}

({StoreProduct product, ProductUnit unit})? findUnitByBarcode(
  Iterable<StoreProduct> products,
  String rawCode,
) {
  final code = rawCode.trim();
  if (code.isEmpty) return null;
  for (final product in products) {
    for (final unit in product.allUnits) {
      if (unit.barcode?.trim() == code) {
        return (product: product, unit: unit);
      }
    }
  }
  return null;
}
