import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';
import 'wrong_password_exception.dart';

class AuthModel extends ChangeNotifier {
  // main() reads the token before runApp and passes it here
  AuthModel(this._store, {this._token});

  final SecureStore _store;
  String? _token;
  bool _expired = false;

  bool get signedIn => _token != null;

  // true right after a 401 kicked the user out, the login screen says why
  bool get expired => _expired;

  // only for the debug "copy token" tile, never printed
  String? get token => _token;

  // fake server: any password with 8+ characters is fine
  Future<void> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (password.length < 8) throw const WrongPasswordException();
    final token = 'tok_${email.toLowerCase().hashCode}';
    await _store.saveToken(token);
    _token = token;
    _expired = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    notifyListeners();
  }

  // ApiClient calls this on a 401
  Future<void> expire() async {
    if (_token == null) return;
    _expired = true;
    await logout();
  }
}
