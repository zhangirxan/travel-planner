import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/destinations/destination.dart';
import 'features/destinations/destination_detail_screen.dart';
import 'features/home/home_shell.dart';
import 'features/settings/about_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/trips/trip.dart';
import 'features/trips/trip_detail_screen.dart';
import 'features/trips/trip_form_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  static final navigatorKey = GlobalKey<NavigatorState>();

  static const _seed = Color(0xFF00897B);

  Route<dynamic>? _route(RouteSettings s) {
    final Widget? screen = switch ((s.name, s.arguments)) {
      (Routes.destination, final Destination d) => DestinationDetailScreen(d),
      (Routes.trip, final Trip t) => TripDetailScreen(t),
      (Routes.tripForm, final Trip t) => TripFormScreen(t),
      (Routes.about, _) => const AboutScreen(),
      _ => null,
    };
    if (screen == null) return null;
    return MaterialPageRoute<Object?>(settings: s, builder: (_) => screen);
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsModel>().dark;
    final signedIn = context.watch<AuthModel>().signedIn;
    if (!signedIn) {
      // signed out from a pushed screen (or a 401): drop everything above home
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => navigatorKey.currentState?.popUntil((r) => r.isFirst),
      );
    }
    return MaterialApp(
      title: 'Travel planner',
      navigatorKey: navigatorKey,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: _seed)),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      ),
      // the first screen depends on the stored token
      home: signedIn ? const HomeShell() : const LoginScreen(),
      onGenerateRoute: _route,
    );
  }
}
