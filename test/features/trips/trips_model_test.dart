import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/destinations/fake_destination_repository.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_status.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

// the fake's seed: Istanbul 2027-03-20 (planned), Astana 2026-09-01 (done)
TripsModel _model({bool fail = false}) => TripsModel(
  FakeTripRepository(fail: fail),
  clock: () => DateTime(2026, 12, 3),
);

void main() {
  test('load -> items from the repository', () async {
    final m = _model();

    await m.load();

    expect(m.items, hasLength(2));
    expect(m.loading, isFalse);
    expect(m.error, isNull);
  });

  test('NoConnection sets error', () async {
    final m = _model(fail: true);

    await m.load();

    expect(m.error, isA<NoConnectionException>());
    expect(m.loading, isFalse);
  });

  test('filter is a getter; the server list is not changed in place', () async {
    final m = _model();
    await m.load();
    final before = List.of(m.items);

    m.setFilter(TripStatus.done);

    expect(m.visible.single.cityName, 'Astana');
    expect(m.items, before);
  });

  test('visible is sorted by start date', () async {
    final m = _model();
    await m.load();

    expect(m.visible.map((t) => t.cityName), ['Astana', 'Istanbul']);
  });

  test('join: trips for one city of the catalogue', () async {
    final m = _model();
    await m.load();
    final astana = FakeDestinationRepository.all.firstWhere(
      (d) => d.name == 'Astana',
    );

    expect(m.tripsFor(astana.id), hasLength(1));
    expect(m.tripsFor(-1), isEmpty);
  });

  test('upcoming count ignores done and past trips', () async {
    final m = _model();
    await m.load();

    expect(m.upcomingCount, 1); // only Istanbul
  });

  test('save adds the server answer (with its id), not the draft', () async {
    final m = _model();
    await m.load();
    final draft = Trip.draft(
      FakeDestinationRepository.all.first,
      start: DateTime(2027, 1, 10),
    );

    final saved = await m.save(draft);

    expect(saved.id, isNotNull);
    expect(m.items, contains(saved));
    expect(m.upcomingCount, 2);
  });

  test('remove takes the trip out after the server said yes', () async {
    final m = _model();
    await m.load();

    await m.remove(m.items.first);

    expect(m.items, hasLength(1));
  });

  test('a filter tap is reported, main.dart saves it for the next launch', () {
    final saved = <TripStatus?>[];
    final m = TripsModel(FakeTripRepository(), onFilterChanged: saved.add);

    m.setFilter(TripStatus.booked);
    m.setFilter(null);

    expect(saved, [TripStatus.booked, null]);
  });
}
