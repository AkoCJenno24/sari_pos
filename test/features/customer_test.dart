import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/customers/domain/customer.dart';

void main() {
  test(
    'customer validation allows nickname-only and optional profile fields',
    () {
      expect(
        validateCustomerInput(nickname: '   ').error,
        CustomerValidationError.blankNickname,
      );
      expect(
        validateCustomerInput(
          nickname: 'Ate Nena',
          creditLimitText: '-10',
        ).error,
        CustomerValidationError.invalidCreditLimit,
      );

      final minimal = validateCustomerInput(nickname: '  Ate Nena  ');
      expect(minimal.error, isNull);
      expect(minimal.value!.nickname, 'Ate Nena');
      expect(minimal.value!.mobile, isNull);
      expect(minimal.value!.address, isNull);
      expect(minimal.value!.notes, isNull);
      expect(minimal.value!.creditLimit, isNull);

      final full = validateCustomerInput(
        nickname: 'Mang Jose',
        mobile: '09171234567',
        address: 'Purok 2',
        notes: 'Pays Friday',
        creditLimitText: '150',
      );
      expect(full.error, isNull);
      expect(full.value!.creditLimit, 15000);
      expect(full.value!.mobile, '09171234567');
    },
  );

  test('credit limit allows below and exact limit, warns above limit', () {
    final below = evaluateCreditLimit(
      currentBalance: 12000,
      addedDebt: 1000,
      creditLimit: 15000,
    );
    expect(below.exceedsLimit, isFalse);
    expect(below.exceededBy, 0);

    final exact = evaluateCreditLimit(
      currentBalance: 12000,
      addedDebt: 3000,
      creditLimit: 15000,
    );
    expect(exact.exceedsLimit, isFalse);
    expect(exact.proposedBalance, 15000);

    final above = evaluateCreditLimit(
      currentBalance: 12000,
      addedDebt: 5000,
      creditLimit: 15000,
    );
    expect(above.exceedsLimit, isTrue);
    expect(above.proposedBalance, 17000);
    expect(above.exceededBy, 2000);
  });

  test('debt correction requires a reason and cannot reduce below zero', () {
    expect(
      validateDebtCorrectionInput(
        customerId: 'c1',
        amountText: '50',
        reduceDebt: true,
        reason: null,
        currentBalance: 135000,
      ).error,
      DebtEntryValidationError.missingReason,
    );
    expect(
      validateDebtCorrectionInput(
        customerId: 'c1',
        amountText: '2000',
        reduceDebt: true,
        reason: DebtCorrectionReason.notebookOverstatement,
        currentBalance: 135000,
      ).error,
      DebtEntryValidationError.exceedsCurrentDebt,
    );
    final valid = validateDebtCorrectionInput(
      customerId: 'c1',
      amountText: '50',
      reduceDebt: true,
      reason: DebtCorrectionReason.notebookOverstatement,
      currentBalance: 135000,
    );
    expect(valid.error, isNull);
    expect(valid.value!.amountDelta, -5000);
  });

  test(
    'POS-012 cash repayment applies min(received, debt) and returns change',
    () {
      final calc = calculateCashRepayment(
        currentBalance: 18000,
        received: 20000,
      );
      expect(calc.applied, 18000);
      expect(calc.changeGiven, 2000);
      expect(calc.remainingBalance, 0);

      expect(
        validateRepaymentInput(
          customerId: 'c1',
          method: 'gcash',
          amountText: '100',
          currentBalance: 18000,
          walletVerified: false,
        ).error,
        RepaymentValidationError.walletNotVerified,
      );
      final walletOver = validateRepaymentInput(
        customerId: 'c1',
        method: 'maya',
        amountText: '200',
        currentBalance: 18000,
        walletVerified: true,
      );
      expect(walletOver.error, isNull);
      expect(walletOver.value!.received, 20000);
    },
  );
}
