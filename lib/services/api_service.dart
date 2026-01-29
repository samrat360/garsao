import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tenant.dart';
import '../models/user.dart';
import '../models/login_response.dart';
import '../models/property.dart';
import '../models/unit.dart';
import '../models/transaction.dart';
import '../models/maintenance_request.dart';
import '../models/dashboard_data.dart';
import '../models/tenant_ledger.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  late Dio dio;
  String? _authToken;

  static const String baseUrl = "https://api.gharsacho.com/api/v1";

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
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
      },
      validateStatus: (status) {
        return status! < 500; // Let us handle 4xx errors
      },
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        String? token = _authToken;
        if (token == null) {
          final prefs = await SharedPreferences.getInstance();
          token = prefs.getString('auth_token');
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
          _authToken = null;
          // Ideally trigger a logout flow here
        }
        return handler.next(e);
      },
    ));
  }

  static String getImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    if (path.startsWith('/uploads') || path.startsWith('uploads')) {
      final cleanPath = path.startsWith('/') ? path : '/$path';
      return "https://api.gharsacho.com$cleanPath";
    }
    return path;
  }

  // --- Authentication ---

  Future<LoginResponse> login(String identifier, String password, String role) async {
    try {
      final response = await dio.post('/auth/login', data: {
        'identifier': identifier,
        'password': password,
        'role': role,
      });
      return LoginResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<LoginResponse> tenantLogin(String phone, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final mockUser = User(
      id: 2,
      email: 'tenant@example.com',
      role: 'TENANT',
      fullName: 'Jane Smith',
      phone: phone,
      address: 'Lalitpur, Nepal',
      profilePhoto: 'https://picsum.photos/200?random=1',
      isActive: true,
      isApproved: true,
    );
    return LoginResponse(token: 'mock_token', role: 'TENANT', user: mockUser);
  }

  Future<dynamic> registerLandlord(Map<String, dynamic> data, File? profilePhoto) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return {'message': 'Mock registration successful'};
  }

  Future<void> forgotPassword(String email) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> verifyOtpAndReset(String email, String otp, String newPassword) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> registerDeviceToken(String fcmToken) async {
    // Mock - do nothing
  }

  Future<String> refreshToken() async {
    return 'mock_refreshed_token';
  }


  // --- Landlord Module ---

  Future<DashboardData> getLandlordDashboard() async {
    try {
      final response = await dio.get('/landlord/dashboard');
      return DashboardData.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<User> getLandlordProfile() async {
    try {
      final response = await dio.get('/landlord/profile');
      return User.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateLandlordProfile(Map<String, String> data) async {
    try {
      await dio.put('/landlord/profile', data: data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    try {
      await dio.post('/landlord/change-password', data: {
        'old_password': oldPassword,
        'new_password': newPassword,
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Property>> getProperties() async {
    try {
      final response = await dio.get('/landlord/properties');
      if (response.data is List) {
        return (response.data as List).map((x) => Property.fromJson(x)).toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addProperty(Property property) async {
    try {
      await dio.post('/landlord/properties', data: property.toJson());
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> deleteProperty(int id) async {
    try {
      await dio.delete('/landlord/properties/$id');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProperty(int id, Property property) async {
    try {
      await dio.put('/landlord/properties/$id', data: property.toJson());
    } catch (e) {
      rethrow;
    }
  }


  Future<List<Unit>> getUnits() async {
    try {
      final response = await dio.get('/landlord/units');
      if (response.data is List) {
        return (response.data as List).map((x) => Unit.fromJson(x)).toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addUnit(Unit unit) async {
    try {
      await dio.post('/landlord/units', data: unit.toJson());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateUnit(int id, Unit unit) async {
    try {
      await dio.put('/landlord/units/$id', data: unit.toJson());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteUnit(int id) async {
    try {
      await dio.delete('/landlord/units/$id');
    } catch (e) {
      rethrow;
    }
  }


  Future<List<Tenant>> getTenants() async {
    try {
      final response = await dio.get('/landlord/tenants');
      if (response.data is List) {
        return (response.data as List).map((x) => Tenant.fromJson(x)).toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addTenant(Tenant tenant, File? contract, File? profilePhoto) async {
    try {
      final formData = FormData.fromMap({
        'full_name': tenant.fullName,
        'phone': tenant.phone,
        'property_id': tenant.propertyId,
        'unit_id': tenant.unitId,
        'rent_amount': tenant.rentAmount,
        'security_deposit': tenant.depositAmount,
        'start_date': tenant.startDate,
      });

      if (contract != null) {
        formData.files.add(MapEntry(
          'contract_file',
          await MultipartFile.fromFile(contract.path),
        ));
      }

      if (profilePhoto != null) {
        formData.files.add(MapEntry(
          'profile_photo',
          await MultipartFile.fromFile(profilePhoto.path),
        ));
      }

      await dio.post('/landlord/tenants', data: formData);
    } catch (e) {
      rethrow;
    }
  }

  Future<Tenant> getTenantDetail(int id) async {
    try {
      final response = await dio.get('/landlord/tenants/$id');
      return Tenant.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateTenant(int id, Tenant tenant, File? contract, File? profilePhoto) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> deleteTenant(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }


  Future<List<Transaction>> getTransactions() async {
    try {
      final response = await dio.get('/landlord/transactions');
      if (response.data is List) {
        return (response.data as List).map((x) => Transaction.fromJson(x)).toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    try {
      await dio.post('/landlord/transactions', data: transaction.toJson());
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> updateTransaction(int id, Transaction transaction) async {
    try {
      await dio.put('/landlord/transactions/$id', data: transaction.toJson());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteTransaction(int id) async {
    try {
      await dio.delete('/landlord/transactions/$id');
    } catch (e) {
      rethrow;
    }
  }

  // --- Tenant Module ---

  Future<Tenant> getTenantProfile() async {
    try {
      final response = await dio.get('/tenant/profile');
      return Tenant.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<TenantLedger> getTenantLedger() async {
    try {
      final response = await dio.get('/tenant/ledger');
      return TenantLedger.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
  
  Future<String?> getTenantContract() async {
    return 'https://example.com/mock-contract.pdf';
  }

  Future<List<MaintenanceRequest>> getMaintenanceRequests() async {
    try {
      final response = await dio.get('/tenant/requests');
      if (response.data is List) {
        return (response.data as List).map((x) => MaintenanceRequest.fromJson(x)).toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> createMaintenanceRequest(String title, String description, String priority, List<String> photos) async {
    try {
      await dio.post('/tenant/requests', data: {
        'title': title,
        'description': description,
        'priority': priority,
        'photos': photos,
      });
    } catch (e) {
      rethrow;
    }
  }
}
