import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/catalog/domain/inventory_cost.dart';
import 'package:sari_pos/features/catalog/domain/stock_adjustment.dart';

void main() {
  test('partial shortage splits 2 covered @ ₱10 and 3 excess @ ₱15', () {
    const val = InventoryValuation(pieces: 2, knownValue: 2000);
    final split = splitSaleLineCost(
      valuation: val,
      piecesSold: 5,
      revenue: 7500,
    );

    expect(split.hasShortage, isTrue);
    expect(split.coveredPieces, 2);
    expect(split.coveredRevenue, 3000);
    expect(split.coveredCost, 2000);
    expect(split.coveredStatus, 'known');
    expect(split.shortagePieces, 3);
    expect(split.shortageRevenue, 4500);
    expect(split.stockValueDelta, -2000);
    expect(split.nextValuation.pieces, -3);
    expect(split.nextValuation.knownValue, 0);
  });

  test('loss adjustment validation requires reason and valid quantity', () {
    expect(
      validateLossAdjustmentInput(
        productId: 'p1',
        reason: null,
        quantityText: '2',
        currentAvailable: 5,
      ).error,
      StockAdjustmentValidationError.missingReason,
    );
    expect(
      validateLossAdjustmentInput(
        productId: 'p1',
        reason: StockAdjustmentReason.expired,
        quantityText: '1.5',
        currentAvailable: 5,
      ).error,
      StockAdjustmentValidationError.invalidQuantity,
    );
    expect(
      validateLossAdjustmentInput(
        productId: 'p1',
        reason: StockAdjustmentReason.damaged,
        quantityText: '6',
        currentAvailable: 5,
      ).error,
      StockAdjustmentValidationError.insufficientStockForLoss,
    );
    final ok = validateLossAdjustmentInput(
      productId: 'p1',
      reason: StockAdjustmentReason.missing,
      quantityText: '3',
      currentAvailable: 5,
      notes: '  shelf check  ',
    );
    expect(ok.error, isNull);
    expect(ok.value!.piecesDelta, -3);
    expect(ok.value!.notes, 'shelf check');
  });

  test(
    'count correction validation computes signed delta and rejects no-op',
    () {
      expect(
        validateCountCorrectionInput(
          productId: 'p1',
          newCountText: '5',
          currentAvailable: 5,
        ).error,
        StockAdjustmentValidationError.zeroChange,
      );
      expect(
        validateCountCorrectionInput(
          productId: 'p1',
          newCountText: '-1',
          currentAvailable: 5,
        ).error,
        StockAdjustmentValidationError.invalidQuantity,
      );
      final up = validateCountCorrectionInput(
        productId: 'p1',
        newCountText: '8',
        currentAvailable: 5,
      );
      expect(up.error, isNull);
      expect(up.value!.piecesDelta, 3);
      expect(up.value!.reason, StockAdjustmentReason.countCorrection);
    },
  );
}
