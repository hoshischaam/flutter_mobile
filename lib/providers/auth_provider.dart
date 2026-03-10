import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;

  AuthProvider(this._apiService);

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  // Cek saat app start
  Future<void> checkAuthStatus() async {
    final token = await _apiService.storage.read(key: 'accessToken');
    if (token != null) {
      _isAuthenticated = true;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      await _apiService.login(email, password);
      _isAuthenticated = true;
    } catch (e) {
      rethrow; // Biarkan UI menangani error
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register(String name, String email, String password) async {
    _setLoading(true);
    try {
      await _apiService.register(name, email, password);
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    _setLoading(true);
    try {
      final data = await _apiService.forgotPassword(email);
      return data;
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> resetPasswordWithToken({
    required String tokenId,
    required String token,
    required String newPassword,
  }) async {
    _setLoading(true);
    try {
      await _apiService.resetPasswordWithToken(
        tokenId: tokenId,
        token: token,
        newPassword: newPassword,
      );
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    try {
      await _apiService.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await _apiService.storage.deleteAll();
    _isAuthenticated = false;
    notifyListeners();
    // Anda mungkin perlu memanggil /auth/logout di ApiService
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
