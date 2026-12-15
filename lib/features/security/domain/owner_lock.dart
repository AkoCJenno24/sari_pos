import 'dart:convert';

import 'package:crypto/crypto.dart';

final _pinPattern = RegExp(r'^[0-9]{4,6}$');

enum PinValidationError { invalidFormat, mismatch }

bool isValidPinFormat(String pin) => _pinPattern.hasMatch(pin.trim());

String hashPin(String pin, String salt) =>
    sha256.convert(utf8.encode('$salt:${pin.trim()}')).toString();

bool verifyPin(String pin, {required String salt, required String hash}) =>
    hashPin(pin, salt) == hash;

class OwnerLockConfig {
  const OwnerLockConfig({
    required this.enabled,
    this.biometricEnabled = false,
    this.pinSalt,
    this.pinHash,
  });

  final bool enabled;
  final bool biometricEnabled;
  final String? pinSalt;
  final String? pinHash;

  bool get hasPin =>
      pinSalt != null &&
      pinSalt!.isNotEmpty &&
      pinHash != null &&
      pinHash!.isNotEmpty;

  bool checkPin(String pin) =>
      hasPin && verifyPin(pin, salt: pinSalt!, hash: pinHash!);
}

abstract interface class BiometricAuthenticator {
  Future<bool> isAvailable();
  Future<bool> authenticate(String reason);
}

class UnavailableBiometricAuthenticator implements BiometricAuthenticator {
  const UnavailableBiometricAuthenticator();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<bool> authenticate(String reason) async => false;
}
