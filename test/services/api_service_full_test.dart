import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gharsacho/services/api_service.dart';
import 'package:gharsacho/models/login_response.dart';
import 'package:gharsacho/models/dashboard_data.dart';
import 'package:gharsacho/models/property.dart';

void main() {
  late ApiService apiService;
  late DioAdapter dioAdapter;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    apiService = ApiService();
    dioAdapter = DioAdapter(dio: apiService.dio);
  });

  group('ApiService Full Tests', () {
    test('login returns LoginResponse on success', () async {
      const route = '/auth/login';
      final mockData = {
        "token": "jwt_token",
        "role": "landlord",
        "user": {
          "id": 1,
          "email": "test@example.com",
          "role": "landlord",
          "full_name": "Test User"
        }
      };

      dioAdapter.onPost(
        route,
        (server) => server.reply(200, mockData),
        data: {
          "identifier": "test@example.com",
          "password": "password",
          "role": "landlord"
        },
      );

      final response = await apiService.login("test@example.com", "password", "landlord");

      expect(response, isA<LoginResponse>());
      expect(response.token, "jwt_token");
      expect(response.user.email, "test@example.com");
    });

    test('getLandlordDashboard returns DashboardData on success', () async {
      const route = '/landlord/dashboard';
      final mockData = {
        "total_tenants": 10,
        "monthly_income": 50000.0,
        "pending_dues": 5000.0,
        "total_properties": 2,
        "occupancy_rate": 85.5,
        "collection_rate": 90.0,
        "retention_rate": 95.0,
        "tenants_due_soon": ["Ram", "Shyam"]
      };

      dioAdapter.onGet(
        route,
        (server) => server.reply(200, mockData),
      );

      final dashboard = await apiService.getLandlordDashboard();

      expect(dashboard, isA<DashboardData>());
      expect(dashboard.totalTenants, 10);
      expect(dashboard.monthlyIncome, 50000.0);
      expect(dashboard.tenantsDueSoon.length, 2);
    });

    test('getProperties returns list of Property on success', () async {
      const route = '/landlord/properties';
      final mockData = [
        {
          "id": 1,
          "name": "My House",
          "address": "KTM",
          "type": "Residential"
        }
      ];

      dioAdapter.onGet(
        route,
        (server) => server.reply(200, mockData),
      );

      final properties = await apiService.getProperties();

      expect(properties, isA<List<Property>>());
      expect(properties.length, 1);
      expect(properties.first.name, "My House");
    });

  });
}
