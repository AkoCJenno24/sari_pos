import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/core/money.dart';
import 'package:sari_pos/features/checkout/domain/sale.dart';

void main() {
  test('decimal input preserves centavos and rejects unsafe amounts', () {
    for (final input in [
      '',
      ' ',
      '1.',
      '-1',
      '+45',
      'x',
      '1e2',
      '45.501',
      '1.0.1',
      '45,50',
      '90071992547409.92',
      '99999999999999999999999',
    ]) {
      expect(parseCash(input), isNull, reason: input);
    }
    expect(parseCash('45.5'), 4550);
    expect(parseCash('0.01'), 1);
    expect(parseCash('90071992547409.91'), maxCentavos);
    expect(pesos(5), '₱0.05');
    expect(decimalAmount(-125), '-1.25');
    expect(pesos(-125), '-₱1.25');
    expect(pesos(-50), '-₱0.50');
    expect(signedPesos(4500), '+₱45.00');
    expect(signedPesos(0), '₱0.00');
    expect(signedPesos(-20000), '-₱200.00');
    expect(pesos(99999), '₱999.99');
    expect(pesos(100000), '₱1,000.00');
    expect(pesos(1245050), '₱12,450.50');
    expect(pesos(-10000000), '-₱100,000.00');
    expect(signedPesos(125000), '+₱1,250.00');
    expect(decimalAmount(1245050), '12450.50');
    expect(decimalAmount(-10000000), '-100000.00');
  });
  test('cart and cash calculations use whole pieces and centavos', () {
    const coffee = (name: 'Coffee', price: 1300);
    const soap = (name: 'Soap', price: 1900);
    final empty = Sale.empty();
    expect(empty.enter('100').canConfirm, isFalse);
    final cart = empty.adjust(coffee).adjust(soap).adjust(coffee);
    expect(cart.total, 4500);
    expect(cart.count, 3);
    expect(cart.adjust(coffee, remove: true).total, 3200);
    expect(cart.enter('40').balance, -500);
    expect(cart.exactAmount().balance, 0);
    expect(cart.enter('45.50').balance, 50);
    expect(cart.enter('100').balance, 5500);
    for (final input in ['', '-100', '45.999', 'abc', '44.99']) {
      expect(cart.enter(input).confirm().completed, isFalse);
    }
    expect(
      () => cart.adjust((name: 'Overflow', price: maxCentavos)),
      throwsRangeError,
    );
  });
}
