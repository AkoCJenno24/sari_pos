enum SaleCorrectionConflict {
  notASale,
  alreadyVoided,
  hasReturns,
  exceedsReturnableQuantity,
  emptyReturn,
}

enum VoidSaleReason {
  wrongItems,
  wrongQuantity,
  wrongPayment,
  customerCancelled;

  String get code => switch (this) {
    VoidSaleReason.wrongItems => 'wrong_items',
    VoidSaleReason.wrongQuantity => 'wrong_quantity',
    VoidSaleReason.wrongPayment => 'wrong_payment',
    VoidSaleReason.customerCancelled => 'customer_cancelled',
  };

  static VoidSaleReason fromCode(String code) => switch (code) {
    'wrong_items' => VoidSaleReason.wrongItems,
    'wrong_quantity' => VoidSaleReason.wrongQuantity,
    'wrong_payment' => VoidSaleReason.wrongPayment,
    'customer_cancelled' => VoidSaleReason.customerCancelled,
    _ => throw ArgumentError('Unknown void reason: $code'),
  };
}

enum ReturnItemReason {
  damaged,
  expired,
  wrongItem,
  customerChangedMind;

  String get code => switch (this) {
    ReturnItemReason.damaged => 'damaged',
    ReturnItemReason.expired => 'expired',
    ReturnItemReason.wrongItem => 'wrong_item',
    ReturnItemReason.customerChangedMind => 'customer_changed_mind',
  };

  static ReturnItemReason fromCode(String code) => switch (code) {
    'damaged' => ReturnItemReason.damaged,
    'expired' => ReturnItemReason.expired,
    'wrong_item' => ReturnItemReason.wrongItem,
    'customer_changed_mind' => ReturnItemReason.customerChangedMind,
    _ => throw ArgumentError('Unknown return reason: $code'),
  };
}

class VoidSaleInput {
  const VoidSaleInput({
    required this.saleOperationId,
    required this.reason,
    this.notes,
  });

  final String saleOperationId;
  final VoidSaleReason reason;
  final String? notes;
}

class ReturnLineInput {
  const ReturnLineInput({
    required this.saleLineId,
    required this.quantity,
    required this.reason,
    required this.resalable,
  });

  final String saleLineId;
  final int quantity;
  final ReturnItemReason reason;
  final bool resalable;
}

class ReturnSaleInput {
  const ReturnSaleInput({
    required this.saleOperationId,
    required this.lines,
    this.payCashRefundNow = true,
    this.notes,
  });

  final String saleOperationId;
  final List<ReturnLineInput> lines;
  final bool payCashRefundNow;
  final String? notes;
}

class ReturnSettlement {
  const ReturnSettlement({
    required this.returnTotal,
    required this.debtApplied,
    required this.refundDue,
  });

  final int returnTotal;
  final int debtApplied;
  final int refundDue;
}

/// Settles an accepted merchandise return against the customer's current total
/// outstanding debt first, refunding any remaining excess.
ReturnSettlement settleReturnAgainstDebt({
  required int returnTotal,
  required int currentCustomerBalance,
}) {
  if (returnTotal <= 0) {
    throw ArgumentError('Return total must be positive');
  }
  final positiveDebt = currentCustomerBalance > 0 ? currentCustomerBalance : 0;
  final debtApplied = returnTotal < positiveDebt ? returnTotal : positiveDebt;
  return ReturnSettlement(
    returnTotal: returnTotal,
    debtApplied: debtApplied,
    refundDue: returnTotal - debtApplied,
  );
}

class SavedReturn {
  const SavedReturn({
    required this.operationId,
    required this.sequence,
    required this.saleId,
    required this.total,
    required this.debtApplied,
    required this.refundDue,
    required this.cashRefunded,
  });

  final String operationId;
  final int sequence;
  final String saleId;
  final int total;
  final int debtApplied;
  final int refundDue;
  final int cashRefunded;
}

class SaleLineDetail {
  const SaleLineDetail({
    required this.id,
    required this.productName,
    required this.unitLabel,
    required this.factor,
    required this.quantity,
    required this.returnedQuantity,
    required this.unitPrice,
  });

  final String id;
  final String productName;
  final String unitLabel;
  final int factor;
  final int quantity;
  final int returnedQuantity;
  final int unitPrice;

  int get remainingReturnable => quantity - returnedQuantity;
}

class SaleDetailRecord {
  const SaleDetailRecord({
    required this.saleId,
    required this.sequence,
    required this.businessDate,
    required this.total,
    required this.isVoided,
    this.customerId,
    this.customerNickname,
    this.paymentMethod,
    required this.lines,
  });

  final String saleId;
  final int sequence;
  final String businessDate;
  final int total;
  final bool isVoided;
  final String? customerId;
  final String? customerNickname;
  final String? paymentMethod;
  final List<SaleLineDetail> lines;

  bool get canReturn =>
      !isVoided && lines.any((l) => l.remainingReturnable > 0);
}

class FinancialHistoryEntry {
  const FinancialHistoryEntry({
    required this.operationId,
    required this.sequence,
    required this.kind,
    required this.businessDate,
    required this.recordedAt,
    required this.title,
    required this.summary,
    this.amount,
    this.reasonCode,
    this.notes,
    this.referencesSequence,
    this.isVoided = false,
  });

  final String operationId;
  final int sequence;
  final String kind;
  final String businessDate;
  final int recordedAt;
  final String title;
  final String summary;
  final int? amount;
  final String? reasonCode;
  final String? notes;
  final int? referencesSequence;
  final bool isVoided;

  bool get isCorrection =>
      isVoided ||
      kind == 'sale_void' ||
      kind == 'sale_return' ||
      kind == 'repayment_reversal' ||
      kind == 'expense_correction' ||
      kind == 'cost_revision' ||
      kind == 'debt_correction' ||
      kind == 'stock_adjustment';

  bool get isMoneyMovement =>
      kind == 'expense' ||
      kind == 'expense_correction' ||
      kind == 'purchase' ||
      kind == 'repayment' ||
      kind == 'repayment_reversal' ||
      kind == 'owner_move' ||
      kind == 'day_count' ||
      kind == 'refund_settlement';
}

enum HistoryFilter { all, sales, corrections, money }

List<FinancialHistoryEntry> filterHistoryEntries(
  List<FinancialHistoryEntry> entries,
  HistoryFilter filter,
) => switch (filter) {
  HistoryFilter.all => List.of(entries),
  HistoryFilter.sales => entries.where((e) => e.kind == 'sale').toList(),
  HistoryFilter.corrections => entries.where((e) => e.isCorrection).toList(),
  HistoryFilter.money => entries.where((e) => e.isMoneyMovement).toList(),
};

class HistoryDayGroup {
  const HistoryDayGroup({required this.businessDate, required this.entries});

  final String businessDate;
  final List<FinancialHistoryEntry> entries;
}

/// Groups [entries] by [FinancialHistoryEntry.businessDate] while preserving
/// their existing display order (newest-first).
List<HistoryDayGroup> groupHistoryByDay(List<FinancialHistoryEntry> entries) {
  final groups = <HistoryDayGroup>[];
  final byDate = <String, List<FinancialHistoryEntry>>{};
  for (final e in entries) {
    final list = byDate.putIfAbsent(e.businessDate, () {
      final bucket = <FinancialHistoryEntry>[];
      groups.add(
        HistoryDayGroup(businessDate: e.businessDate, entries: bucket),
      );
      return bucket;
    });
    list.add(e);
  }
  return groups;
}
