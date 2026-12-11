import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/destinations/destinations_model.dart';
import 'package:travel_planner/features/destinations/destinations_screen.dart';
import 'package:travel_planner/features/destinations/fake_destination_repository.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

Widget _screen(DestinationsModel m) => MultiProvider(
  providers: [
    ChangeNotifierProvider.value(value: m),
    // never loaded: no trips, no countdown card, the plain hint shows
    ChangeNotifierProvider(create: (_) => TripsModel(FakeTripRepository())),
  ],
  child: const MaterialApp(home: DestinationsScreen()),
);

void main() {
  testWidgets('first launch says what to do', (tester) async {
    await tester.pumpWidget(
      _screen(DestinationsModel(FakeDestinationRepository())),
    );

    expect(find.text('Search a city to start planning a trip'), findsOneWidget);
  });

  testWidgets(
    'offline with nothing cached: offline view, Retry searches again',
    (tester) async {
      final m = DestinationsModel(FakeDestinationRepository(fail: true));
      await m.search('ta');
      await tester.pumpWidget(_screen(m));

      expect(find.text('No connection'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();

      expect(
        find.text('No connection'),
        findsOneWidget,
      ); // still offline, asked again
    },
  );

  testWidgets('results: a list on a phone, a grid from 600 px', (tester) async {
    final m = DestinationsModel(FakeDestinationRepository());
    await m.search('as');

    // a phone: 1080 x 2400 px at 3x = 360 dp wide
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_screen(m));

    expect(find.text('Astana'), findsOneWidget);
    expect(find.byType(GridView), findsNothing);

    // a tablet in landscape: 1280 dp
    tester.view.physicalSize = const Size(2560, 1600);
    tester.view.devicePixelRatio = 2;
    await tester.pumpAndSettle();

    expect(find.byType(GridView), findsOneWidget);
  });
}
