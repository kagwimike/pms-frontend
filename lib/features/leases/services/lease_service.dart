import '../../../services/api_service.dart';
import '../models/lease_record.dart';

class LeaseService {
  LeaseService({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<List<LeaseRecord>> getLeases({String? status}) async {
    final response = await _api.getLeases(limit: 100, status: status);
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .map(LeaseRecord.fromJson)
        .toList();
  }

  Future<void> createLease(Map<String, dynamic> data) async {
    await _api.createLease(data);
  }

  Future<void> updateStatus(LeaseRecord lease, String status) async {
    await _api.updateLease(lease.id, {'status': status});
  }

  Future<List<Map<String, dynamic>>> getCreateOptions() async {
    final unitResponse = await _api.getUnits(limit: 100, status: 'VACANT');
    final tenantResponse = await _api.getUsers(limit: 100);
    final units = ApiService.extractList(unitResponse)
        .whereType<Map<String, dynamic>>()
        .toList();
    final tenants = ApiService.extractList(tenantResponse)
        .whereType<Map<String, dynamic>>()
        .where((tenant) => tenant['role'] == 'TENANT')
        .toList();
    return <Map<String, dynamic>>[
      {'units': units},
      {'tenants': tenants},
    ];
  }
}
