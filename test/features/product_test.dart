import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';

void main() {
  test(
    'product validation enforces required name, price and opening stock',
    () {
      expect(
        validateProductInput(
          name: '   ',
          priceText: '15',
          tracked: false,
        ).error,
        ProductValidationError.blankName,
      );
      expect(
        validateProductInput(
          name: 'Vinegar',
          priceText: '0',
          tracked: false,
        ).error,
        ProductValidationError.invalidPrice,
      );
      expect(
        validateProductInput(
          name: 'Vinegar',
          priceText: '15.505',
          tracked: false,
        ).error,
        ProductValidationError.invalidPrice,
      );

      final untracked = validateProductInput(
        name: '  Sardines  ',
        priceText: '25.50',
        tracked: false,
      );
      expect(untracked.error, isNull);
      expect(untracked.value!.name, 'Sardines');
      expect(untracked.value!.price, 2550);
      expect(untracked.value!.tracked, isFalse);
      expect(untracked.value!.openingStock, isNull);

      expect(
        validateProductInput(
          name: 'Sardines',
          priceText: '25',
          tracked: true,
          openingStockText: '',
        ).error,
        ProductValidationError.missingOpeningStock,
      );
      expect(
        validateProductInput(
          name: 'Sardines',
          priceText: '25',
          tracked: true,
          openingStockText: '2.5',
        ).error,
        ProductValidationError.invalidOpeningStock,
      );
      expect(
        validateProductInput(
          name: 'Sardines',
          priceText: '25',
          tracked: true,
          openingStockText: '10',
          lowStockThresholdText: '-1',
        ).error,
        ProductValidationError.invalidThreshold,
      );

      final tracked = validateProductInput(
        name: 'Sardines',
        priceText: '25',
        tracked: true,
        openingStockText: '4',
        category: ' Canned ',
        favorite: true,
        imageKey: 'canned',
        lowStockThresholdText: '5',
        barcode: ' 4800012345678 ',
      );
      expect(tracked.error, isNull);
      expect(tracked.value!.openingStock, 4);
      expect(tracked.value!.lowStockThreshold, 5);
      expect(tracked.value!.category, 'Canned');
      expect(tracked.value!.barcode, '4800012345678');
      expect(tracked.value!.favorite, isTrue);
    },
  );

  test('low-stock flag applies only to tracked products below threshold', () {
    const below = StoreProduct(
      id: '1',
      unitId: 'u1',
      name: 'Sardines',
      price: 2500,
      tracked: true,
      available: 4,
      lowStockThreshold: 5,
    );
    const atThreshold = StoreProduct(
      id: '2',
      unitId: 'u2',
      name: 'Noodles',
      price: 1500,
      tracked: true,
      available: 5,
      lowStockThreshold: 5,
    );
    const untracked = StoreProduct(
      id: '3',
      unitId: 'u3',
      name: 'Ice',
      price: 500,
      tracked: false,
      available: 0,
      lowStockThreshold: 5,
    );
    expect(below.isLowStock, isTrue);
    expect(atThreshold.isLowStock, isFalse);
    expect(untracked.isLowStock, isFalse);
  });
}
