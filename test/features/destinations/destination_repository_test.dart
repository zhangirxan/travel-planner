import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/destinations/destination.dart';
import 'package:travel_planner/features/destinations/destination_repository.dart';

import '../../fakes/json_samples.dart';
import '../../fakes/memory_destinations_cache.dart';
import '../../fakes/memory_secure_store.dart';

// MockClient answers instead of the server; that's why ApiClient takes a client
HttpDestinationRepository _repo(
  MockClientHandler handler, {
  MemoryDestinationsCache? cache,
  Duration timeout = const Duration(seconds: 10),
}) {
  ApiClient api(String host) => ApiClient(
    MemorySecureStore(),
    host: host,
    client: MockClient(handler),
    timeout: timeout,
  );
  return HttpDestinationRepository(
    api('geo.test'),
    api('weather.test'),
    cache ?? MemoryDestinationsCache(),
  );
}

void main() {
  test('search goes to the API with the query, two results', () async {
    Uri? asked;
    final repo = _repo((req) async {
      asked = req.url;
      return http.Response(searchJson, 200);
    });

    final r = await repo.search('alma');

    expect(asked?.queryParameters['name'], 'alma');
    expect(r.items, hasLength(2));
    expect(r.fromCache, isFalse);
  });

  test('no "results" key -> an empty list, not an error', () async {
    final repo = _repo((_) async => http.Response(emptySearchJson, 200));

    expect((await repo.search('zzz')).items, isEmpty);
  });

  group('status -> exception', () {
    test('404 -> NotFoundException', () {
      final repo = _repo((_) async => http.Response('"Not found"', 404));
      expect(repo.search('a'), throwsA(isA<NotFoundException>()));
    });

    test('500 -> ServerException with the status', () {
      final repo = _repo((_) async => http.Response('oops', 503));
      expect(
        repo.search('a'),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 503)),
      );
    });

    test('SocketException with nothing cached -> NoConnectionException', () {
      final repo = _repo((_) async => throw const SocketException('down'));
      expect(repo.search('a'), throwsA(isA<NoConnectionException>()));
    });

    test('a server that never answers -> NoConnection after the timeout', () {
      final repo = _repo(
        (_) => Completer<http.Response>().future, // never completes
        timeout: const Duration(milliseconds: 50),
      );
      expect(repo.search('a'), throwsA(isA<NoConnectionException>()));
    });
  });

  test('offline returns the cached search with its date', () async {
    final cache = MemoryDestinationsCache();
    await _repo(
      (_) async => http.Response(searchJson, 200),
      cache: cache,
    ).search('alma');

    final r = await _repo(
      (_) async => throw const SocketException('down'),
      cache: cache,
    ).search('alma');

    expect(r.fromCache, isTrue);
    expect(r.items.first.name, 'Almaty');
    expect(r.savedAt, isNotNull);
  });

  test('broken JSON in a result -> BadResponseException', () {
    final broken = searchJson.replaceFirst('"id":1526384', '"id":"x"');
    final repo = _repo((_) async => http.Response(broken, 200));
    expect(repo.search('a'), throwsA(isA<BadResponseException>()));
  });

  test(
    '°F: the API is asked for fahrenheit, the unit comes from current_units',
    () async {
      Uri? asked;
      final repo = _repo((req) async {
        asked = req.url;
        return http.Response(
          forecastJson.replaceFirst(
            '"current":',
            '"current_units":{"temperature_2m":"°F"},"current":',
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final f = await repo.forecast(
        Destination.fromJson(jsonDecode(almatyJson) as Map<String, dynamic>),
        fahrenheit: true,
      );

      expect(asked?.queryParameters['temperature_unit'], 'fahrenheit');
      expect(f.unit, '°F');
    },
  );

  test(
    'trip dates -> start_date / end_date instead of forecast_days',
    () async {
      Uri? asked;
      final repo = _repo((req) async {
        asked = req.url;
        return http.Response(forecastJson, 200);
      });

      await repo.forecast(
        Destination.fromJson(jsonDecode(almatyJson) as Map<String, dynamic>),
        days: (from: DateTime(2026, 12, 17), to: DateTime(2026, 12, 20)),
      );

      expect(asked?.queryParameters['start_date'], '2026-12-17');
      expect(asked?.queryParameters['end_date'], '2026-12-20');
      expect(asked?.queryParameters.containsKey('forecast_days'), isFalse);
    },
  );
}
