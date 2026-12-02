import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_planner/app.dart';
import 'package:travel_planner/features/auth/auth_model.dart';
import 'package:travel_planner/features/auth/login_screen.dart';
import 'package:travel_planner/features/destinations/destinations_model.dart';
import 'package:travel_planner/features/destinations/fake_destination_repository.dart';
import 'package:travel_planner/features/home/home_shell.dart';
import 'package:travel_planner/features/settings/settings_model.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

import 'fakes/memory_secure_store.dart';

Widget _app(AuthModel auth) => MultiProvider(
  providers: [
    ChangeNotifierProvider(
      create: (_) => SettingsModel(SharedPreferencesAsync(), dark: false),
    ),
    ChangeNotifierProvider.value(value: auth),
    ChangeNotifierProvider(
      create: (_) => DestinationsModel(FakeDestinationRepository()),
    ),
    ChangeNotifierProvider(create: (_) => TripsModel(FakeTripRepository())),
  ],
  child: const App(),
);

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('auth gate: no token -> login, a token -> the tabs', (
    tester,
  ) async {
    await tester.pumpWidget(_app(AuthModel(MemorySecureStore())));
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.pumpWidget(_app(AuthModel(MemorySecureStore(), token: 't')));
    await tester.pump();
    expect(find.byType(HomeShell), findsOneWidget);
  });

  testWidgets('a 401 while signed in goes back to login with a reason', (
    tester,
  ) async {
    final auth = AuthModel(MemorySecureStore('t'), token: 't');
    await tester.pumpWidget(_app(auth));

    await auth.expire();
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.textContaining('session expired'), findsOneWidget);
  });
}
