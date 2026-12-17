import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/auth/domain/password_policy.dart';

void main() {
  test(
    'rejects short, letters-only, and numbers-only passwords for registration',
    () {
      for (final weak in ['', '123456', 'abc123', 'abcdefgh', '12345678']) {
        final res = evaluatePassword(weak);
        expect(
          res.isAcceptableForRegistration,
          isFalse,
          reason: 'input: "$weak"',
        );
        expect(res.strength, PasswordStrength.weak, reason: 'input: "$weak"');
      }
    },
  );

  test('rates fair, good, and strong registration passwords accurately', () {
    final fair = evaluatePassword('sari1234');
    expect(fair.isAcceptableForRegistration, isTrue);
    expect(fair.strength, PasswordStrength.fair);
    expect(fair.filledSegments, 2);

    final good = evaluatePassword('Sari1234');
    expect(good.isAcceptableForRegistration, isTrue);
    expect(good.strength, PasswordStrength.good);
    expect(good.filledSegments, 3);

    final strong = evaluatePassword('SariStore#2026');
    expect(strong.isAcceptableForRegistration, isTrue);
    expect(strong.strength, PasswordStrength.strong);
    expect(strong.filledSegments, 4);
  });

  test('rejects passwords exceeding maximum length', () {
    final tooLong = 'a1' * 40;
    final res = evaluatePassword(tooLong);
    expect(res.isTooLong, isTrue);
    expect(res.isAcceptableForRegistration, isFalse);
    expect(res.strength, PasswordStrength.weak);
  });
}
