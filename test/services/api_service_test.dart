import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gharsacho/services/api_service.dart';
import 'package:gharsacho/models/tenant.dart';

void main() {
  late ApiService apiService;
  late DioAdapter dioAdapter;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    apiService = ApiService();
    dioAdapter = DioAdapter(dio: apiService.dio);
  });

  group('ApiService Tests', () {
    test('getTenants returns a list of tenants when API call is successful', () async {
      const route = '/landlord/tenants';
      final mockResponse = [
        {
          "id": 1,
          "full_name": "Ram Bahadur",
          "phone": "9800000000",
          "rent_amount": 15000,
          "deposit_amount": 30000,
          "start_date": "2024-01-01",
          "property_id": 10,
          "profile_photo": null,
          "contract_file": null,
          "token": null
        }
      ];

      dioAdapter.onGet(
        route,
        (server) => server.reply(200, mockResponse),
      );

      final tenants = await apiService.getTenants();

      expect(tenants, isA<List<Tenant>>());
      expect(tenants.length, 1);
      expect(tenants.first.fullName, 'Ram Bahadur');
      expect(tenants.first.rentAmount, 15000.0);
    });

    test('getTenants throws an exception when API call fails', () async {
      const route = '/landlord/tenants';

      dioAdapter.onGet(
        route,
        (server) => server.reply(500, {'message': 'Internal Server Error'}),
      );

      expect(() => apiService.getTenants(), throwsException);
    });
  });
}
