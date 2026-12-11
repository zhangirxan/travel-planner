import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../core/api/api_exception.dart';
import 'destination.dart';
import 'destinations_cache.dart';
import 'forecast.dart';

typedef DestinationsResult = ({
  List<Destination> items,
  bool fromCache,
  DateTime? savedAt,
});

abstract interface class DestinationRepository {
  Future<DestinationsResult> search(String query);
  // days: the dates of a trip (up to 16 days ahead), null = the next 3 days
  Future<Forecast> forecast(
    Destination destination, {
    bool fahrenheit = false,
    ({DateTime from, DateTime to})? days,
  });
}

// two public Open-Meteo APIs: geocoding for the search, forecast for the weather
class HttpDestinationRepository implements DestinationRepository {
  HttpDestinationRepository(this._geo, this._weather, this._cache);

  final ApiClient _geo;
  final ApiClient _weather;
  final DestinationsCache _cache;

  // the search runs on the server (?name=), I never download every city
  @override
  Future<DestinationsResult> search(String query) async {
    try {
      final json = await _geo.get(
        _geo.uri('/v1/search', {
          'name': query,
          'count': '30', // more raw matches, the ranking drops the noise
          'language': 'en',
          'format': 'json',
        }),
      );
      final items = _parse('destinations?name=$query', () {
        // no matches -> the "results" key is simply missing
        final results = (json as Map<String, dynamic>)['results'] as List?;
        return [
          for (final d in results ?? const [])
            Destination.fromJson(d as Map<String, dynamic>),
        ];
      });
      await _cache.save(query, items);
      return (items: items, fromCache: false, savedAt: null);
    } on NoConnectionException {
      final saved = await _cache.load(query);
      if (saved == null) rethrow;
      return (items: saved.items, fromCache: true, savedAt: saved.savedAt);
    }
  }

  @override
  Future<Forecast> forecast(
    Destination destination, {
    bool fahrenheit = false,
    ({DateTime from, DateTime to})? days,
  }) async {
    final json = await _weather.get(
      _weather.uri('/v1/forecast', {
        'latitude': '${destination.latitude}',
        'longitude': '${destination.longitude}',
        'current': 'temperature_2m,weather_code,wind_speed_10m',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
        'timezone': 'auto',
        if (days == null)
          'forecast_days': '3'
        else ...{
          'start_date': ymd(days.from),
          'end_date': ymd(days.to),
        },
        // the server converts; the unit comes back in current_units
        if (fahrenheit) 'temperature_unit': 'fahrenheit',
      }),
    );
    return _parse(
      'forecast/${destination.id}',
      () => Forecast.fromJson(json as Map<String, dynamic>),
    );
  }

  // a cast that fails in fromJson becomes my exception, with the resource in it
  T _parse<T>(String what, T Function() read) {
    try {
      return read();
    } on TypeError catch (e) {
      throw BadResponseException('$what: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$what: ${e.message}');
    }
  }
}
