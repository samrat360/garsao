import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/user.dart';
import 'package:dio/dio.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  String? _token;
  bool _isLoading = false;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;

  final ApiService _apiService = ApiService();

  AuthProvider() {
    _loadAuthData();
  }

  Future<void> _loadAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    if (_token != null) {
      _apiService.setToken(_token!);
    }
    // If we have a token, we could optionally fetch the latest user profile here
    notifyListeners();
  }

  Future<bool> login(String identifier, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.login(identifier, password, 'landlord');
      
      _token = response.token;
      _user = response.user;
      _apiService.setToken(_token!);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      debugPrint('Login error: ${e.response?.data}');
      _isLoading = false;
      notifyListeners();
      // Extract meaningful error message from server response if available
      String errorMessage = 'Connection error';
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data;
        errorMessage = data['message'] ?? data['error'] ?? data.toString();
      } else {
        errorMessage = e.message ?? 'Unknown error';
      }
      throw errorMessage;
    } catch (e) {
      debugPrint('Generic error during login: $e');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    _apiService.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    notifyListeners();
  }

  Future<bool> tenantLogin(String phone, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.tenantLogin(phone, password);
      
      _token = response.token;
      _user = response.user;
      _apiService.setToken(_token!);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      debugPrint('Tenant login error: ${e.response?.data}');
      _isLoading = false;
      notifyListeners();
      String errorMessage = 'Connection error';
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data;
        errorMessage = data['message'] ?? data['error'] ?? data.toString();
      } else {
        errorMessage = e.message ?? 'Unknown error';
      }
      throw errorMessage;
    } catch (e) {
      debugPrint('Generic error during tenant login: $e');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> refreshToken() async {
    try {
      final newToken = await _apiService.refreshToken();
      _token = newToken;
      notifyListeners();
    } catch (e) {
      debugPrint('Token refresh failed: $e');
      // If refresh fails, logout the user
      await logout();
    }
  }

  Future<void> registerDeviceToken(String fcmToken) async {
    try {
      await _apiService.registerDeviceToken(fcmToken);
    } catch (e) {
      debugPrint('Failed to register device token: $e');
      // Don't throw, just log the error
    }
  }
}
