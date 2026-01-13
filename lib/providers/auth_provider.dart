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

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.dio.post('/auth/login', data: {
        'identifier': email,
        'password': password,
        'role': 'landlord',
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('Login Response: ${response.data}'); // Debug logging
        final tokenData = response.data['token'];
        final userData = response.data['user'];

        if (tokenData == null) {
           throw 'Token is null in response';
        }
        
        _token = tokenData.toString();
        
        if (userData == null) {
           throw 'User data is null in response';
        }
        // print keys for debugging
        debugPrint('User keys: ${userData.keys.toList()}');

        _user = User.fromJson(userData);

        _apiService.setToken(_token!);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        
        _isLoading = false;
        notifyListeners();
        return true;
      }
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
}
