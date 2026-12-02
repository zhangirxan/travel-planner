import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_status.dart';

import '../../fakes/json_samples.dart';

Map<String, dynamic> _trip() => jsonDecode(tripJson) as Map<String, dynamic>;

void main() {
  group('Trip.fromJson', () {
    test('real MockAPI answer: string id, int budget, null notes', () {
      final t = Trip.fromJson(_trip());

      expect(t.id, '1');
      expect(t.budget, 0.0); // came as int 0, stored as double
      expect(t.notes, isNull);
      expect(t.status, TripStatus.planned);
      expect(t.nights, 3);
    });

    test('cityId as a string throws', () {
      final json = _trip()..['cityId'] = '1526384';

      expect(() => Trip.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('unknown status from the server becomes planned', () {
      final json = _trip()..['status'] = 'cancelled';

      expect(Trip.fromJson(json).status, TripStatus.planned);
    });
  });

  test('toJson round trip keeps the fields, a draft has no id', () {
    final t = Trip.fromJson(_trip());
    final again = Trip.fromJson(t.toJson());

    expect(again, t);
    expect(again.startDate, t.startDate);
    expect(t.copyWith(clearId: true).toJson().containsKey('id'), isFalse);
  });

  test('daysUntil counts calendar days', () {
    final t = Trip.fromJson(_trip()); // starts 2026-12-09

    expect(t.daysUntil(DateTime(2026, 12, 2, 23, 59)), 7);
    expect(t.isUpcoming(DateTime(2026, 12, 10)), isFalse);
  });
}
