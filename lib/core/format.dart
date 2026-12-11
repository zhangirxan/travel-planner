// small formatters, no intl package needed for these

// for the server and the tests: 2026-12-17
String ymd(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

// for people: 17 Dec 2026
String niceDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

// 17 – 20 Dec 2026, 28 Dec – 3 Jan 2027: the month and year said only once
String dateRange(DateTime a, DateTime b) {
  final end = niceDate(b);
  if (a.year != b.year) return '${niceDate(a)} – $end';
  if (a.month != b.month) return '${a.day} ${_months[a.month - 1]} – $end';
  if (a.day == b.day) return end;
  return '${a.day} – $end';
}

// before, during or after the trip, in words
String whenText(DateTime start, DateTime end, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  int daysTo(DateTime d) =>
      DateTime(d.year, d.month, d.day).difference(today).inDays;
  final toStart = daysTo(start);
  final toEnd = daysTo(end);
  return switch ((toStart, toEnd)) {
    (0, _) => 'Starts today',
    (1, _) => 'Starts tomorrow',
    (> 1, _) => 'In $toStart days',
    (_, 0) => 'Last day today',
    (_, 1) => 'Trip in progress · 1 day left',
    (_, > 0) => 'Trip in progress · $toEnd days left',
    (_, -1) => 'Ended yesterday',
    _ => 'Ended ${-toEnd} days ago',
  };
}

String nightsText(int n) => n == 1 ? '1 night' : '$n nights';

// 13010112 -> "13.0 M", 25435 -> "25 435"
String people(int n) =>
    n >= 1000000 ? '${(n / 1000000).toStringAsFixed(1)} M' : _spaced(n);

// 150000 -> "150 000 ₸"
String money(double v) => '${_spaced(v.round())} ₸';

// 990.4, "USD" -> "990 USD"
String moneyIn(double v, String code) => '${_spaced(v.round())} $code';

String _spaced(int n) {
  final digits = n.toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(' ');
    out.write(digits[i]);
  }
  return out.toString();
}

String _two(int n) => n.toString().padLeft(2, '0');
