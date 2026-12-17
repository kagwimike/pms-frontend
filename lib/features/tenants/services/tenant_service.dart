import '../../../services/api_service.dart';
import '../models/tenant.dart';

class TenantService {
  TenantService({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<List<Tenant>> getTenants() async {
    final response = await _api.getUsers(limit: 100);
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .map(Tenant.fromJson)
        .toList();
  }

  Future<void> createTenant(Map<String, dynamic> data) async {
    await _api.createTenant(data);
  }

  Future<void> archiveTenant(Tenant tenant) async {
    await _api.archiveTenant(tenant.id);
  }
}
