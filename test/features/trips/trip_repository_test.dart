import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_repository.dart';

import '../../fakes/json_samples.dart';
import '../../fakes/memory_secure_store.dart';

ApiClient _api(MockClientHandler handler, {String? token}) => ApiClient(
  MemorySecureStore(token),
  host: 'trips.test',
  sendToken: true,
  client: MockClient(handler),
);

Trip _sample() => Trip.fromJson(jsonDecode(tripJson) as Map<String, dynamic>);

void main() {
  test('create: POST with JSON, 201, the id from the server', () async {
    http.Request? sent;
    final repo = HttpTripRepository(
      _api((req) async {
        sent = req;
        return http.Response(tripJson, 201);
      }),
    );

    final saved = await repo.create(_sample().copyWith(clearId: true));

    expect(sent?.method, 'POST');
    expect(sent?.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(sent?.body ?? '{}'), isNot(contains('id')));
    expect(saved.id, '1');
  });

  test('create answered 200 instead of 201 -> BadResponseException', () {
    final repo = HttpTripRepository(
      _api((_) async => http.Response(tripJson, 200)),
    );
    expect(repo.create(_sample()), throwsA(isA<BadResponseException>()));
  });

  test('delete of a missing trip -> NotFoundException', () {
    final repo = HttpTripRepository(
      _api((_) async => http.Response('"Not found"', 404)),
    );
    expect(repo.delete('999'), throwsA(isA<NotFoundException>()));
  });

  test('no connection -> NoConnectionException', () {
    final repo = HttpTripRepository(
      _api((_) async => throw const SocketException('down')),
    );
    expect(repo.getAll(), throwsA(isA<NoConnectionException>()));
  });

  test(
    'the token goes into Authorization, a 401 calls onUnauthorized',
    () async {
      String? auth;
      var kickedOut = false;
      final api = _api((req) async {
        auth = req.headers['Authorization'];
        return http.Response('', 401);
      }, token: 'tok_1')..onUnauthorized = () => kickedOut = true;

      await expectLater(
        HttpTripRepository(api).getAll(),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(auth, 'Bearer tok_1');
      expect(kickedOut, isTrue);
    },
  );
}
