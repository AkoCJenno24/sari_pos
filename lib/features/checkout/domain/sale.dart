import '../../../core/money.dart';
import 'quick_sale.dart';

typedef Product = ({String name, int price});

enum PaymentMethod { cash, gcash, maya }

class Sale {
  Sale._(
    this.items,
    this.quickItems,
    this.total,
    this.cash,
    this.exact,
    this.completed, {
    this.method = PaymentMethod.cash,
    this.reference = '',
    this.walletVerified = false,
  });
  Sale.empty() : this._(const {}, const {}, 0, '', false, false);

  final Map<Product, int> items;
  final Map<QuickSaleLine, int> quickItems;
  final int total;
  final String cash;
  final bool exact;
  final bool completed;
  final PaymentMethod method;
  final String reference;
  final bool walletVerified;

  bool get isEmpty => items.isEmpty && quickItems.isEmpty;
  bool get isWallet => method != PaymentMethod.cash;
  int get count =>
      items.values.fold(0, (sum, q) => sum + q) +
      quickItems.values.fold(0, (sum, q) => sum + q);
  int? get received => isWallet ? total : parseCash(cash);
  int? get balance => isWallet
      ? 0
      : received == null
      ? null
      : received! - total;
  bool get canConfirm {
    if (completed || isEmpty) return false;
    if (isWallet) return walletVerified;
    return (balance ?? -1) >= 0;
  }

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
      quickItems,
      total + (remove ? -product.price : product.price),
      '',
      false,
      false,
      method: method,
      reference: reference,
      walletVerified: false,
    );
  }

  Sale adjustQuick(QuickSaleLine line, {bool remove = false}) {
    final q = quickItems[line] ?? 0;
    if (completed || (remove && q == 0)) return this;
    if (line.price <= 0 || (!remove && line.price > maxCentavos - total)) {
      throw RangeError('Invalid quick sale price or total');
    }
    if (!remove &&
        line.cost != null &&
        line.cost! > 0 &&
        (q + 1) > maxCentavos ~/ line.cost!) {
      throw RangeError('Quick sale cost overflow');
    }
    final next = {...quickItems, line: q + (remove ? -1 : 1)};
    if (next[line] == 0) next.remove(line);
    return Sale._(
      items,
      Map.unmodifiable(next),
      total + (remove ? -line.price : line.price),
      '',
      false,
      false,
      method: method,
      reference: reference,
      walletVerified: false,
    );
  }

  Sale selectMethod(PaymentMethod next) => completed
      ? this
      : Sale._(
          items,
          quickItems,
          total,
          '',
          false,
          false,
          method: next,
          reference: next == PaymentMethod.cash ? '' : reference,
          walletVerified: false,
        );

  Sale setReference(String value) => completed
      ? this
      : Sale._(
          items,
          quickItems,
          total,
          cash,
          exact,
          false,
          method: method,
          reference: value,
          walletVerified: walletVerified,
        );

  Sale setWalletVerified(bool value) => completed
      ? this
      : Sale._(
          items,
          quickItems,
          total,
          cash,
          exact,
          false,
          method: method,
          reference: reference,
          walletVerified: value,
        );

  Sale enter(String value) => completed
      ? this
      : Sale._(
          items,
          quickItems,
          total,
          value,
          false,
          false,
          method: method,
          reference: reference,
          walletVerified: walletVerified,
        );
  Sale exactAmount() => completed
      ? this
      : Sale._(
          items,
          quickItems,
          total,
          decimalAmount(total),
          true,
          false,
          method: method,
          reference: reference,
          walletVerified: walletVerified,
        );
  Sale confirm() => canConfirm
      ? Sale._(
          items,
          quickItems,
          total,
          cash,
          exact,
          true,
          method: method,
          reference: reference,
          walletVerified: walletVerified,
        )
      : this;
}
