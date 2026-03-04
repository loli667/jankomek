import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    _restoreSession();
  }

  final _service = AuthService();
  static const _tokenKey = 'auth_token';
  String? _token;
  UserModel? _user;
  bool _loading = false;
  bool _initialized = false;

  String? get token => _token;
  UserModel? get user => _user;
  bool get isAuthenticated => _token != null && _user != null;
  bool get needsOnboarding =>
      isAuthenticated && !(_user?.onboardingCompleted ?? true);
  bool get loading => _loading;
  bool get initialized => _initialized;

  Future<void> login(String email, String password) async {
    await _authenticate(email, password);
  }

  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    int? age,
    String? emergencyPhone,
  }) async {
    _loading = true;
    notifyListeners();
    try {
      await _service.register(
        email: email,
        password: password,
        fullName: fullName,
        age: age,
        emergencyPhone: emergencyPhone,
      );
      final token = await _service.login(email, password);
      final user = await _service.fetchProfile(token);
      _token = token;
      _user = user;
      await _persistToken(token);
    } catch (_) {
      _token = null;
      _user = null;
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> _authenticate(String email, String password) async {
    _loading = true;
    notifyListeners();
    try {
      final token = await _service.login(email, password);
      final user = await _service.fetchProfile(token);
      _token = token;
      _user = user;
      await _persistToken(token);
    } catch (_) {
      _token = null;
      _user = null;
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refreshProfile() async {
    if (_token == null) return;
    _user = await _service.fetchProfile(_token!);
    notifyListeners();
  }

  Future<void> updateProfile(
      {String? fullName, int? age, String? emergencyPhone}) async {
    if (_token == null) return;
    _user = await _service.updateProfile(_token!, {
      if (fullName != null) 'full_name': fullName,
      if (age != null) 'age': age,
      if (emergencyPhone != null) 'emergency_phone': emergencyPhone,
    });
    notifyListeners();
  }

  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    if (_token == null) return;
    await _service.changePassword(_token!, currentPassword, newPassword);
  }

  Future<PasswordResetRequestResult> requestPasswordReset(String email) {
    return _service.requestPasswordReset(email);
  }

  Future<void> resetPassword(String token, String newPassword) {
    return _service.resetPassword(token, newPassword);
  }

  Future<void> completeOnboarding({
    required List<String> focusAreas,
    required List<String> supportGoals,
    required String preferredCheckInTime,
    required List<String> copingStrategies,
  }) async {
    if (_token == null) return;
    _loading = true;
    notifyListeners();
    try {
      _user = await _service.completeOnboarding(
        _token!,
        focusAreas: focusAreas,
        supportGoals: supportGoals,
        preferredCheckInTime: preferredCheckInTime,
        copingStrategies: copingStrategies,
      );
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> exportMyData() async {
    if (_token == null) return {};
    return _service.exportMyData(_token!);
  }

  Future<void> deleteAccount() async {
    if (_token == null) return;
    await _service.deleteAccount(_token!);
    await logout();
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    _loading = false;
    await _persistToken(null);
    notifyListeners();
  }

  Future<void> _restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final storedToken = prefs.getString(_tokenKey);
    if (storedToken != null) {
      try {
        _token = storedToken;
        _user = await _service.fetchProfile(storedToken);
      } catch (_) {
        await prefs.remove(_tokenKey);
        _token = null;
        _user = null;
      }
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> _persistToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null) {
      await prefs.remove(_tokenKey);
    } else {
      await prefs.setString(_tokenKey, token);
    }
  }
}
