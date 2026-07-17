import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/password_hash.dart';
import '../../repositories/data_repository.dart';

class AuthProvider extends ChangeNotifier {
  final DataRepository _repository;
  bool _isLoggedIn = false;
  bool _rememberMe = false;

  AuthProvider(this._repository) {
    _checkSavedSession();
  }

  bool get isLoggedIn => _isLoggedIn;
  bool get rememberMe => _rememberMe;

  // Check if session was saved via Remember Me
  Future<void> _checkSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _rememberMe = prefs.getBool('rememberMe') ?? false;
    if (_isLoggedIn) {
      notifyListeners();
    }
  }

  // Attempt login
  Future<bool> login(String username, String password, bool remember) async {
    // Check local credentials
    if (username.trim().toLowerCase() != 'admin') {
      return false; // Only admin user exists
    }

    final inputHash = hashPassword(password);
    final storedHash = _repository.data.settings.passwordHash;

    if (inputHash == storedHash) {
      _isLoggedIn = true;
      _rememberMe = remember;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', _isLoggedIn);
      await prefs.setBool('rememberMe', _rememberMe);

      notifyListeners();
      return true;
    }
    return false;
  }

  // Logout user
  Future<void> logout() async {
    _isLoggedIn = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    // If remember me is false, also clear rememberMe preference
    if (!_rememberMe) {
      await prefs.remove('rememberMe');
    }
    notifyListeners();
  }

  // Change password and update storage settings
  Future<void> changePassword(String newPassword) async {
    final newHash = hashPassword(newPassword);
    final updatedSettings =
        _repository.data.settings.copyWith(passwordHash: newHash);
    _repository.updateSettings(updatedSettings);
    notifyListeners();
  }

  // Check if using default password
  bool isUsingDefaultPassword() {
    const defaultHash =
        '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918'; // SHA-256 for admin123
    return _repository.data.settings.passwordHash == defaultHash;
  }
}
