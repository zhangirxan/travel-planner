import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/money/rates_repository.dart';

void main() {
  test('rates: the real answer shape, numbers only', () {
    final r = parseRates({
      'result': 'success',
      'base_code': 'KZT',
      'rates': {'KZT': 1, 'USD': 0.00198, 'RUB': 0.155},
    });

    expect(r['USD'], 0.00198);
    expect(r['KZT'], 1.0);
  });

  test('"result": "error" -> BadResponseException', () {
    expect(
      () => parseRates({'result': 'error', 'error-type': 'unsupported-code'}),
      throwsA(isA<BadResponseException>()),
    );
  });

  test('the trip country -> its currency, unknown -> null', () {
    expect(currencyOf('ru'), 'RUB');
    expect(currencyOf('DE'), 'EUR');
    expect(currencyOf('KZ'), isNull); // tenge itself, nothing to convert
  });
}
