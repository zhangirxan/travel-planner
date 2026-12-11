class DayForecast {
  const DayForecast({
    required this.date,
    required this.min,
    required this.max,
    this.code,
  });

  final DateTime date;
  final double min;
  final double max;
  final int? code; // WMO weather code of the day, older cache has none
}
