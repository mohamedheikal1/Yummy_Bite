String normalizeDigits(String text) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final result = StringBuffer();
  for (final char in text.trim().split('')) {
    final a = arabic.indexOf(char), p = persian.indexOf(char);
    result.write(
      a >= 0
          ? a.toString()
          : p >= 0
          ? p.toString()
          : char,
    );
  }
  return result.toString().replaceAll('٫', '.');
}

double? readDecimal(String text) {
  final value = normalizeDigits(text);
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(value)) return null;
  return double.tryParse(value);
}

const kilogramsPerPound = 0.45359237;
const centimetersPerFoot = 30.48;

String compactDecimal(double value) =>
    value.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0+$'), '');
