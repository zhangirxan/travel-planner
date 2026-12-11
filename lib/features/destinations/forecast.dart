import 'day_forecast.dart';

// Open-Meteo forecast: "current" and "daily" are nested objects,
// daily is three parallel arrays that I zip into DayForecast
class Forecast {
  const Forecast({
    required this.temperature,
    required this.weatherCode,
    required this.windSpeed,
    required this.days,
    this.unit = '°C',
  });

  final double temperature;
  final int weatherCode;
  final double windSpeed;
  final List<DayForecast> days;
  final String unit; // "°C" or "°F", as the server says

  // WMO weather code -> words. derived here, not in build()
  String get description => switch (weatherCode) {
    0 => 'Clear sky',
    1 || 2 => 'Partly cloudy',
    3 => 'Overcast',
    45 || 48 => 'Fog',
    51 || 53 || 55 || 56 || 57 => 'Drizzle',
    61 || 63 || 65 || 66 || 67 => 'Rain',
    71 || 73 || 75 || 77 => 'Snow',
    80 || 81 || 82 => 'Showers',
    85 || 86 => 'Snow showers',
    95 || 96 || 99 => 'Thunderstorm',
    _ => 'Unknown',
  };

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;
    final dates = daily['time'] as List<dynamic>;
    final mins = daily['temperature_2m_min'] as List<dynamic>;
    final maxs = daily['temperature_2m_max'] as List<dynamic>;
    final codes = daily['weather_code'] as List<dynamic>?;
    final units = json['current_units'] as Map<String, dynamic>?;
    return Forecast(
      unit: units?['temperature_2m'] as String? ?? '°C',
      temperature: (current['temperature_2m'] as num).toDouble(),
      weatherCode: (current['weather_code'] as num).toInt(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      days: [
        for (var i = 0; i < dates.length; i++)
          DayForecast(
            date: DateTime.parse(dates[i] as String),
            min: (mins[i] as num).toDouble(),
            max: (maxs[i] as num).toDouble(),
            code: (codes?[i] as num?)?.toInt(),
          ),
      ],
    );
  }
}
