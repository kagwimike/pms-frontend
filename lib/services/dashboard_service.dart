import '../config.dart';
import 'auth_service.dart';
import '../core/api/api_transport.dart';

class DashboardService {
  final AuthService _authService = AuthService();

  Future<Map<String, dynamic>> getCaretakerDashboard() async {
    final token = _authService.accessToken;
    if (token == null) throw Exception('Not authenticated');

    final response = await ApiTransport().get(
      Uri.parse('${AppConfig.apiBaseUrl}/dashboard/caretaker'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final decoded = ApiTransport().decodeResponse(
      response,
      defaultError: 'Failed to load caretaker dashboard',
    );
    return Map<String, dynamic>.from(decoded['data'] as Map? ?? const {});
  }

  Future<Map<String, dynamic>> getVendorDashboard() async {
    final token = _authService.accessToken;
    if (token == null) throw Exception('Not authenticated');

    final response = await ApiTransport().get(
      Uri.parse('${AppConfig.apiBaseUrl}/dashboard/vendor'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final decoded = ApiTransport().decodeResponse(
      response,
      defaultError: 'Failed to load vendor dashboard',
    );
    return Map<String, dynamic>.from(decoded['data'] as Map? ?? const {});
  }
}
