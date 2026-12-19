import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

final _pinPattern = RegExp(r'^[0-9]{4,6}$');
const _kPbkdf2Prefix = 'pbkdf2-sha256:';
const int kPinPbkdf2Iterations = 20000;
const int kMaxPinAttemptsBeforeLockout = 5;
const Duration kPinLockoutDuration = Duration(seconds: 30);

enum PinValidationError { invalidFormat, mismatch }

bool isValidPinFormat(String pin) => _pinPattern.hasMatch(pin.trim());

String _pbkdf2Sha256Hex(String password, String salt, int iterations) {
  final hmac = Hmac(sha256, utf8.encode(password));
  final saltBytes = utf8.encode(salt);
  final block = Uint8List(saltBytes.length + 4)
    ..setRange(0, saltBytes.length, saltBytes)
    ..[saltBytes.length + 3] = 1;
  var u = hmac.convert(block).bytes;
  final out = Uint8List.fromList(u);
  for (var i = 1; i < iterations; i++) {
    u = hmac.convert(u).bytes;
    for (var j = 0; j < out.length; j++) {
      out[j] ^= u[j];
    }
  }
  final sb = StringBuffer();
  for (final b in out) {
    sb.write(b.toRadixString(16).padLeft(2, '0'));
  }
  return sb.toString();
}

bool _constantTimeEquals(String a, String b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return diff == 0;
}

String hashPin(String pin, String salt) {
  final digest = _pbkdf2Sha256Hex(pin.trim(), salt, kPinPbkdf2Iterations);
  return '$_kPbkdf2Prefix$kPinPbkdf2Iterations:$digest';
}

bool verifyPin(String pin, {required String salt, required String hash}) {
  final clean = pin.trim();
  if (hash.startsWith(_kPbkdf2Prefix)) {
    final parts = hash.substring(_kPbkdf2Prefix.length).split(':');
    if (parts.length != 2) return false;
    final iterations = int.tryParse(parts[0]);
    if (iterations == null || iterations <= 0) return false;
    final computed = _pbkdf2Sha256Hex(clean, salt, iterations);
    return _constantTimeEquals(computed, parts[1]);
  }
  // Backward-compatible verification for legacy single-round SHA-256 PINs.
  final legacy = sha256.convert(utf8.encode('$salt:$clean')).toString();
  return _constantTimeEquals(legacy, hash);
}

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
