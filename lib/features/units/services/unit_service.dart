import '../../../services/api_service.dart';
import '../models/unit_record.dart';

class UnitService {
  UnitService({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<List<UnitRecord>> getUnits({String? status}) async {
    final response = await _api.getUnits(limit: 100, status: status);
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .map(UnitRecord.fromJson)
        .toList();
  }

  Future<List<Map<String, dynamic>>> getProperties() async {
    final response = await _api.getProperties(limit: 50);
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  Future<void> createUnit(Map<String, dynamic> data) async {
    await _api.createUnit(data);
  }

  Future<void> updateUnit(UnitRecord unit, Map<String, dynamic> data) async {
    await _api.updateUnit(unit.id, data);
  }

  Future<void> deleteUnit(UnitRecord unit) async {
    await _api.deleteUnit(unit.id);
  }

  Future<Map<String, dynamic>?> getSubscription() async {
    final response = await _api.getCurrentSubscription();
    if (response['success'] == true && response['data'] is Map) {
      return Map<String, dynamic>.from(response['data'] as Map);
    }
    return null;
  }
}
