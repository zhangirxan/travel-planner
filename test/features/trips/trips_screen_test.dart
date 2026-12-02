import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trips_model.dart';
import 'package:travel_planner/features/trips/trips_screen.dart';

// a server that answers 503 to the first call and works after that
class _FlakyRepo extends FakeTripRepository {
  int calls = 0;

  @override
  Future<List<Trip>> getAll() async {
    if (calls++ == 0) throw const ServerException(503);
    return super.getAll();
  }
}

Widget _screen(TripsModel m) => ChangeNotifierProvider.value(
  value: m,
  child: MaterialApp(home: TripsScreen(onExplore: () {})),
);

void main() {
  testWidgets('ServerException(503): the status in the text, Retry works', (
    tester,
  ) async {
    final m = TripsModel(_FlakyRepo());
    await m.load();
    await tester.pumpWidget(_screen(m));

    expect(find.textContaining('503'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Istanbul'), findsOneWidget);
  });

  testWidgets('no trips: a sentence and an action', (tester) async {
    final m = TripsModel(FakeTripRepository(seed: const []));
    await m.load();
    await tester.pumpWidget(_screen(m));

    expect(find.text('No trips yet'), findsOneWidget);
    expect(find.text('Find a city'), findsOneWidget);
  });
}
