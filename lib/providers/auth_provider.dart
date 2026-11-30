import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._prefs);
  final SharedPreferencesAsync _prefs;

  bool _isAuthenticated = false;
  String _email = '';
  String _displayName = 'Listener';
  bool get isAuthenticated => _isAuthenticated;
  String get email => _email;
  String get displayName => _displayName;

  Future<void> restore() async {
    _isAuthenticated = await _prefs.getBool('desvelo.auth.signed_in') ?? false;
    _email = await _prefs.getString('desvelo.auth.email') ?? '';
    _displayName = await _prefs.getString('desvelo.auth.name') ?? 'Listener';
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    if (email.trim().isEmpty || password.length < 6) {
      throw ArgumentError('Enter a valid email and a password with at least 6 characters.');
    }
    _email = email.trim();
    _displayName = _email.split('@').first
        .replaceAll(RegExp(r'[._-]+'), ' ')
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1))
        .join(' ');
    await _persist(true);
  }

  Future<void> signUp(String name, String email, String password) async {
    if (name.trim().length < 2 || email.trim().isEmpty || password.length < 8) {
      throw ArgumentError('Please complete all fields using a valid email and an 8-character password.');
    }
    _displayName = name.trim();
    _email = email.trim();
    await _persist(true);
  }

  Future<void> enterDemoMode() async {
    _displayName = 'Alex Morgan';
    _email = 'alex@desvelo.demo';
    await _persist(true);
  }

  Future<void> updateProfile(String name, String email) async {
    _displayName = name.trim();
    _email = email.trim();
    await _prefs.setString('desvelo.auth.name', _displayName);
    await _prefs.setString('desvelo.auth.email', _email);
    notifyListeners();
  }

  Future<void> signOut() async {
    _isAuthenticated = false;
    await _persist(false);
  }

  Future<void> _persist(bool signedIn) async {
    _isAuthenticated = signedIn;
    await _prefs.setBool('desvelo.auth.signed_in', signedIn);
    await _prefs.setString('desvelo.auth.email', _email);
    await _prefs.setString('desvelo.auth.name', _displayName);
    notifyListeners();
  }
}
