import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tenant.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  late Dio dio;
  String? _authToken;

  // Use 10.0.2.2 for Android emulator to access localhost
  static const String baseUrl = "https://gharsacho.com/api/v1";

  factory ApiService() {
    return _instance;
  }

  void setToken(String token) {
    _authToken = token;
  }

  void clearToken() {
    _authToken = null;
  }

  ApiService._internal() {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Try memory first, then storage
        String? token = _authToken;
        if (token == null) {
          final prefs = await SharedPreferences.getInstance();
          token = prefs.getString('auth_token');
          // Update memory if found in storage
          if (token != null) {
            _authToken = token;
          }
        }
        
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        if (e.response?.statusCode == 401) {
          // Handle unauthorized error
          _authToken = null; // Clear invalid token
        }
        return handler.next(e);
      },
    ));
  }

  // Handle image path prepend as per guide
  static String getImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    if (path.startsWith('/uploads') || path.startsWith('uploads')) {
      final cleanPath = path.startsWith('/') ? path : '/$path';
      return "https://gharsacho.com$cleanPath";
    }
    return path;
  }

  Future<List<Tenant>> getTenants() async {
    try {
      final response = await dio.get('/landlord/tenants');
      final List data = response.data;
      return data.map((json) => Tenant.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load tenants: $e');
    }
  }
}
