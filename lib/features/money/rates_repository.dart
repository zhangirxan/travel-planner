import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';

// how much 1 ₸ is in other currencies: {"USD": 0.00198, "RUB": 0.155, ...}
abstract interface class RatesRepository {
  Future<Map<String, double>> fromTenge();
}

// open.er-api.com/v6/latest/KZT — ExchangeRate-API's open access, no key,
// updated once a day
class HttpRatesRepository implements RatesRepository {
  HttpRatesRepository(this._api);

  final ApiClient _api;
  Future<Map<String, double>>? _today; // one request per app run

  @override
  Future<Map<String, double>> fromTenge() => _today ??= _load();

  Future<Map<String, double>> _load() async {
    try {
      final json = await _api.get(_api.uri('/v6/latest/KZT'));
      return parseRates(json);
    } on ApiException {
      _today = null; // offline: ask again next time
      rethrow;
    }
  }
}

Map<String, double> parseRates(Object? json) {
  if (json is! Map<String, dynamic> || json['result'] != 'success') {
    throw const BadResponseException('rates: no "result": "success"');
  }
  final rates = json['rates'];
  if (rates is! Map<String, dynamic>) {
    throw const BadResponseException('rates: no "rates" object');
  }
  return {
    for (final e in rates.entries)
      if (e.value is num) e.key: (e.value as num).toDouble(),
  };
}

// the currency of the trip's country; the API has no such list, so a short
// one of my own. unknown country -> only USD is shown
String? currencyOf(String countryCode) => switch (countryCode.toUpperCase()) {
  'RU' => 'RUB',
  'TR' => 'TRY',
  'US' => 'USD',
  'GB' => 'GBP',
  'JP' => 'JPY',
  'CN' => 'CNY',
  'KR' => 'KRW',
  'AE' => 'AED',
  'TH' => 'THB',
  'GE' => 'GEL',
  'UZ' => 'UZS',
  'KG' => 'KGS',
  'IN' => 'INR',
  'EG' => 'EGP',
  'CH' => 'CHF',
  'CZ' => 'CZK',
  'PL' => 'PLN',
  'DE' ||
  'FR' ||
  'IT' ||
  'ES' ||
  'NL' ||
  'AT' ||
  'GR' ||
  'PT' ||
  'FI' ||
  'BE' ||
  'IE' ||
  'SK' ||
  'SI' ||
  'LV' ||
  'LT' ||
  'EE' ||
  'HR' => 'EUR',
  _ => null,
};

// fakes and tests: fixed rates, no network
class FakeRatesRepository implements RatesRepository {
  const FakeRatesRepository();

  @override
  Future<Map<String, double>> fromTenge() async => const {
    'USD': 0.002,
    'EUR': 0.0018,
    'RUB': 0.16,
    'TRY': 0.07,
  };
}
