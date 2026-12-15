import '../../../core/money.dart';
import 'inventory_cost.dart';

enum StockAdjustmentReason {
  expired,
  damaged,
  missing,
  countCorrection;

  String get code => switch (this) {
    StockAdjustmentReason.expired => 'expired',
    StockAdjustmentReason.damaged => 'damaged',
    StockAdjustmentReason.missing => 'missing',
    StockAdjustmentReason.countCorrection => 'count_correction',
  };

  bool get isLoss => this != StockAdjustmentReason.countCorrection;

  static StockAdjustmentReason fromCode(String code) => switch (code) {
    'expired' => StockAdjustmentReason.expired,
    'damaged' => StockAdjustmentReason.damaged,
    'missing' => StockAdjustmentReason.missing,
    'count_correction' => StockAdjustmentReason.countCorrection,
    _ => throw ArgumentError('Unknown adjustment reason: $code'),
  };
}

enum StockAdjustmentValidationError {
  missingReason,
  invalidQuantity,
  zeroChange,
  insufficientStockForLoss,
}

class StockAdjustmentInput {
  const StockAdjustmentInput({
    required this.productId,
    required this.reason,
    required this.piecesDelta,
    this.notes,
  });

  final String productId;
  final StockAdjustmentReason reason;
  final int piecesDelta;
  final String? notes;
}

class StockAdjustmentRecord {
  const StockAdjustmentRecord({
    required this.operationId,
    required this.sequence,
    required this.productId,
    required this.productName,
    required this.reason,
    required this.piecesDelta,
    this.valueDelta,
    this.notes,
    required this.businessDate,
    required this.recordedAt,
  });

  final String operationId;
  final int sequence;
  final String productId;
  final String productName;
  final StockAdjustmentReason reason;
  final int piecesDelta;
  final int? valueDelta;
  final String? notes;
  final String businessDate;
  final int recordedAt;

  int get lossAmount =>
      reason.isLoss && valueDelta != null && valueDelta! < 0 ? -valueDelta! : 0;
}

class ShortageItem {
  const ShortageItem({
    required this.productId,
    required this.productName,
    required this.available,
    required this.requested,
  });

  final String productId;
  final String productName;
  final int available;
  final int requested;

  int get resultingStock => available - requested;
}

class SaleCostSplit {
  const SaleCostSplit({
    required this.coveredPieces,
    required this.coveredRevenue,
    required this.coveredCost,
    required this.coveredStatus,
    required this.shortagePieces,
    required this.shortageRevenue,
    required this.nextValuation,
  });

  final int coveredPieces;
  final int coveredRevenue;
  final int? coveredCost;
  final String coveredStatus; // 'known' or 'unknown'
  final int shortagePieces;
  final int shortageRevenue;
  final InventoryValuation nextValuation;

  bool get hasShortage => shortagePieces > 0;
  int? get stockValueDelta =>
      coveredPieces > 0 && coveredCost != null ? -coveredCost! : null;
}

/// Splits a tracked sale line into covered and shortage cost parts.
/// Preserves known cost on covered units and marks excess units as `'shortage'`
/// with `null` cost so revenue is included in sales and flagged as missing cost.
SaleCostSplit splitSaleLineCost({
  required InventoryValuation valuation,
  required int piecesSold,
  required int revenue,
}) {
  if (piecesSold <= 0 || revenue < 0) {
    throw ArgumentError('Invalid piecesSold or revenue');
  }
  final availablePositive = valuation.pieces > 0 ? valuation.pieces : 0;
  final coveredPieces = piecesSold <= availablePositive
      ? piecesSold
      : availablePositive;
  final shortagePieces = piecesSold - coveredPieces;

  final coveredRevenue = coveredPieces == piecesSold
      ? revenue
      : coveredPieces == 0
      ? 0
      : (BigInt.from(revenue) *
                BigInt.from(coveredPieces) ~/
                BigInt.from(piecesSold))
            .toInt();
  final shortageRevenue = revenue - coveredRevenue;

  int? coveredCost;
  var coveredStatus = 'unknown';
  if (coveredPieces > 0 && valuation.hasKnownCost) {
    coveredCost = valuation.allocateSaleCost(coveredPieces);
    if (coveredCost != null) coveredStatus = 'known';
  }

  final nextPieces = valuation.pieces - piecesSold;
  final InventoryValuation nextValuation;
  if (nextPieces <= 0) {
    nextValuation = InventoryValuation(pieces: nextPieces, knownValue: 0);
  } else if (coveredCost != null && valuation.knownValue != null) {
    nextValuation = InventoryValuation(
      pieces: nextPieces,
      knownValue: valuation.knownValue! - coveredCost,
    );
  } else {
    nextValuation = InventoryValuation(pieces: nextPieces);
  }

  return SaleCostSplit(
    coveredPieces: coveredPieces,
    coveredRevenue: coveredRevenue,
    coveredCost: coveredCost,
    coveredStatus: coveredStatus,
    shortagePieces: shortagePieces,
    shortageRevenue: shortageRevenue,
    nextValuation: nextValuation,
  );
}

final _wholeNumber = RegExp(r'^[0-9]+$');

int? _parseNonNegativeWhole(String input) {
  final trimmed = input.trim();
  if (!_wholeNumber.hasMatch(trimmed)) return null;
  final value = int.tryParse(trimmed);
  return value != null && value <= maxCentavos ? value : null;
}

({StockAdjustmentInput? value, StockAdjustmentValidationError? error})
validateLossAdjustmentInput({
  required String productId,
  required StockAdjustmentReason? reason,
  required String quantityText,
  required int currentAvailable,
  String notes = '',
}) {
  if (reason == null || !reason.isLoss) {
    return (value: null, error: StockAdjustmentValidationError.missingReason);
  }
  final qty = parsePositiveWhole(quantityText);
  if (qty == null) {
    return (value: null, error: StockAdjustmentValidationError.invalidQuantity);
  }
  if (qty > currentAvailable) {
    return (
      value: null,
      error: StockAdjustmentValidationError.insufficientStockForLoss,
    );
  }
  final cleanNotes = notes.trim();
  return (
    value: StockAdjustmentInput(
      productId: productId,
      reason: reason,
      piecesDelta: -qty,
      notes: cleanNotes.isEmpty ? null : cleanNotes,
    ),
    error: null,
  );
}

({StockAdjustmentInput? value, StockAdjustmentValidationError? error})
validateCountCorrectionInput({
  required String productId,
  required String newCountText,
  required int currentAvailable,
  String notes = '',
}) {
  final target = _parseNonNegativeWhole(newCountText);
  if (target == null) {
    return (value: null, error: StockAdjustmentValidationError.invalidQuantity);
  }
  final delta = target - currentAvailable;
  if (delta == 0) {
    return (value: null, error: StockAdjustmentValidationError.zeroChange);
  }
  final cleanNotes = notes.trim();
  return (
    value: StockAdjustmentInput(
      productId: productId,
      reason: StockAdjustmentReason.countCorrection,
      piecesDelta: delta,
      notes: cleanNotes.isEmpty ? null : cleanNotes,
    ),
    error: null,
  );
}
