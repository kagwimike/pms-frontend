import '../../../services/api_service.dart';
import '../models/maintenance_request.dart';

class MaintenanceService {
  MaintenanceService({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<List<MaintenanceRequestRecord>> getRequests({String? status}) async {
    final response =
        await _api.getMaintenanceRequests(limit: 50, status: status);
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .map(MaintenanceRequestRecord.fromJson)
        .toList();
  }

  Future<void> createRequest(Map<String, dynamic> data) async {
    await _api.createMaintenanceRequest(data);
  }

  Future<void> updateRequest(
      MaintenanceRequestRecord request, Map<String, dynamic> data) async {
    await _api.updateMaintenanceRequest(request.id, data);
  }

  Future<List<Map<String, dynamic>>> getVendors() async {
    final response = await _api.getVendors(limit: 100);
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .toList();
  }
}
