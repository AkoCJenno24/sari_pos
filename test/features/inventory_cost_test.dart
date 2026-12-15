import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/catalog/domain/inventory_cost.dart';

void main() {
  test('10,000 centavos across 12 single sales allocates 8x833 and 4x834', () {
    var valuation = const InventoryValuation(
      pieces: 0,
      knownValue: 0,
    ).afterReceipt(12, 10000);
    final allocations = <int>[];
    var totalAllocated = 0;

    for (var i = 0; i < 12; i++) {
      final cost = valuation.allocateSaleCost(1)!;
      allocations.add(cost);
      totalAllocated += cost;
      valuation = valuation.afterSale(1);
      expect(totalAllocated + (valuation.knownValue ?? 0), 10000);
    }

    expect(allocations.where((c) => c == 833).length, 8);
    expect(allocations.where((c) => c == 834).length, 4);
    expect(totalAllocated, 10000);
    expect(valuation.pieces, 0);
    expect(valuation.knownValue, 0);
  });

  test('moving average updates on receipt: 4 @ ₱10 + 6 @ ₱15 = 10 @ ₱13', () {
    var val = const InventoryValuation(
      pieces: 0,
      knownValue: 0,
    ).afterReceipt(10, 10000);
    expect(val.movingAveragePerPiece, 1000);

    val = val.afterSale(6);
    expect(val.pieces, 4);
    expect(val.knownValue, 4000);

    final warning = detectCostIncrease(
      productId: 'p1',
      baseUnitId: 'u1',
      productName: 'Sachet',
      currentSellingPrice: 1500,
      currentValuation: val,
      previousLatestCost: const CostFraction(costTotal: 10000, pieces: 10),
      receivedPieces: 6,
      receivedCostTotal: 9000,
    );
    expect(warning, isNotNull);
    expect(warning!.previousCostPerPiece, 1000);
    expect(warning.newCostPerPiece, 1500);
    expect(warning.movingAverageAfter, 1300);
    expect(warning.currentSellingPrice, 1500);

    val = val.afterReceipt(6, 9000);
    expect(val.pieces, 10);
    expect(val.knownValue, 13000);
    expect(val.movingAveragePerPiece, 1300);
  });

  test('fractional pack pieces and purchase quantities are rejected', () {
    expect(
      validatePackUnitInput(
        label: 'box',
        piecesPerUnitText: '2.5',
        priceText: '280',
      ).error,
      PackUnitValidationError.invalidPiecesPerUnit,
    );
    expect(
      validatePackUnitInput(
        label: 'box',
        piecesPerUnitText: '1',
        priceText: '280',
      ).error,
      PackUnitValidationError.invalidPiecesPerUnit,
    );
    expect(
      validatePackUnitInput(
        label: 'piece',
        piecesPerUnitText: '24',
        priceText: '280',
      ).error,
      PackUnitValidationError.reservedBaseLabel,
    );
    expect(
      validatePurchaseLineInput(
        unitId: 'u1',
        quantityText: '1.5',
        costText: '240',
      ).error,
      PurchaseLineValidationError.invalidQuantity,
    );
    expect(
      validatePurchaseLineInput(
        unitId: 'u1',
        quantityText: '0',
        costText: '240',
      ).error,
      PurchaseLineValidationError.invalidQuantity,
    );
    final validTotal = validatePurchaseLineInput(
      unitId: 'u1',
      quantityText: '12',
      costText: '100',
      costIsTotal: true,
    );
    expect(validTotal.error, isNull);
    expect(validTotal.value!.quantity, 12);
    expect(validTotal.value!.costTotal, 10000);
  });
}
