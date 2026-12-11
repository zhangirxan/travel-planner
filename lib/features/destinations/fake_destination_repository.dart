import '../../core/api/api_exception.dart';
import 'day_forecast.dart';
import 'destination.dart';
import 'destination_repository.dart';
import 'forecast.dart';

// deterministic cities and weather: tests, and the exam machine with no Wi-Fi
class FakeDestinationRepository implements DestinationRepository {
  FakeDestinationRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail; // true -> every call is "no connection"
  final Duration delay;

  static const _json = [
    {
      'id': 1526384,
      'name': 'Almaty',
      'latitude': 43.25249,
      'longitude': 76.9115,
      'country': 'Kazakhstan',
      'country_code': 'KZ',
      'admin1': 'Almaty',
      'population': 1977011,
      'timezone': 'Asia/Almaty',
    },
    {
      'id': 1526273,
      'name': 'Astana',
      'latitude': 51.1801,
      'longitude': 71.44598,
      'country': 'Kazakhstan',
      'country_code': 'KZ',
      'admin1': 'Astana',
      'population': 1078362,
      'timezone': 'Asia/Almaty',
    },
    {
      'id': 745044,
      'name': 'Istanbul',
      'latitude': 41.01384,
      'longitude': 28.94966,
      'country': 'Turkey',
      'country_code': 'TR',
      'admin1': 'Istanbul',
      'population': 15701602,
      'timezone': 'Europe/Istanbul',
    },
    {
      'id': 1850147,
      'name': 'Tokyo',
      'latitude': 35.6895,
      'longitude': 139.69171,
      'country': 'Japan',
      'country_code': 'JP',
      'admin1': 'Tokyo',
      'population': 9733276,
      'timezone': 'Asia/Tokyo',
    },
    {
      'id': 2643743,
      'name': 'London',
      'latitude': 51.50853,
      'longitude': -0.12574,
      'country': 'United Kingdom',
      'country_code': 'GB',
      'admin1': 'England',
      'population': 8961989,
      'timezone': 'Europe/London',
    },
    {
      'id': 1512569,
      'name': 'Tashkent',
      'latitude': 41.26465,
      'longitude': 69.21627,
      'country': 'Uzbekistan',
      'country_code': 'UZ',
      'admin1': 'Tashkent',
      'population': 1978028,
      'timezone': 'Asia/Tashkent',
    },
  ];

  static List<Destination> get all => [
    for (final j in _json) Destination.fromJson(j),
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<DestinationsResult> search(String query) async {
    await _wait();
    final q = query.toLowerCase();
    return (
      items: [
        for (final d in all)
          if (d.name.toLowerCase().contains(q)) d,
      ],
      fromCache: false,
      savedAt: null,
    );
  }

  @override
  Future<Forecast> forecast(
    Destination destination, {
    bool fahrenheit = false,
    ({DateTime from, DateTime to})? days,
  }) async {
    await _wait();
    // same city -> same weather, so screens and tests are predictable
    final c = (destination.id % 30) - 10.0;
    final base = fahrenheit ? c * 9 / 5 + 32 : c;
    return Forecast(
      unit: fahrenheit ? '°F' : '°C',
      temperature: base,
      weatherCode: destination.id % 4,
      windSpeed: 12,
      days: [
        for (
          var i = 0;
          i < (days == null ? 3 : days.to.difference(days.from).inDays + 1);
          i++
        )
          DayForecast(
            date: (days?.from ?? DateTime(2026, 12, 20)).add(Duration(days: i)),
            min: base - 4 + i,
            max: base + 3 + i,
          ),
      ],
    );
  }
}
