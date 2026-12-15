import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/checkout/application/checkout.dart';
import 'package:sari_pos/features/checkout/data/catalog.dart';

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
}
