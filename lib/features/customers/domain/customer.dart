import '../../../core/money.dart';

enum CustomerConflict { duplicateNickname }

enum RepaymentConflict { alreadyReversed, notARepayment }

enum RepaymentReversalReason {
  wrongAmount,
  wrongCustomer,
  wrongMethod,
  duplicateEntry;

  String get code => switch (this) {
    RepaymentReversalReason.wrongAmount => 'wrong_amount',
    RepaymentReversalReason.wrongCustomer => 'wrong_customer',
    RepaymentReversalReason.wrongMethod => 'wrong_method',
    RepaymentReversalReason.duplicateEntry => 'duplicate_entry',
  };

  static RepaymentReversalReason fromCode(String code) => switch (code) {
    'wrong_amount' => RepaymentReversalReason.wrongAmount,
    'wrong_customer' => RepaymentReversalReason.wrongCustomer,
    'wrong_method' => RepaymentReversalReason.wrongMethod,
    'duplicate_entry' => RepaymentReversalReason.duplicateEntry,
    _ => throw ArgumentError('Unknown reversal reason: $code'),
  };
}

enum CustomerValidationError { blankNickname, invalidCreditLimit }

enum ManualDebtEntryType { openingBalance, merchandise, balanceCorrection }

enum DebtCorrectionReason {
  notebookOverstatement,
  notebookUnderstatement,
  entryError;

  String get code => switch (this) {
    DebtCorrectionReason.notebookOverstatement => 'notebook_overstatement',
    DebtCorrectionReason.notebookUnderstatement => 'notebook_understatement',
    DebtCorrectionReason.entryError => 'entry_error',
  };

  static DebtCorrectionReason fromCode(String code) => switch (code) {
    'notebook_overstatement' => DebtCorrectionReason.notebookOverstatement,
    'notebook_understatement' => DebtCorrectionReason.notebookUnderstatement,
    'entry_error' => DebtCorrectionReason.entryError,
    _ => throw ArgumentError('Unknown debt correction reason: $code'),
  };
}

class CustomerAccount {
  const CustomerAccount({
    required this.id,
    required this.nickname,
    this.mobile,
    this.address,
    this.notes,
    this.creditLimit,
    this.balance = 0,
    this.archivedAt,
  });

  final String id;
  final String nickname;
  final String? mobile;
  final String? address;
  final String? notes;
  final int? creditLimit;
  final int balance;
  final int? archivedAt;

  bool get isArchived => archivedAt != null;
}

class NewCustomerInput {
  const NewCustomerInput({
    required this.nickname,
    this.mobile,
    this.address,
    this.notes,
    this.creditLimit,
  });

  final String nickname;
  final String? mobile;
  final String? address;
  final String? notes;
  final int? creditLimit;
}

class CreditLimitCheck {
  const CreditLimitCheck({
    required this.currentBalance,
    required this.addedDebt,
    required this.proposedBalance,
    this.creditLimit,
  });

  final int currentBalance;
  final int addedDebt;
  final int proposedBalance;
  final int? creditLimit;

  int get exceededBy => creditLimit != null && proposedBalance > creditLimit!
      ? proposedBalance - creditLimit!
      : 0;

  bool get exceedsLimit => exceededBy > 0;
}

/// Evaluates whether adding [addedDebt] exceeds [creditLimit].
/// Reaching the limit exactly (`proposedBalance == creditLimit`) does not warn.
CreditLimitCheck evaluateCreditLimit({
  required int currentBalance,
  required int addedDebt,
  int? creditLimit,
}) => CreditLimitCheck(
  currentBalance: currentBalance,
  addedDebt: addedDebt,
  proposedBalance: currentBalance + addedDebt,
  creditLimit: creditLimit,
);

class DebtActivityRecord {
  const DebtActivityRecord({
    required this.operationId,
    required this.sequence,
    required this.customerId,
    required this.kind,
    required this.amountDelta,
    required this.limitOverride,
    this.reasonCode,
    this.notes,
    this.paymentMethod,
    this.paymentReceived,
    this.paymentChange,
    this.reversedById,
    required this.businessDate,
    required this.recordedAt,
  });

  final String operationId;
  final int sequence;
  final String customerId;
  final String kind;
  final int amountDelta;
  final bool limitOverride;
  final String? reasonCode;
  final String? notes;
  final String? paymentMethod;
  final int? paymentReceived;
  final int? paymentChange;
  final String? reversedById;
  final String businessDate;
  final int recordedAt;

  bool get isReversibleRepayment => kind == 'repayment' && reversedById == null;
  bool get isReversed => reversedById != null;
}

enum RepaymentValidationError {
  noDebtOwed,
  invalidAmount,
  walletNotVerified,
  walletExceedsDebt,
}

class RepaymentCalculation {
  const RepaymentCalculation({
    required this.received,
    required this.applied,
    required this.changeGiven,
    required this.remainingBalance,
  });

  final int received;
  final int applied;
  final int changeGiven;
  final int remainingBalance;
}

/// Applies the smaller of [received] and [currentBalance] to debt.
/// For cash, any excess is returned as change; only [applied] enters the drawer.
RepaymentCalculation calculateCashRepayment({
  required int currentBalance,
  required int received,
}) {
  if (currentBalance <= 0 || received <= 0) {
    throw ArgumentError('Balance and received amount must be positive');
  }
  final applied = received < currentBalance ? received : currentBalance;
  return RepaymentCalculation(
    received: received,
    applied: applied,
    changeGiven: received - applied,
    remainingBalance: currentBalance - applied,
  );
}

class RepaymentInput {
  const RepaymentInput({
    required this.customerId,
    required this.method,
    required this.received,
    this.reference,
    this.walletVerified = false,
  });

  final String customerId;
  final String method; // 'cash', 'gcash', 'maya'
  final int received;
  final String? reference;
  final bool walletVerified;
}

class SavedRepayment {
  const SavedRepayment({
    required this.operationId,
    required this.sequence,
    required this.customerId,
    required this.method,
    required this.received,
    required this.applied,
    required this.changeGiven,
    this.refundOwed = 0,
    required this.remainingBalance,
  });

  final String operationId;
  final int sequence;
  final String customerId;
  final String method;
  final int received;
  final int applied;
  final int changeGiven;
  final int refundOwed;
  final int remainingBalance;
}

class RepaymentReversalInput {
  const RepaymentReversalInput({
    required this.repaymentOperationId,
    required this.reason,
    this.notes,
  });

  final String repaymentOperationId;
  final RepaymentReversalReason reason;
  final String? notes;
}

({RepaymentInput? value, RepaymentValidationError? error})
validateRepaymentInput({
  required String customerId,
  required String method,
  required String amountText,
  required int currentBalance,
  String reference = '',
  bool walletVerified = false,
}) {
  if (currentBalance <= 0) {
    return (value: null, error: RepaymentValidationError.noDebtOwed);
  }
  final parsed = parseCash(amountText.trim());
  if (parsed == null || parsed <= 0) {
    return (value: null, error: RepaymentValidationError.invalidAmount);
  }
  final isWallet = method == 'gcash' || method == 'maya';
  if (isWallet && !walletVerified) {
    return (value: null, error: RepaymentValidationError.walletNotVerified);
  }
  final cleanRef = reference.trim();
  return (
    value: RepaymentInput(
      customerId: customerId,
      method: method,
      received: parsed,
      reference: isWallet && cleanRef.isNotEmpty ? cleanRef : null,
      walletVerified: isWallet && walletVerified,
    ),
    error: null,
  );
}

({NewCustomerInput? value, CustomerValidationError? error})
validateCustomerInput({
  required String nickname,
  String mobile = '',
  String address = '',
  String notes = '',
  String creditLimitText = '',
}) {
  final cleanNickname = nickname.trim();
  if (cleanNickname.isEmpty) {
    return (value: null, error: CustomerValidationError.blankNickname);
  }
  int? limit;
  final cleanLimit = creditLimitText.trim();
  if (cleanLimit.isNotEmpty) {
    limit = parseCash(cleanLimit);
    if (limit == null || limit < 0) {
      return (value: null, error: CustomerValidationError.invalidCreditLimit);
    }
  }
  final cleanMobile = mobile.trim();
  final cleanAddress = address.trim();
  final cleanNotes = notes.trim();
  return (
    value: NewCustomerInput(
      nickname: cleanNickname,
      mobile: cleanMobile.isEmpty ? null : cleanMobile,
      address: cleanAddress.isEmpty ? null : cleanAddress,
      notes: cleanNotes.isEmpty ? null : cleanNotes,
      creditLimit: limit,
    ),
    error: null,
  );
}

enum DebtEntryValidationError {
  missingType,
  invalidAmount,
  missingReason,
  exceedsCurrentDebt,
}

class OpeningBalanceInput {
  const OpeningBalanceInput({
    required this.customerId,
    required this.amount,
    this.notes,
    this.limitOverride = false,
  });

  final String customerId;
  final int amount;
  final String? notes;
  final bool limitOverride;
}

class DebtCorrectionInput {
  const DebtCorrectionInput({
    required this.customerId,
    required this.amountDelta,
    required this.reason,
    this.notes,
    this.limitOverride = false,
  });

  final String customerId;
  final int amountDelta;
  final DebtCorrectionReason reason;
  final String? notes;
  final bool limitOverride;
}

({OpeningBalanceInput? value, DebtEntryValidationError? error})
validateOpeningBalanceInput({
  required String customerId,
  required String amountText,
  String notes = '',
  bool limitOverride = false,
}) {
  final amount = parseCash(amountText.trim());
  if (amount == null || amount <= 0) {
    return (value: null, error: DebtEntryValidationError.invalidAmount);
  }
  final cleanNotes = notes.trim();
  return (
    value: OpeningBalanceInput(
      customerId: customerId,
      amount: amount,
      notes: cleanNotes.isEmpty ? null : cleanNotes,
      limitOverride: limitOverride,
    ),
    error: null,
  );
}

({DebtCorrectionInput? value, DebtEntryValidationError? error})
validateDebtCorrectionInput({
  required String customerId,
  required String amountText,
  required bool reduceDebt,
  required DebtCorrectionReason? reason,
  required int currentBalance,
  String notes = '',
  bool limitOverride = false,
}) {
  if (reason == null) {
    return (value: null, error: DebtEntryValidationError.missingReason);
  }
  final amount = parseCash(amountText.trim());
  if (amount == null || amount <= 0) {
    return (value: null, error: DebtEntryValidationError.invalidAmount);
  }
  if (reduceDebt && amount > currentBalance) {
    return (value: null, error: DebtEntryValidationError.exceedsCurrentDebt);
  }
  final cleanNotes = notes.trim();
  return (
    value: DebtCorrectionInput(
      customerId: customerId,
      amountDelta: reduceDebt ? -amount : amount,
      reason: reason,
      notes: cleanNotes.isEmpty ? null : cleanNotes,
      limitOverride: limitOverride,
    ),
    error: null,
  );
}
