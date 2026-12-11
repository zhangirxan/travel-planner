import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/format.dart';

void main() {
  test('dateRange says the month and the year once', () {
    expect(
      dateRange(DateTime(2026, 12, 17), DateTime(2026, 12, 20)),
      '17 – 20 Dec 2026',
    );
    expect(
      dateRange(DateTime(2026, 12, 28), DateTime(2027, 1, 3)),
      '28 Dec 2026 – 3 Jan 2027',
    );
    expect(
      dateRange(DateTime(2027, 3, 30), DateTime(2027, 4, 2)),
      '30 Mar – 2 Apr 2027',
    );
  });

  test('whenText, nightsText, people, money', () {
    final today = DateTime(
      2026,
      12,
      11,
      18,
      30,
    ); // the time of day must not matter
    String when(int a, int b) =>
        whenText(DateTime(2026, 12, 11 + a), DateTime(2026, 12, 11 + b), today);
    expect(when(6, 9), 'In 6 days');
    expect(when(1, 3), 'Starts tomorrow');
    expect(when(-2, 1), 'Trip in progress · 1 day left');
    expect(when(-2, 3), 'Trip in progress · 3 days left');
    expect(when(-9, -3), 'Ended 3 days ago');
    expect(nightsText(1), '1 night');
    expect(people(13010112), '13.0 M');
    expect(people(25435), '25 435');
    expect(money(500000), '500 000 ₸');
  });
}
