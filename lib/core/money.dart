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

String _groupThousands(int whole) {
  final digits = whole.toString();
  if (digits.length <= 3) return digits;
  final out = StringBuffer();
  final first = digits.length % 3;
  if (first > 0) {
    out.write(digits.substring(0, first));
    out.write(',');
  }
  for (var i = first; i < digits.length; i += 3) {
    if (i > first) out.write(',');
    out.write(digits.substring(i, i + 3));
  }
  return out.toString();
}

String pesos(int cents) {
  final abs = cents.abs();
  final sign = cents < 0 ? '-' : '';
  final whole = _groupThousands(abs ~/ 100);
  final frac = (abs % 100).toString().padLeft(2, '0');
  return '$sign₱$whole.$frac';
}

String signedPesos(int cents) => cents > 0 ? '+${pesos(cents)}' : pesos(cents);
