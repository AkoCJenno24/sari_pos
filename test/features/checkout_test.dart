import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/checkout/application/checkout.dart';
import 'package:sari_pos/features/checkout/data/catalog.dart';
import 'package:sari_pos/features/checkout/domain/quick_sale.dart';
import 'package:sari_pos/features/checkout/domain/sale.dart';

void main() {
  test('one completion freezes the receipt until reset', () async {
    final checkout = Checkout();
    addTearDown(checkout.dispose);
    checkout.add(catalog.first);
    checkout.exact();
    checkout.add(catalog.last);
    expect(checkout.value.cash, isEmpty);
    expect(await checkout.confirm(), isFalse);
    checkout.exact();
    checkout.key('5');
    expect(checkout.value.cash, '5');
    checkout.key('0');
    var completions = 0;
    checkout.addListener(() {
      if (checkout.value.completed) completions++;
    });
    expect(await checkout.confirm(), isTrue);
    final receipt = checkout.value;
    expect(await checkout.confirm(), isFalse);
    checkout.delete();
    checkout.remove(catalog.first);
    expect(checkout.value, same(receipt));
    expect(completions, 1);
    checkout.reset();
    expect(checkout.value.count, 0);
    expect(checkout.value.cash, isEmpty);
  });

  test('POS-006 quick sale requires price and accepts blank name and cost', () {
    expect(
      validateQuickSaleInput(id: 'q1', priceText: '').error,
      QuickSaleValidationError.invalidPrice,
    );
    expect(
      validateQuickSaleInput(id: 'q1', priceText: '0').error,
      QuickSaleValidationError.invalidPrice,
    );
    expect(
      validateQuickSaleInput(
        id: 'q1',
        priceText: '50',
        costText: '12.345',
      ).error,
      QuickSaleValidationError.invalidCost,
    );

    final blankOptional = validateQuickSaleInput(id: 'q1', priceText: '200');
    expect(blankOptional.error, isNull);
    expect(blankOptional.value!.price, 20000);
    expect(blankOptional.value!.name, isNull);
    expect(blankOptional.value!.cost, isNull);

    final withCost = validateQuickSaleInput(
      id: 'q2',
      priceText: '250',
      name: '  Bread  ',
      costText: '195',
    );
    expect(withCost.error, isNull);
    expect(withCost.value!.name, 'Bread');
    expect(withCost.value!.cost, 19500);

    final checkout = Checkout();
    addTearDown(checkout.dispose);
    checkout.addQuick(blankOptional.value!);
    checkout.addQuick(withCost.value!);
    expect(checkout.value.count, 2);
    expect(checkout.value.total, 45000);
    checkout.removeQuick(blankOptional.value!);
    expect(checkout.value.count, 1);
    expect(checkout.value.total, 25000);
  });

  test(
    'POS-008 wallet payment requires owner verification and resets on edits',
    () {
      final checkout = Checkout();
      addTearDown(checkout.dispose);
      checkout.add(catalog.first);
      checkout.selectMethod(PaymentMethod.gcash);
      expect(checkout.value.isWallet, isTrue);
      expect(checkout.value.balance, 0);
      expect(checkout.value.canConfirm, isFalse);

      checkout.setWalletVerified(true);
      expect(checkout.value.canConfirm, isTrue);

      // Editing the cart invalidates prior wallet confirmation.
      checkout.add(catalog.last);
      expect(checkout.value.walletVerified, isFalse);
      expect(checkout.value.canConfirm, isFalse);

      checkout.selectMethod(PaymentMethod.maya);
      checkout.setReference('MAYA-77');
      checkout.setWalletVerified(true);
      expect(checkout.value.canConfirm, isTrue);
      expect(checkout.value.reference, 'MAYA-77');
    },
  );

  test(
    'POS-008 wallet payment requires owner verification and resets on edits',
    () {
      final checkout = Checkout();
      addTearDown(checkout.dispose);
      checkout.add(catalog.first);
      checkout.selectMethod(PaymentMethod.gcash);
      expect(checkout.value.isWallet, isTrue);
      expect(checkout.value.balance, 0);
      expect(checkout.value.canConfirm, isFalse);

      checkout.setWalletVerified(true);
      expect(checkout.value.canConfirm, isTrue);

      // Editing the cart invalidates prior wallet confirmation.
      checkout.add(catalog.last);
      expect(checkout.value.walletVerified, isFalse);
      expect(checkout.value.canConfirm, isFalse);

      checkout.selectMethod(PaymentMethod.maya);
      checkout.setReference('MAYA-77');
      checkout.setWalletVerified(true);
      expect(checkout.value.canConfirm, isTrue);
      expect(checkout.value.reference, 'MAYA-77');
    },
  );
}
