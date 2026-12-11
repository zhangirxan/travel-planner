import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// small values that are not secret: prefs. read in main() before runApp
class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    this._fahrenheit = false,
    this._avatarPath,
    this._devHost,
  });

  final SharedPreferencesAsync _prefs;

  bool _dark;
  bool _fahrenheit; // the weather in °F: asked from Open-Meteo, not converted
  String? _avatarPath;
  String? _devHost; // debug builds only

  bool get dark => _dark;
  bool get fahrenheit => _fahrenheit;
  String? get avatarPath => _avatarPath;
  String? get devHost => _devHost;

  // screen first, disk after: the switch must not wait for the write
  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setFahrenheit(bool v) async {
    _fahrenheit = v;
    notifyListeners();
    await _prefs.setBool('fahrenheit', v);
  }

  Future<void> setAvatar(String path) async {
    _avatarPath = path;
    notifyListeners();
    await _prefs.setString('avatarPath', path);
  }

  // back to the empty person icon; the screen deletes the file itself
  Future<void> removeAvatar() async {
    _avatarPath = null;
    notifyListeners();
    await _prefs.remove('avatarPath');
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
