import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_planner/features/auth/auth_model.dart';
import 'package:travel_planner/features/settings/settings_model.dart';
import 'package:travel_planner/features/settings/settings_screen.dart';

import '../../fakes/memory_secure_store.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('dark mode switch: the model flips first, prefs keep it', (
    tester,
  ) async {
    final prefs = SharedPreferencesAsync();
    final settings = SettingsModel(prefs, dark: false);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider(
            create: (_) => AuthModel(MemorySecureStore('t'), token: 't'),
          ),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );

    await tester.tap(find.text('Dark mode'));
    await tester.pump();

    expect(settings.dark, isTrue);
    expect(await prefs.getBool('darkMode'), isTrue);
  });

  testWidgets('sign out asks first; Cancel keeps the user signed in', (
    tester,
  ) async {
    final auth = AuthModel(MemorySecureStore('t'), token: 't');
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => SettingsModel(SharedPreferencesAsync(), dark: false),
          ),
          ChangeNotifierProvider.value(value: auth),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(auth.signedIn, isTrue);
  });

  test('removeAvatar: no path in the model, none in prefs', () async {
    final prefs = SharedPreferencesAsync();
    final settings = SettingsModel(prefs, dark: false);
    await settings.setAvatar('/docs/avatar.jpg');

    await settings.removeAvatar();

    expect(settings.avatarPath, isNull);
    expect(await prefs.getString('avatarPath'), isNull);
  });
}
