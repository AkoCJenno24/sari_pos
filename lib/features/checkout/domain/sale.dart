import '../../../core/money.dart';

typedef Product = ({String name, int price});

class Sale {
  Sale._(this.items, this.total, this.cash, this.exact, this.completed);
  Sale.empty() : this._(const {}, 0, '', false, false);

  final Map<Product, int> items;
  final int total;
  final String cash;
  final bool exact;
  final bool completed;

  int get count => items.values.fold(0, (sum, q) => sum + q);
  int? get received => parseCash(cash);
  int? get balance => received == null ? null : received! - total;
  bool get canConfirm => !completed && items.isNotEmpty && (balance ?? -1) >= 0;

  Sale adjust(Product product, {bool remove = false}) {
    final q = items[product] ?? 0;
    if (completed || (remove && q == 0)) return this;
    if (product.price <= 0 ||
        (!remove && product.price > maxCentavos - total)) {
      throw RangeError('Invalid demo price or total');
    }
    final next = {...items, product: q + (remove ? -1 : 1)};
    if (next[product] == 0) next.remove(product);
    return Sale._(
      Map.unmodifiable(next),
      total + (remove ? -product.price : product.price),
      '',
      false,
      false,
    );
  }

  Sale enter(String value) =>
      completed ? this : Sale._(items, total, value, false, false);
  Sale exactAmount() => completed
      ? this
      : Sale._(items, total, decimalAmount(total), true, false);
  Sale confirm() => canConfirm ? Sale._(items, total, cash, exact, true) : this;
}
