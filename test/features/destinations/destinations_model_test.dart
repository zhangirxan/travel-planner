import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/destinations/destinations_model.dart';
import 'package:travel_planner/features/destinations/fake_destination_repository.dart';

void main() {
  test('search -> items from the repository', () async {
    final m = DestinationsModel(FakeDestinationRepository());

    await m.search('a');

    // only names that start with the query, bigger city first
    expect(m.items.map((d) => d.name), ['Almaty', 'Astana']);
    expect(m.loading, isFalse);
    expect(m.error, isNull);
  });

  test('NoConnection sets error', () async {
    final m = DestinationsModel(FakeDestinationRepository(fail: true));

    await m.search('ta');

    expect(m.error, isA<NoConnectionException>());
    expect(m.loading, isFalse);
  });

  test('typing is debounced: one search for "a", "al", "alm"', () {
    fakeAsync((time) {
      final m = DestinationsModel(FakeDestinationRepository());
      final queries = <String>[];
      m.addListener(() => queries.add(m.query));

      m.onQueryChanged('a');
      time.elapse(const Duration(milliseconds: 100));
      m.onQueryChanged('al');
      time.elapse(const Duration(milliseconds: 100));
      m.onQueryChanged('alm');
      time.elapse(const Duration(milliseconds: 500));

      expect(queries.toSet(), {'alm'}); // "a" and "al" never went out
      expect(m.items.single.name, 'Almaty');
    });
  });

  test('empty query clears the list without a request', () async {
    final m = DestinationsModel(FakeDestinationRepository(fail: true));

    await m.search('   ');

    expect(m.items, isEmpty);
    expect(m.error, isNull);
  });
}
