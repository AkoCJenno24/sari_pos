/// Strength tiers for new-account registration passwords.
enum PasswordStrength { weak, fair, good, strong }

/// Minimum password length required for new registrations.
const int kMinRegistrationPasswordLength = 8;

/// Maximum password length supported cleanly by auth backends.
const int kMaxPasswordLength = 72;

/// Pure Dart evaluation of password rules and visual strength.
class PasswordEvaluation {
  const PasswordEvaluation({
    required this.length,
    required this.hasMinLength,
    required this.hasLetter,
    required this.hasDigit,
    required this.hasUpperAndLower,
    required this.hasSpecialChar,
    required this.isLong,
    required this.isTooLong,
    required this.strength,
  });

  final int length;
  final bool hasMinLength;
  final bool hasLetter;
  final bool hasDigit;
  final bool hasUpperAndLower;
  final bool hasSpecialChar;
  final bool isLong;
  final bool isTooLong;
  final PasswordStrength strength;

  bool get isEmpty => length == 0;

  /// Balanced baseline for new registrations: 8–72 chars with at least
  /// one letter and one number.
  bool get isAcceptableForRegistration =>
      hasMinLength && hasLetter && hasDigit && !isTooLong;

  /// Number of filled segments (1–4) for the visual strength bar.
  int get filledSegments => switch (strength) {
    PasswordStrength.weak => 1,
    PasswordStrength.fair => 2,
    PasswordStrength.good => 3,
    PasswordStrength.strong => 4,
  };
}

final RegExp _letterRe = RegExp(r'[A-Za-z]');
final RegExp _upperRe = RegExp(r'[A-Z]');
final RegExp _lowerRe = RegExp(r'[a-z]');
final RegExp _digitRe = RegExp(r'[0-9]');
final RegExp _specialRe = RegExp(r'[^A-Za-z0-9\s]');

/// Evaluates [password] against Sari POS registration rules and computes its
/// strength tier (`weak`, `fair`, `good`, or `strong`).
PasswordEvaluation evaluatePassword(String password) {
  final length = password.length;
  final hasMinLength = length >= kMinRegistrationPasswordLength;
  final isTooLong = length > kMaxPasswordLength;
  final hasLetter = _letterRe.hasMatch(password);
  final hasDigit = _digitRe.hasMatch(password);
  final hasUpperAndLower =
      _upperRe.hasMatch(password) && _lowerRe.hasMatch(password);
  final hasSpecialChar = _specialRe.hasMatch(password);
  final isLong = length >= 12;

  final PasswordStrength strength;
  if (!hasMinLength || !hasLetter || !hasDigit || isTooLong) {
    strength = PasswordStrength.weak;
  } else {
    var bonus = 0;
    if (hasUpperAndLower) bonus++;
    if (hasSpecialChar) bonus++;
    if (isLong) bonus++;
    if (bonus >= 2) {
      strength = PasswordStrength.strong;
    } else if (bonus == 1) {
      strength = PasswordStrength.good;
    } else {
      strength = PasswordStrength.fair;
    }
  }

  return PasswordEvaluation(
    length: length,
    hasMinLength: hasMinLength,
    hasLetter: hasLetter,
    hasDigit: hasDigit,
    hasUpperAndLower: hasUpperAndLower,
    hasSpecialChar: hasSpecialChar,
    isLong: isLong,
    isTooLong: isTooLong,
    strength: strength,
  );
}
