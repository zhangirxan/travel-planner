import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../trips/trip_status.dart';

// small values that are not secret: prefs. read in main() before runApp
class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    this._defaultFilter,
    this._avatarPath,
    this._devHost,
  });

  final SharedPreferencesAsync _prefs;

  bool _dark;
  TripStatus? _defaultFilter;
  String? _avatarPath;
  String? _devHost; // debug builds only

  bool get dark => _dark;
  TripStatus? get defaultFilter => _defaultFilter;
  String? get avatarPath => _avatarPath;
  String? get devHost => _devHost;

  // screen first, disk after: the switch must not wait for the write
  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setDefaultFilter(TripStatus? s) async {
    _defaultFilter = s;
    notifyListeners();
    if (s == null) {
      await _prefs.remove('tripFilter');
    } else {
      await _prefs.setString('tripFilter', s.name);
    }
  }

  Future<void> setAvatar(String path) async {
    _avatarPath = path;
    notifyListeners();
    await _prefs.setString('avatarPath', path);
  }

  Future<void> setDevHost(String? host) async {
    _devHost = host;
    notifyListeners();
    if (host == null) {
      await _prefs.remove('devTripsHost');
    } else {
      await _prefs.setString('devTripsHost', host);
    }
  }
}
