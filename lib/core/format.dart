// small formatters, no intl package needed for these

String ymd(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

// 150000 -> "150 000 ₸"
String money(double v) {
  final digits = v.round().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(' ');
    out.write(digits[i]);
  }
  return '$out ₸';
}

String _two(int n) => n.toString().padLeft(2, '0');
