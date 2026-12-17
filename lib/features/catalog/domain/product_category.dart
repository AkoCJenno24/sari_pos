/// Starter product categories pre-populated for new sari-sari stores.
/// Store owners can rename, delete, or add their own categories at any time.
const List<String> kDefaultProductCategories = <String>[
  'Drinks',
  'Snacks',
  'Coffee',
  'Canned Goods',
  'Noodles',
  'Personal Care',
  'Household',
  'Rice & Cooking',
];

/// Curated color keys available for category badges.
const List<String> kCategoryColorKeys = <String>[
  'emerald',
  'sky',
  'amber',
  'orange',
  'rose',
  'violet',
  'teal',
  'slate',
];

/// Default color key for each starter sari-sari category.
const Map<String, String> kDefaultCategoryColors = <String, String>{
  'drinks': 'sky',
  'snacks': 'amber',
  'coffee': 'orange',
  'canned goods': 'rose',
  'noodles': 'teal',
  'personal care': 'violet',
  'household': 'emerald',
  'rice & cooking': 'slate',
};

String resolveCategoryColorKey(
  String categoryName, {
  Map<String, String> customColors = const {},
}) {
  final key = normalizeCategoryName(categoryName).toLowerCase();
  final custom = customColors[key];
  if (custom != null && kCategoryColorKeys.contains(custom)) return custom;
  final preset = kDefaultCategoryColors[key];
  if (preset != null) return preset;
  return 'slate';
}

enum CategoryValidationError { blankName, duplicateName }

enum CategoryConflict { duplicateName }

class ProductCategorySummary {
  const ProductCategorySummary({
    required this.name,
    required this.productCount,
    this.colorKey = 'slate',
  });

  final String name;
  final int productCount;
  final String colorKey;
}

final _multiSpace = RegExp(r'\s+');

String normalizeCategoryName(String input) =>
    input.trim().replaceAll(_multiSpace, ' ');

/// Validates a new or renamed category name against [existing] categories
/// (case-insensitive). When renaming, pass [ignoreName] so keeping the same
/// name with different capitalization is allowed.
({String? value, CategoryValidationError? error}) validateCategoryName(
  String input,
  Iterable<String> existing, {
  String? ignoreName,
}) {
  final clean = normalizeCategoryName(input);
  if (clean.isEmpty) {
    return (value: null, error: CategoryValidationError.blankName);
  }
  final lower = clean.toLowerCase();
  final ignoredLower = ignoreName == null
      ? null
      : normalizeCategoryName(ignoreName).toLowerCase();

  for (final item in existing) {
    final existingLower = normalizeCategoryName(item).toLowerCase();
    if (existingLower == lower && existingLower != ignoredLower) {
      return (value: null, error: CategoryValidationError.duplicateName);
    }
  }
  return (value: clean, error: null);
}

/// Deduplicates [saved] categories and any non-empty [fromProducts] categories
/// case-insensitively (preferring the casing from [saved]) and sorts A-Z.
List<String> mergeCategoryNames(
  Iterable<String> saved,
  Iterable<String?> fromProducts,
) {
  final byKey = <String, String>{};
  void addIfValid(String? raw) {
    if (raw == null) return;
    final clean = normalizeCategoryName(raw);
    if (clean.isEmpty) return;
    final key = clean.toLowerCase();
    byKey.putIfAbsent(key, () => clean);
  }

  for (final s in saved) {
    addIfValid(s);
  }
  for (final p in fromProducts) {
    addIfValid(p);
  }

  final list = byKey.values.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return list;
}

/// Builds sorted [ProductCategorySummary] entries combining [saved] categories
/// with active [productCategories] counts and resolved [customColors].
List<ProductCategorySummary> buildCategorySummaries({
  required Iterable<String> saved,
  required Iterable<String?> productCategories,
  Map<String, String> customColors = const {},
}) {
  final names = mergeCategoryNames(saved, productCategories);
  final counts = <String, int>{};
  for (final raw in productCategories) {
    if (raw == null) continue;
    final clean = normalizeCategoryName(raw);
    if (clean.isEmpty) continue;
    final key = clean.toLowerCase();
    counts[key] = (counts[key] ?? 0) + 1;
  }
  return [
    for (final name in names)
      ProductCategorySummary(
        name: name,
        productCount: counts[name.toLowerCase()] ?? 0,
        colorKey: resolveCategoryColorKey(name, customColors: customColors),
      ),
  ];
}
