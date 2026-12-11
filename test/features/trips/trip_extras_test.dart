import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_extras.dart';
import 'package:travel_planner/features/trips/trip_status.dart';
import 'package:travel_planner/features/trips/trip_validators.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

import '../../fakes/json_samples.dart';

Trip _trip() => Trip.fromJson(jsonDecode(tripJson) as Map<String, dynamic>);

Trip _on(DateTime start, DateTime end, {TripStatus s = TripStatus.planned}) =>
    _trip().copyWith(startDate: start, endDate: end, status: s);

void main() {
  test('an old trip without checklist / expenses reads as empty lists', () {
    final t = _trip();

    expect(t.checklist, isEmpty);
    expect(t.expenses, isEmpty);
    expect(t.spent, 0);
  });

  test('checklist and expenses survive toJson -> fromJson', () {
    final t = _trip().copyWith(
      checklist: const [ChecklistItem('Passport', done: true)],
      expenses: const [
        Expense('Hotel', 120000, category: ExpenseCategory.stay),
        Expense('Plov', 4500, category: ExpenseCategory.food),
      ],
    );

    final back = Trip.fromJson(
      jsonDecode(jsonEncode(t.toJson())) as Map<String, dynamic>,
    );

    expect(back.checklist.single.done, isTrue);
    expect(back.expenses.map((e) => e.category), [
      ExpenseCategory.stay,
      ExpenseCategory.food,
    ]);
    expect(back.spent, 124500);
  });

  group('forecastWindow (the API forecasts 16 days)', () {
    final now = DateTime(2026, 12, 11, 18, 30);

    test('a trip next week -> its own dates', () {
      final w = _on(
        DateTime(2026, 12, 17),
        DateTime(2026, 12, 20),
      ).forecastWindow(now);
      expect(w?.from, DateTime(2026, 12, 17));
      expect(w?.to, DateTime(2026, 12, 20));
    });

    test('a trip already going on -> from today', () {
      final w = _on(
        DateTime(2026, 12, 9),
        DateTime(2026, 12, 12),
      ).forecastWindow(now);
      expect(w?.from, DateTime(2026, 12, 11));
    });

    test('too far or already over -> null, the weather now is shown', () {
      expect(
        _on(DateTime(2027, 3, 1), DateTime(2027, 3, 5)).forecastWindow(now),
        isNull,
      );
      expect(
        _on(DateTime(2026, 11, 1), DateTime(2026, 11, 5)).forecastWindow(now),
        isNull,
      );
    });
  });

  test('next: the nearest trip that is not done and not over', () async {
    final m = TripsModel(
      FakeTripRepository(
        seed: [
          _on(DateTime(2027, 3, 1), DateTime(2027, 3, 5)),
          _on(DateTime(2026, 12, 20), DateTime(2026, 12, 22)),
          _on(
            DateTime(2026, 12, 12),
            DateTime(2026, 12, 14),
            s: TripStatus.done,
          ),
          _on(DateTime(2026, 11, 1), DateTime(2026, 11, 3)),
        ],
      ),
      clock: () => DateTime(2026, 12, 11),
    );
    await m.load();

    expect(m.next?.startDate, DateTime(2026, 12, 20));
  });

  test('an expense: digits, more than 0', () {
    expect(validateExpense(''), 'Enter the amount');
    expect(validateExpense('abc'), 'Only digits');
    expect(validateExpense('0'), 'More than 0');
    expect(validateExpense('4 500'), isNull);
  });
}
