import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/money/domain/cash_and_expenses.dart';

void main() {
  test(
    'POS-013 expense validation requires amount and category, defaults cash',
    () {
      expect(
        validateExpenseInput(amountText: '', category: 'Utilities').error,
        ExpenseValidationError.invalidAmount,
      );
      expect(
        validateExpenseInput(amountText: '30', category: '  ').error,
        ExpenseValidationError.blankCategory,
      );
      final ok = validateExpenseInput(amountText: '30', category: 'Utilities');
      expect(ok.error, isNull);
      expect(ok.value!.amount, 3000);
      expect(ok.value!.method, 'cash');
      expect(ok.value!.notes, isNull);
    },
  );

  test('POS-014 drawer cash count distinguishes explicit zero from blank', () {
    expect(parseDrawerCashCount(''), isNull);
    expect(parseDrawerCashCount('   '), isNull);
    expect(parseDrawerCashCount('-5'), isNull);
    expect(parseDrawerCashCount('0'), 0);
    expect(parseDrawerCashCount('500'), 50000);
  });

  test(
    'POS-015 owner move validation checks amounts and stock availability',
    () {
      expect(
        validateOwnerCashMoveInput(
          kind: OwnerMoveKind.capitalIn,
          amountText: '0',
        ).error,
        OwnerMoveValidationError.invalidAmount,
      );
      expect(
        validatePersonalConsumptionInput(
          productId: 'p1',
          piecesText: '2',
          availablePieces: 1,
        ).error,
        OwnerMoveValidationError.insufficientStock,
      );
      final ok = validatePersonalConsumptionInput(
        productId: 'p1',
        piecesText: '1',
        availablePieces: 5,
      );
      expect(ok.error, isNull);
      expect(ok.value!.pieces, 1);
    },
  );
}
