import '../../../core/money.dart';
import '../../checkout/domain/sale.dart';

class StockLedgerEntry {
  const StockLedgerEntry({required this.piecesDelta, this.valueDelta});

  final int piecesDelta;
  final int? valueDelta;
}

class InventoryValuation {
  const InventoryValuation({required this.pieces, this.knownValue});

  final int pieces;
  final int? knownValue;

  bool get hasKnownCost => pieces > 0 && knownValue != null;

  /// Rounded display average in centavos per base piece.
  /// Never multiply this rounded value back into inventory valuation.
  int? get movingAveragePerPiece {
    if (pieces <= 0 || knownValue == null) return null;
    return ((BigInt.from(knownValue!) + BigInt.from(pieces ~/ 2)) ~/
            BigInt.from(pieces))
        .toInt();
  }

  static InventoryValuation fromLedger(Iterable<StockLedgerEntry> entries) {
    var q = 0;
    int? v = 0;
    for (final entry in entries) {
      final nextQ = q + entry.piecesDelta;
      if (nextQ <= 0) {
        q = nextQ;
        v = 0;
        continue;
      }
      if (entry.piecesDelta > 0) {
        if (q == 0) {
          v = entry.valueDelta;
        } else if (q < 0) {
          // Recovering from negative stock: valuation policy remains conservative.
          v = null;
        } else {
          v = (v != null && entry.valueDelta != null)
              ? v + entry.valueDelta!
              : null;
        }
      } else if (entry.piecesDelta < 0) {
        v = (v != null && entry.valueDelta != null)
            ? v + entry.valueDelta!
            : null;
      }
      q = nextQ;
    }
    return InventoryValuation(pieces: q, knownValue: q > 0 ? v : 0);
  }

  /// Allocates whole centavos for [piecesSold] covered pieces using integer
  /// floor division `(V * k) ~/ Q`. The final sale takes the exact remainder.
  int? allocateSaleCost(int piecesSold) {
    if (piecesSold <= 0) {
      throw ArgumentError.value(piecesSold, 'piecesSold', 'Must be positive');
    }
    if (knownValue == null || pieces <= 0 || piecesSold > pieces) return null;
    final allocated =
        (BigInt.from(knownValue!) * BigInt.from(piecesSold)) ~/
        BigInt.from(pieces);
    return allocated.toInt();
  }

  InventoryValuation afterSale(int piecesSold) {
    final allocated = allocateSaleCost(piecesSold);
    final nextPieces = pieces - piecesSold;
    if (nextPieces <= 0) {
      return InventoryValuation(pieces: nextPieces, knownValue: 0);
    }
    if (allocated == null || knownValue == null) {
      return InventoryValuation(pieces: nextPieces);
    }
    return InventoryValuation(
      pieces: nextPieces,
      knownValue: knownValue! - allocated,
    );
  }

  InventoryValuation afterReceipt(int piecesAdded, int costTotal) {
    if (piecesAdded <= 0 || costTotal < 0) {
      throw ArgumentError('Invalid receipt quantity or cost');
    }
    final nextPieces = pieces + piecesAdded;
    if (nextPieces <= 0) {
      return InventoryValuation(pieces: nextPieces, knownValue: 0);
    }
    if (pieces == 0) {
      return InventoryValuation(pieces: nextPieces, knownValue: costTotal);
    }
    if (pieces < 0) {
      return InventoryValuation(pieces: nextPieces);
    }
    return InventoryValuation(
      pieces: nextPieces,
      knownValue: knownValue != null ? knownValue! + costTotal : null,
    );
  }
}

class CostFraction {
  const CostFraction({required this.costTotal, required this.pieces});

  final int costTotal;
  final int pieces;

  int get roundedPerPiece =>
      ((BigInt.from(costTotal) + BigInt.from(pieces ~/ 2)) ~/
              BigInt.from(pieces))
          .toInt();

  bool isGreaterThan(CostFraction other) =>
      BigInt.from(costTotal) * BigInt.from(other.pieces) >
      BigInt.from(other.costTotal) * BigInt.from(pieces);
}

class CostIncreaseWarning {
  const CostIncreaseWarning({
    required this.productId,
    required this.baseUnitId,
    required this.productName,
    required this.previousCostPerPiece,
    required this.newCostPerPiece,
    required this.movingAverageAfter,
    required this.currentSellingPrice,
  });

  final String productId;
  final String baseUnitId;
  final String productName;
  final int previousCostPerPiece;
  final int newCostPerPiece;
  final int? movingAverageAfter;
  final int currentSellingPrice;
}

CostIncreaseWarning? detectCostIncrease({
  required String productId,
  required String baseUnitId,
  required String productName,
  required int currentSellingPrice,
  required InventoryValuation currentValuation,
  required CostFraction? previousLatestCost,
  required int receivedPieces,
  required int receivedCostTotal,
}) {
  if (previousLatestCost == null || receivedPieces <= 0) return null;
  final incoming = CostFraction(
    costTotal: receivedCostTotal,
    pieces: receivedPieces,
  );
  if (!incoming.isGreaterThan(previousLatestCost)) return null;
  final after = currentValuation.afterReceipt(
    receivedPieces,
    receivedCostTotal,
  );
  return CostIncreaseWarning(
    productId: productId,
    baseUnitId: baseUnitId,
    productName: productName,
    previousCostPerPiece: previousLatestCost.roundedPerPiece,
    newCostPerPiece: incoming.roundedPerPiece,
    movingAverageAfter: after.movingAveragePerPiece,
    currentSellingPrice: currentSellingPrice,
  );
}

enum PackUnitValidationError {
  blankLabel,
  reservedBaseLabel,
  invalidPiecesPerUnit,
  invalidPrice,
}

class NewPackUnitInput {
  const NewPackUnitInput({
    required this.label,
    required this.piecesPerUnit,
    required this.price,
    this.barcode,
  });

  final String label;
  final int piecesPerUnit;
  final int price;
  final String? barcode;
}

final _positiveWhole = RegExp(r'^[0-9]+$');

int? parsePositiveWhole(String input) {
  final trimmed = input.trim();
  if (!_positiveWhole.hasMatch(trimmed)) return null;
  final value = int.tryParse(trimmed);
  return value != null && value > 0 && value <= maxCentavos ? value : null;
}

({NewPackUnitInput? value, PackUnitValidationError? error})
validatePackUnitInput({
  required String label,
  required String piecesPerUnitText,
  required String priceText,
  String barcode = '',
}) {
  final cleanLabel = label.trim();
  if (cleanLabel.isEmpty) {
    return (value: null, error: PackUnitValidationError.blankLabel);
  }
  if (cleanLabel.toLowerCase() == 'piece') {
    return (value: null, error: PackUnitValidationError.reservedBaseLabel);
  }
  final pieces = parsePositiveWhole(piecesPerUnitText);
  if (pieces == null || pieces < 2) {
    return (value: null, error: PackUnitValidationError.invalidPiecesPerUnit);
  }
  final price = parseCash(priceText.trim());
  if (price == null || price <= 0) {
    return (value: null, error: PackUnitValidationError.invalidPrice);
  }
  final cleanBarcode = barcode.trim();
  return (
    value: NewPackUnitInput(
      label: cleanLabel,
      piecesPerUnit: pieces,
      price: price,
      barcode: cleanBarcode.isEmpty ? null : cleanBarcode,
    ),
    error: null,
  );
}

enum PurchaseLineValidationError { invalidQuantity, invalidCost, costOverflow }

class PurchaseLineInput {
  const PurchaseLineInput({
    required this.unitId,
    required this.quantity,
    required this.costTotal,
  });

  final String unitId;
  final int quantity;
  final int costTotal;
}

class PurchaseDraft {
  const PurchaseDraft({
    required this.lines,
    this.supplier,
    this.method = PaymentMethod.cash,
  });

  final List<PurchaseLineInput> lines;
  final String? supplier;
  final PaymentMethod method;

  int get total => lines.fold(0, (sum, line) => sum + line.costTotal);
}

class SavedPurchase {
  const SavedPurchase({
    required this.id,
    required this.sequence,
    required this.total,
    required this.method,
    this.supplier,
    required this.lineCount,
  });

  final String id;
  final int sequence;
  final int total;
  final PaymentMethod method;
  final String? supplier;
  final int lineCount;
}

({PurchaseLineInput? value, PurchaseLineValidationError? error})
validatePurchaseLineInput({
  required String unitId,
  required String quantityText,
  required String costText,
  bool costIsTotal = false,
}) {
  final qty = parsePositiveWhole(quantityText);
  if (qty == null) {
    return (value: null, error: PurchaseLineValidationError.invalidQuantity);
  }
  final parsedCost = parseCash(costText.trim());
  if (parsedCost == null || parsedCost <= 0) {
    return (value: null, error: PurchaseLineValidationError.invalidCost);
  }
  if (costIsTotal) {
    return (
      value: PurchaseLineInput(
        unitId: unitId,
        quantity: qty,
        costTotal: parsedCost,
      ),
      error: null,
    );
  }
  if (qty > maxCentavos ~/ parsedCost) {
    return (value: null, error: PurchaseLineValidationError.costOverflow);
  }
  return (
    value: PurchaseLineInput(
      unitId: unitId,
      quantity: qty,
      costTotal: qty * parsedCost,
    ),
    error: null,
  );
}
