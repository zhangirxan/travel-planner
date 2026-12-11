// the only file that knows the variable names.
// values are baked in at build time with --dart-define / --dart-define-from-file
abstract final class Env {
  // city search (Open-Meteo geocoding), public, no key
  static const geoHost = String.fromEnvironment(
    'GEO_HOST',
    defaultValue: 'geocoding-api.open-meteo.com',
  );

  // weather forecast (Open-Meteo), public, no key
  static const weatherHost = String.fromEnvironment(
    'WEATHER_HOST',
    defaultValue: 'api.open-meteo.com',
  );

  // city photos (Wikipedia page summary), public, no key
  static const photosHost = String.fromEnvironment(
    'PHOTOS_HOST',
    defaultValue: 'en.wikipedia.org',
  );

  // exchange rates from tenge (ExchangeRate-API open access), no key
  static const ratesHost = String.fromEnvironment(
    'RATES_HOST',
    defaultValue: 'open.er-api.com',
  );

  // my trips, CRUD on MockAPI
  static const tripsHost = String.fromEnvironment(
    'TRIPS_HOST',
    defaultValue: '6b106eacc997849d0c51c918.mockapi.io',
  );

  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
