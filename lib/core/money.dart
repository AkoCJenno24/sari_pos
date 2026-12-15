// Largest integer that is exact on both mobile and JavaScript.
const maxCentavos = 9007199254740991;
final _decimal = RegExp(r'^[0-9]+(?:\.[0-9]{1,2})?$');

int? parseCash(String input) {
  if (!_decimal.hasMatch(input)) return null;
  final parts = input.split('.');
  final cents = parts.length == 1 ? '00' : parts.last.padRight(2, '0');
  final value = int.tryParse(parts.first + cents);
  return value != null && value <= maxCentavos ? value : null;
}

String decimalAmount(int cents) {
  final abs = cents.abs();
  final sign = cents < 0 ? '-' : '';
  return '$sign${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
}

String pesos(int cents) {
  final abs = cents.abs();
  final sign = cents < 0 ? '-' : '';
  return '$sign₱${decimalAmount(abs)}';
}

String signedPesos(int cents) => cents > 0 ? '+${pesos(cents)}' : pesos(cents);
