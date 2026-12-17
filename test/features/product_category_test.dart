import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/catalog/domain/product_category.dart';

void main() {
  test('validateCategoryName trims whitespace and rejects blank or duplicate names', () {
    final blank = validateCategoryName('   ', kDefaultProductCategories);
    expect(blank.value, isNull);
    expect(blank.error, CategoryValidationError.blankName);

    final dup = validateCategoryName('  drinks ', kDefaultProductCategories);
    expect(dup.value, isNull);
    expect(dup.error, CategoryValidationError.duplicateName);

    final allowedRenameCase = validateCategoryName(
      'DRINKS',
      kDefaultProductCategories,
      ignoreName: 'Drinks',
    );
    expect(allowedRenameCase.error, isNull);
    expect(allowedRenameCase.value, 'DRINKS');

    final fresh = validateCategoryName(
      '  Frozen   Goods ',
      kDefaultProductCategories,
    );
    expect(fresh.error, isNull);
    expect(fresh.value, 'Frozen Goods');
  });

  test('buildCategorySummaries merges product categories case-insensitively and counts products', () {
    final summaries = buildCategorySummaries(
      saved: const ['Drinks', 'Snacks'],
      productCategories: const ['drinks', 'Drinks', 'Bakery', null, '  '],
    );
    expect(summaries.map((s) => s.name).toList(), [
      'Bakery',
      'Drinks',
      'Snacks',
    ]);
    expect(summaries.firstWhere((s) => s.name == 'Drinks').productCount, 2);
    expect(summaries.firstWhere((s) => s.name == 'Bakery').productCount, 1);
    expect(summaries.firstWhere((s) => s.name == 'Snacks').productCount, 0);
  });
}
