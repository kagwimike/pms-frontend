import '../../../services/api_service.dart';
import '../models/inspection_record.dart';

class InspectionService {
  InspectionService({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<List<InspectionRecord>> getInspections() async {
    final response = await _api.getInspections(limit: 100);
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .map(InspectionRecord.fromJson)
        .toList();
  }

  Future<Map<String, dynamic>> getInspection(int id) async {
    final response = await _api.getInspection(id);
    return ApiService.extractMap(response);
  }

  Future<void> createInspection(Map<String, dynamic> data) async {
    await _api.createInspection(data);
  }

  Future<void> updateInspection(int id, Map<String, dynamic> data) async {
    await _api.updateInspection(id, data);
  }

  Future<Map<String, dynamic>> getCatalog() async {
    final response = await _api.getInspectionCatalog();
    return ApiService.extractMap(response);
  }

  Future<void> addDamage(int inspectionId, Map<String, dynamic> data) async {
    await _api.addInspectionDamage(inspectionId, data);
  }

  Future<void> deleteDamage(int damageId) async {
    await _api.deleteInspectionDamage(damageId);
  }

  Future<Map<String, dynamic>?> getReconciliation(int inspectionId) async {
    try {
      final response = await _api.getDepositReconciliation(inspectionId);
      return ApiService.extractMap(response);
    } catch (_) {
      return null;
    }
  }

  Future<void> finalizeRefund(
      int inspectionId, Map<String, dynamic> data) async {
    await _api.finalizeDepositRefund(inspectionId, data);
  }

  Future<List<Map<String, dynamic>>> getActiveLeases() async {
    final response = await _api.getLeases(limit: 100, status: 'ACTIVE');
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .toList();
  }
}
