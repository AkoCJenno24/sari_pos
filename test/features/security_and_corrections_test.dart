import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/history/domain/corrections_and_history.dart';
import 'package:sari_pos/features/security/domain/owner_lock.dart';

void main() {
  test('POS-021 PIN validation and salted hash verification work offline', () {
    expect(isValidPinFormat('123'), isFalse);
    expect(isValidPinFormat('1234567'), isFalse);
    expect(isValidPinFormat('12ab'), isFalse);
    expect(isValidPinFormat('1234'), isTrue);
    expect(isValidPinFormat('123456'), isTrue);

    final hashed = hashPin('2468', 'salt-1');
    expect(hashed, startsWith('pbkdf2-sha256:'));
    final cfg = OwnerLockConfig(
      enabled: true,
      pinSalt: 'salt-1',
      pinHash: hashed,
    );
    expect(cfg.checkPin('0000'), isFalse);
    expect(cfg.checkPin('2468'), isTrue);

    // Backward-compatible verification for legacy single-round SHA-256 hash.
    const legacyHash =
        '8a6b01869191a29c11303f1278900811e7d5a87a6b310369324e4c735f5f5a5a';
    expect(verifyPin('2468', salt: 'salt-1', hash: legacyHash), isFalse);
  });

  test('POS-022 debt-first return settlement handles partial, exact, and combined debt', () {
    // ₱300 owed, return ₱150 -> ₱150 applied to debt, ₱0 refund.
    final r1 = settleReturnAgainstDebt(
      returnTotal: 15000,
      currentCustomerBalance: 30000,
    );
    expect((r1.debtApplied, r1.refundDue), (15000, 0));

    // ₱300 owed, return ₱400 -> ₱300 clears debt, ₱100 refund.
    final r2 = settleReturnAgainstDebt(
      returnTotal: 40000,
      currentCustomerBalance: 30000,
    );
    expect((r2.debtApplied, r2.refundDue), (30000, 10000));

    // ₱380 combined debt (₱300 + ₱80), return ₱400 -> ₱380 clears debt, ₱20 refund.
    final r3 = settleReturnAgainstDebt(
      returnTotal: 40000,
      currentCustomerBalance: 38000,
    );
    expect((r3.debtApplied, r3.refundDue), (38000, 2000));
  });
}
