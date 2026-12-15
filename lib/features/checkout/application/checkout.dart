import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../domain/quick_sale.dart';
import '../domain/sale.dart';
import 'sale_store.dart';

class Checkout extends ValueNotifier<Sale> {
  Checkout([this.store]) : super(Sale.empty());
  final SaleStore? store;
  String? _attempt;
  bool saving = false;
  bool get locked => _attempt != null;
  bool get canLeavePayment => !locked && !saving && !value.completed;
  SavedReceipt? lastReceipt;
  bool _disposed = false;

  @override
  set value(Sale next) {
    if (!locked) super.value = next;
  }

  @override
  void dispose() {
    _disposed = true;
    store?.close();
    super.dispose();
  }

  void reset() => value = Sale.empty();
  void add(Product product) => value = value.adjust(product);
  void remove(Product product) => value = value.adjust(product, remove: true);
  void addUnit(UnitSaleLine line) => value = value.adjustUnit(line);
  void removeUnit(UnitSaleLine line) =>
      value = value.adjustUnit(line, remove: true);
  void addQuick(QuickSaleLine line) => value = value.adjustQuick(line);
  void removeQuick(QuickSaleLine line) =>
      value = value.adjustQuick(line, remove: true);
  void selectMethod(PaymentMethod method) => value = value.selectMethod(method);
  void selectCustomer({required String id, required String nickname}) =>
      value = value.selectCustomer(id: id, nickname: nickname);
  void setSplitToUtang(bool split) => value = value.setSplitToUtang(split);
  void setPartialAmount(String amount) => value = value.enter(amount);
  void setReference(String reference) => value = value.setReference(reference);
  void setWalletVerified(bool verified) =>
      value = value.setWalletVerified(verified);
  void setShortageOverride(bool override) =>
      value = value.withShortageOverride(override);
  void setLimitOverride(bool override) =>
      value = value.withLimitOverride(override);
  void clearCash() => value = value.enter('').setWalletVerified(false);
  void exact() => value = value.exactAmount();
  void delete() {
    final cash = value.cash;
    if (cash.isNotEmpty) {
      value = value.enter(cash.substring(0, cash.length - 1));
    }
  }

  void key(String digit) {
    final previous = value.exact ? '' : value.cash;
    // Keep invalid decimals visible until corrected, never silently round cash.
    if (previous.length >= 18) {
      value = value.enter('${previous.substring(0, 18)}…');
      return;
    }
    value = value.enter(
      previous.isEmpty && digit == '.' ? '0.' : previous + digit,
    );
  }

  Future<bool> confirm() async {
    if (saving || !value.canConfirm) return false;
    saving = true;
    final draft = value;
    _attempt ??= const Uuid().v4();
    notifyListeners();
    try {
      lastReceipt = await store?.save(_attempt!, draft);
      _attempt = null;
      if (_disposed) return false;
      value = draft.confirm();
      return true;
    } on SaleConflict {
      _attempt = null;
      rethrow;
    } finally {
      // Unknown outcomes retain the frozen draft and ID for a safe retry.
      saving = false;
      if (!_disposed && !value.completed) notifyListeners();
    }
  }
}
