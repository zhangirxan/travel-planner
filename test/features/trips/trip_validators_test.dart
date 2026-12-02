import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/trip_validators.dart';

void main() {
  group('end date depends on the start date', () {
    final start = DateTime(2027, 3, 20);

    test('after the start is fine', () {
      expect(validateEndDate(start, DateTime(2027, 3, 21)), isNull);
    });

    test('same day or before -> message', () {
      expect(validateEndDate(start, start), isNotNull);
      expect(validateEndDate(start, DateTime(2027, 3, 1)), isNotNull);
    });

    test('no start yet: only "pick a day" matters', () {
      expect(validateEndDate(null, DateTime(2027, 3, 1)), isNull);
      expect(validateEndDate(start, null), 'Pick the last day');
    });
  });

  test('budget: digits, not negative, spaces allowed', () {
    expect(validateBudget('150 000'), isNull);
    expect(validateBudget('0'), isNull);
    expect(validateBudget(''), isNotNull);
    expect(validateBudget('abc'), 'Only digits');
    expect(validateBudget('-5'), 'Can\'t be negative');
  });
}
