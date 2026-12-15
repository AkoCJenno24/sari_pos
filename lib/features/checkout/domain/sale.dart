import '../../../core/money.dart';
import 'quick_sale.dart';

typedef Product = ({String name, int price});

class UnitSaleLine {
  const UnitSaleLine({
    required this.unitId,
    required this.productId,
    required this.productName,
    required this.unitLabel,
    required this.factor,
    required this.price,
  });

  final String unitId;
  final String productId;
  final String productName;
  final String unitLabel;
  final int factor;
  final int price;

  String get displayName =>
      factor == 1 ? productName : '$productName ($unitLabel)';

  @override
  bool operator ==(Object other) =>
      other is UnitSaleLine &&
      other.unitId == unitId &&
      other.productId == productId &&
      other.productName == productName &&
      other.unitLabel == unitLabel &&
      other.factor == factor &&
      other.price == price;

  @override
  int get hashCode =>
      Object.hash(unitId, productId, productName, unitLabel, factor, price);
}

enum PaymentMethod { cash, gcash, maya, utang }

class Sale {
  Sale._(
    this.items,
    this.unitItems,
    this.quickItems,
    this.total,
    this.cash,
    this.exact,
    this.completed, {
    this.method = PaymentMethod.cash,
    this.reference = '',
    this.walletVerified = false,
    this.shortageOverride = false,
    this.customerId,
    this.customerNickname,
    this.limitOverride = false,
    this.splitToUtang = false,
  });
  Sale.empty() : this._(const {}, const {}, const {}, 0, '', false, false);

  final Map<Product, int> items;
  final Map<UnitSaleLine, int> unitItems;
  final Map<QuickSaleLine, int> quickItems;
  final int total;
  final String cash;
  final bool exact;
  final bool completed;
  final PaymentMethod method;
  final String reference;
  final bool walletVerified;
  final bool shortageOverride;
  final String? customerId;
  final String? customerNickname;
  final bool limitOverride;
  final bool splitToUtang;

  bool get isEmpty => items.isEmpty && unitItems.isEmpty && quickItems.isEmpty;
  bool get isWallet =>
      method == PaymentMethod.gcash || method == PaymentMethod.maya;
  bool get isUtang => method == PaymentMethod.utang;
  bool get isPartialUtang => !isUtang && splitToUtang;
  bool get hasUtang => isUtang || isPartialUtang;
  int get count =>
      items.values.fold<int>(0, (sum, q) => sum + q) +
      unitItems.values.fold<int>(0, (sum, q) => sum + q) +
      quickItems.values.fold<int>(0, (sum, q) => sum + q);
  int? get received {
    if (isUtang) return 0;
    if (isPartialUtang) return parseCash(cash);
    if (isWallet) return total;
    return parseCash(cash);
  }

  int get paidNow {
    if (isUtang) return 0;
    if (isPartialUtang) {
      final r = received;
      return (r != null && r > 0 && r < total) ? r : 0;
    }
    return total;
  }

  int get utangAmount {
    if (isUtang) return total;
    if (isPartialUtang) {
      final r = received;
      return (r != null && r > 0 && r < total) ? total - r : 0;
    }
    return 0;
  }

  int? get balance {
    if (isUtang) return 0;
    if (isPartialUtang) return 0;
    if (isWallet) return 0;
    return received == null ? null : received! - total;
  }

  bool get canConfirm {
    if (completed || isEmpty) return false;
    if (isUtang) return customerId != null && customerId!.isNotEmpty;
    if (isPartialUtang) {
      final r = received;
      if (r == null || r <= 0 || r >= total) return false;
      if (customerId == null || customerId!.isEmpty) return false;
      if (isWallet && !walletVerified) return false;
      return true;
    }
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
      unitItems,
      quickItems,
      total + (remove ? -product.price : product.price),
      '',
      false,
      false,
      method: method,
      reference: reference,
      walletVerified: false,
      customerId: customerId,
      customerNickname: customerNickname,
    );
  }

  Sale adjustUnit(UnitSaleLine line, {bool remove = false}) {
    final q = unitItems[line] ?? 0;
    if (completed || (remove && q == 0)) return this;
    if (line.price <= 0 ||
        line.factor <= 0 ||
        (!remove && line.price > maxCentavos - total)) {
      throw RangeError('Invalid unit price or total');
    }
    final next = {...unitItems, line: q + (remove ? -1 : 1)};
    if (next[line] == 0) next.remove(line);
    return Sale._(
      items,
      Map.unmodifiable(next),
      quickItems,
      total + (remove ? -line.price : line.price),
      '',
      false,
      false,
      method: method,
      reference: reference,
      walletVerified: false,
      customerId: customerId,
      customerNickname: customerNickname,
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
      unitItems,
      Map.unmodifiable(next),
      total + (remove ? -line.price : line.price),
      '',
      false,
      false,
      method: method,
      reference: reference,
      walletVerified: false,
      customerId: customerId,
      customerNickname: customerNickname,
    );
  }

  Sale selectMethod(PaymentMethod next) => completed
      ? this
      : Sale._(
          items,
          unitItems,
          quickItems,
          total,
          '',
          false,
          false,
          method: next,
          reference: (next == PaymentMethod.gcash || next == PaymentMethod.maya)
              ? reference
              : '',
          walletVerified: false,
          customerId: next == PaymentMethod.utang ? customerId : null,
          customerNickname: next == PaymentMethod.utang
              ? customerNickname
              : null,
        );

  Sale selectCustomer({required String id, required String nickname}) =>
      completed
      ? this
      : Sale._(
          items,
          unitItems,
          quickItems,
          total,
          cash,
          exact,
          false,
          method: method,
          reference: reference,
          walletVerified: walletVerified,
          shortageOverride: shortageOverride,
          customerId: id,
          customerNickname: nickname,
          limitOverride: false,
          splitToUtang: splitToUtang,
        );

  Sale setSplitToUtang(bool value) => completed
      ? this
      : Sale._(
          items,
          unitItems,
          quickItems,
          total,
          cash,
          false,
          false,
          method: method,
          reference: reference,
          walletVerified: false,
          shortageOverride: shortageOverride,
          customerId: value ? customerId : null,
          customerNickname: value ? customerNickname : null,
          limitOverride: false,
          splitToUtang: method == PaymentMethod.utang ? false : value,
        );

  Sale setReference(String value) => completed
      ? this
      : Sale._(
          items,
          unitItems,
          quickItems,
          total,
          cash,
          exact,
          false,
          method: method,
          reference: value,
          walletVerified: walletVerified,
          shortageOverride: shortageOverride,
          customerId: customerId,
          customerNickname: customerNickname,
          limitOverride: limitOverride,
          splitToUtang: splitToUtang,
        );

  Sale setWalletVerified(bool value) => completed
      ? this
      : Sale._(
          items,
          unitItems,
          quickItems,
          total,
          cash,
          exact,
          false,
          method: method,
          reference: reference,
          walletVerified: value,
          shortageOverride: shortageOverride,
          customerId: customerId,
          customerNickname: customerNickname,
          limitOverride: limitOverride,
          splitToUtang: splitToUtang,
        );

  Sale withShortageOverride(bool value) => completed
      ? this
      : Sale._(
          items,
          unitItems,
          quickItems,
          total,
          cash,
          exact,
          false,
          method: method,
          reference: reference,
          walletVerified: walletVerified,
          shortageOverride: value,
          customerId: customerId,
          customerNickname: customerNickname,
          limitOverride: limitOverride,
          splitToUtang: splitToUtang,
        );

  Sale withLimitOverride(bool value) => completed
      ? this
      : Sale._(
          items,
          unitItems,
          quickItems,
          total,
          cash,
          exact,
          false,
          method: method,
          reference: reference,
          walletVerified: walletVerified,
          shortageOverride: shortageOverride,
          customerId: customerId,
          customerNickname: customerNickname,
          limitOverride: value,
          splitToUtang: splitToUtang,
        );

  Sale enter(String value) => completed
      ? this
      : Sale._(
          items,
          unitItems,
          quickItems,
          total,
          value,
          false,
          false,
          method: method,
          reference: reference,
          walletVerified: walletVerified,
          shortageOverride: shortageOverride,
          customerId: customerId,
          customerNickname: customerNickname,
          limitOverride: false,
          splitToUtang: splitToUtang,
        );
  Sale exactAmount() => completed
      ? this
      : Sale._(
          items,
          unitItems,
          quickItems,
          total,
          decimalAmount(total),
          true,
          false,
          method: method,
          reference: reference,
          walletVerified: walletVerified,
          shortageOverride: shortageOverride,
          customerId: customerId,
          customerNickname: customerNickname,
          limitOverride: false,
          splitToUtang: false,
        );
  Sale confirm() => canConfirm
      ? Sale._(
          items,
          unitItems,
          quickItems,
          total,
          cash,
          exact,
          true,
          method: method,
          reference: reference,
          walletVerified: walletVerified,
          shortageOverride: shortageOverride,
          customerId: customerId,
          customerNickname: customerNickname,
          limitOverride: limitOverride,
          splitToUtang: splitToUtang,
        )
      : this;
}
