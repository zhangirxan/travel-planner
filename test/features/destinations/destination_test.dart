import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/destinations/destination.dart';
import 'package:travel_planner/features/destinations/forecast.dart';

import '../../fakes/json_samples.dart';

Map<String, dynamic> _map(String s) => jsonDecode(s) as Map<String, dynamic>;

void main() {
  group('Destination.fromJson', () {
    test('real Almaty parses, with the flag', () {
      final d = Destination.fromJson(_map(almatyJson));

      expect(d.name, 'Almaty');
      expect(d.population, 1977011);
      expect(d.flag, '🇰🇿');
    });

    test('missing population and admin1 are null, not a crash', () {
      final d = Destination.fromJson(_map(smallPlaceJson));

      expect(d.population, isNull);
      expect(d.subtitle, 'Kazakhstan');
    });

    test('id as a string throws, the cast is a claim', () {
      final json = _map(almatyJson)..['id'] = '1526384';

      expect(() => Destination.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('toJson round trip', () {
      final d = Destination.fromJson(_map(almatyJson));

      expect(Destination.fromJson(d.toJson()), d);
    });
  });

  test('Forecast reads the nested current and daily objects', () {
    final f = Forecast.fromJson(_map(forecastJson));

    expect(f.temperature, 1.5);
    expect(f.description, 'Overcast');
    expect(f.days, hasLength(3));
    expect(f.days.first.max, 1.3);
  });
}
