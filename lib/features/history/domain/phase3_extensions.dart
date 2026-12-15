enum ArchiveConflict { inUseCannotDelete, unresolvedStock, unresolvedUtang }

enum RefundConflict { notFound, alreadySettled }

enum CostRevisionReason {
  lateSupplierReceipt,
  missingOpeningCost,
  costEntryError;

  String get code => switch (this) {
    CostRevisionReason.lateSupplierReceipt => 'late_supplier_receipt',
    CostRevisionReason.missingOpeningCost => 'missing_opening_cost',
    CostRevisionReason.costEntryError => 'cost_entry_error',
  };

  static CostRevisionReason fromCode(String code) => switch (code) {
    'late_supplier_receipt' => CostRevisionReason.lateSupplierReceipt,
    'missing_opening_cost' => CostRevisionReason.missingOpeningCost,
    'cost_entry_error' => CostRevisionReason.costEntryError,
    _ => throw ArgumentError('Unknown cost revision reason: $code'),
  };
}

enum ExpenseCorrectionReason {
  wrongAmount,
  wrongCategory,
  wrongMethod,
  duplicateEntry;

  String get code => switch (this) {
    ExpenseCorrectionReason.wrongAmount => 'wrong_amount',
    ExpenseCorrectionReason.wrongCategory => 'wrong_category',
    ExpenseCorrectionReason.wrongMethod => 'wrong_method',
    ExpenseCorrectionReason.duplicateEntry => 'duplicate_entry',
  };

  static ExpenseCorrectionReason fromCode(String code) => switch (code) {
    'wrong_amount' => ExpenseCorrectionReason.wrongAmount,
    'wrong_category' => ExpenseCorrectionReason.wrongCategory,
    'wrong_method' => ExpenseCorrectionReason.wrongMethod,
    'duplicate_entry' => ExpenseCorrectionReason.duplicateEntry,
    _ => throw ArgumentError('Unknown expense correction reason: $code'),
  };
}

class DigitalRefundRecord {
  const DigitalRefundRecord({
    required this.refundOperationId,
    required this.sequence,
    required this.customerId,
    required this.customerNickname,
    required this.method,
    required this.amountDue,
    required this.settled,
    this.settlementReference,
    required this.businessDate,
  });

  final String refundOperationId;
  final int sequence;
  final String customerId;
  final String customerNickname;
  final String method;
  final int amountDue;
  final bool settled;
  final String? settlementReference;
  final String businessDate;
}

class DigitalRefundSettlementInput {
  const DigitalRefundSettlementInput({
    required this.refundOperationId,
    this.reference,
  });

  final String refundOperationId;
  final String? reference;
}

class UnknownCostPartItem {
  const UnknownCostPartItem({
    required this.partId,
    required this.saleId,
    required this.saleSequence,
    required this.businessDate,
    required this.productName,
    required this.pieces,
    required this.revenue,
    required this.status,
  });

  final String partId;
  final String saleId;
  final int saleSequence;
  final String businessDate;
  final String productName;
  final int pieces;
  final int revenue;
  final String status;
}

class CostRevisionPreview {
  const CostRevisionPreview({
    required this.selectedCount,
    required this.totalPieces,
    required this.totalRevenue,
    required this.revisedTotalCost,
    required this.revisedGrossProfit,
  });

  final int selectedCount;
  final int totalPieces;
  final int totalRevenue;
  final int revisedTotalCost;
  final int revisedGrossProfit;
}

CostRevisionPreview previewHistoricalCostRevision({
  required List<UnknownCostPartItem> selectedParts,
  required int unitCostPerPiece,
}) {
  if (unitCostPerPiece < 0) {
    throw ArgumentError('Unit cost cannot be negative');
  }
  var totalPieces = 0;
  var totalRevenue = 0;
  var revisedTotalCost = 0;
  for (final part in selectedParts) {
    totalPieces += part.pieces;
    totalRevenue += part.revenue;
    revisedTotalCost += part.pieces * unitCostPerPiece;
  }
  return CostRevisionPreview(
    selectedCount: selectedParts.length,
    totalPieces: totalPieces,
    totalRevenue: totalRevenue,
    revisedTotalCost: revisedTotalCost,
    revisedGrossProfit: totalRevenue - revisedTotalCost,
  );
}

class CostRevisionInput {
  const CostRevisionInput({
    required this.partIds,
    required this.unitCostPerPiece,
    required this.reason,
    this.notes,
  });

  final List<String> partIds;
  final int unitCostPerPiece;
  final CostRevisionReason? reason;
  final String? notes;
}

class ExpenseCorrectionInput {
  const ExpenseCorrectionInput({
    required this.expenseOperationId,
    required this.reason,
    this.notes,
  });

  final String expenseOperationId;
  final ExpenseCorrectionReason? reason;
  final String? notes;
}
