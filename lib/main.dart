import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/destinations/destination_repository.dart';
import 'features/destinations/destinations_cache.dart';
import 'features/destinations/destinations_model.dart';
import 'features/destinations/fake_destination_repository.dart';
import 'features/destinations/photo_repository.dart';
import 'features/money/rates_repository.dart';
import 'features/settings/settings_model.dart';
import 'features/trips/fake_trip_repository.dart';
import 'features/trips/trip_repository.dart';
import 'features/trips/trip_status.dart';
import 'features/trips/trips_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // before any plugin

  // read from disk before the first frame: no flash of the wrong theme
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final filter = await prefs.getString('tripFilter'); // String?
  final avatar = await prefs.getString('avatarPath');
  final fahrenheit = await prefs.getBool('fahrenheit') ?? false;
  // the developer host switch only exists in debug builds
  final devHost = kDebugMode ? await prefs.getString('devTripsHost') : null;

  const store = SecureStore();
  final token = await store.readToken();
  final auth = AuthModel(store, token: token);

  // composition root: the only place that names the real classes
  final geo = ApiClient(store, host: Env.geoHost);
  final weather = ApiClient(store, host: Env.weatherHost);
  final ratesApi = ApiClient(store, host: Env.ratesHost);
  final wiki = ApiClient(store, host: Env.photosHost, basePath: '/api/rest_v1');
  final tripsApi =
      ApiClient(store, host: devHost ?? Env.tripsHost, sendToken: true)
        // a 401 from my server sends the user back to login
        ..onUnauthorized = auth.expire;

  final DestinationRepository destinations = Env.useFakes
      ? FakeDestinationRepository()
      : HttpDestinationRepository(geo, weather, const DestinationsCache());
  final PhotoRepository photos = Env.useFakes
      ? const NoPhotoRepository()
      : WikipediaPhotoRepository(wiki);
  final RatesRepository rates = Env.useFakes
      ? const FakeRatesRepository()
      : HttpRatesRepository(ratesApi);
  final TripRepository trips = Env.useFakes
      ? FakeTripRepository()
      : HttpTripRepository(tripsApi);

  final lastFilter = filter == null ? null : TripStatus.fromName(filter);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            fahrenheit: fahrenheit,
            avatarPath: avatar,
            devHost: devHost,
          ),
        ),
        ChangeNotifierProvider.value(value: auth),
        Provider<PhotoRepository?>.value(value: photos),
        Provider<RatesRepository?>.value(value: rates),
        ChangeNotifierProvider(create: (_) => DestinationsModel(destinations)),
        ChangeNotifierProvider(
          create: (_) => TripsModel(
            trips,
            filter: lastFilter,
            // remembered by itself, no setting for it
            onFilterChanged: (s) => s == null
                ? prefs.remove('tripFilter')
                : prefs.setString('tripFilter', s.name),
          )..load(),
        ),
      ],
      child: const App(),
    ),
  );
}
