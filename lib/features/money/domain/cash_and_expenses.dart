import '../../../core/money.dart';
import '../../catalog/domain/inventory_cost.dart';

const expenseCategories = <String>[
  'Utilities',
  'Transport',
  'Supplies',
  'Rent',
  'Ice / Gas',
  'Other',
];

enum ExpenseValidationError { invalidAmount, blankCategory, invalidMethod }

class ExpenseInput {
  const ExpenseInput({
    required this.category,
    required this.method,
    required this.amount,
    this.notes,
  });

  final String category;
  final String method; // 'cash', 'gcash', 'maya'
  final int amount;
  final String? notes;
}

class ExpenseRecord {
  const ExpenseRecord({
    required this.operationId,
    required this.sequence,
    required this.category,
    required this.method,
    required this.amount,
    this.notes,
    required this.businessDate,
    required this.recordedAt,
  });

  final String operationId;
  final int sequence;
  final String category;
  final String method;
  final int amount;
  final String? notes;
  final String businessDate;
  final int recordedAt;
}

({ExpenseInput? value, ExpenseValidationError? error}) validateExpenseInput({
  required String amountText,
  required String category,
  String method = 'cash',
  String notes = '',
}) {
  final amount = parseCash(amountText.trim());
  if (amount == null || amount <= 0) {
    return (value: null, error: ExpenseValidationError.invalidAmount);
  }
  final cleanCategory = category.trim();
  if (cleanCategory.isEmpty) {
    return (value: null, error: ExpenseValidationError.blankCategory);
  }
  if (method != 'cash' && method != 'gcash' && method != 'maya') {
    return (value: null, error: ExpenseValidationError.invalidMethod);
  }
  final cleanNotes = notes.trim();
  return (
    value: ExpenseInput(
      category: cleanCategory,
      method: method,
      amount: amount,
      notes: cleanNotes.isEmpty ? null : cleanNotes,
    ),
    error: null,
  );
}

enum OwnerMoveKind {
  capitalIn,
  cashWithdrawal,
  personalConsumption;

  String get code => switch (this) {
    OwnerMoveKind.capitalIn => 'capital_in',
    OwnerMoveKind.cashWithdrawal => 'cash_withdrawal',
    OwnerMoveKind.personalConsumption => 'personal_consumption',
  };

  static OwnerMoveKind fromCode(String code) => switch (code) {
    'capital_in' => OwnerMoveKind.capitalIn,
    'cash_withdrawal' => OwnerMoveKind.cashWithdrawal,
    'personal_consumption' => OwnerMoveKind.personalConsumption,
    _ => throw ArgumentError('Unknown owner move kind: $code'),
  };
}

enum OwnerMoveValidationError {
  invalidAmount,
  invalidQuantity,
  missingProduct,
  insufficientStock,
}

class OwnerCashMoveInput {
  const OwnerCashMoveInput({
    required this.kind,
    required this.amount,
    this.notes,
  });

  final OwnerMoveKind kind; // capitalIn or cashWithdrawal
  final int amount;
  final String? notes;
}

class PersonalConsumptionInput {
  const PersonalConsumptionInput({
    required this.productId,
    required this.pieces,
    this.notes,
  });

  final String productId;
  final int pieces;
  final String? notes;
}

class OwnerMoveRecord {
  const OwnerMoveRecord({
    required this.operationId,
    required this.sequence,
    required this.kind,
    this.amount,
    this.productId,
    this.productName,
    this.piecesRemoved,
    this.notes,
    required this.businessDate,
    required this.recordedAt,
  });

  final String operationId;
  final int sequence;
  final OwnerMoveKind kind;
  final int? amount;
  final String? productId;
  final String? productName;
  final int? piecesRemoved;
  final String? notes;
  final String businessDate;
  final int recordedAt;
}

({OwnerCashMoveInput? value, OwnerMoveValidationError? error})
validateOwnerCashMoveInput({
  required OwnerMoveKind kind,
  required String amountText,
  String notes = '',
}) {
  if (kind == OwnerMoveKind.personalConsumption) {
    throw ArgumentError('Use validatePersonalConsumptionInput');
  }
  final amount = parseCash(amountText.trim());
  if (amount == null || amount <= 0) {
    return (value: null, error: OwnerMoveValidationError.invalidAmount);
  }
  final cleanNotes = notes.trim();
  return (
    value: OwnerCashMoveInput(
      kind: kind,
      amount: amount,
      notes: cleanNotes.isEmpty ? null : cleanNotes,
    ),
    error: null,
  );
}

({PersonalConsumptionInput? value, OwnerMoveValidationError? error})
validatePersonalConsumptionInput({
  required String? productId,
  required String piecesText,
  required int availablePieces,
  String notes = '',
}) {
  if (productId == null || productId.isEmpty) {
    return (value: null, error: OwnerMoveValidationError.missingProduct);
  }
  final pieces = parsePositiveWhole(piecesText);
  if (pieces == null) {
    return (value: null, error: OwnerMoveValidationError.invalidQuantity);
  }
  if (pieces > availablePieces) {
    return (value: null, error: OwnerMoveValidationError.insufficientStock);
  }
  final cleanNotes = notes.trim();
  return (
    value: PersonalConsumptionInput(
      productId: productId,
      pieces: pieces,
      notes: cleanNotes.isEmpty ? null : cleanNotes,
    ),
    error: null,
  );
}

class DayCountRecord {
  const DayCountRecord({
    required this.businessDate,
    this.openingCash,
    this.closingCash,
  });

  final String businessDate;
  final int? openingCash;
  final int? closingCash;
}

int? parseDrawerCashCount(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return null;
  final parsed = parseCash(trimmed);
  return parsed != null && parsed >= 0 ? parsed : null;
}
