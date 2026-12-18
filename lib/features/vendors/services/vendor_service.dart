import '../../../services/api_service.dart';
import '../models/vendor_job_record.dart';
import '../models/vendor_record.dart';

class VendorService {
  VendorService({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<List<VendorRecord>> getVendors() async {
    final response = await _api.getVendors(limit: 100);
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .map(VendorRecord.fromJson)
        .toList();
  }

  Future<void> createVendor(Map<String, dynamic> data) async {
    await _api.createVendor(data);
  }

  Future<void> updateVendor(
      VendorRecord vendor, Map<String, dynamic> data) async {
    await _api.updateVendor(vendor.id, data);
  }

  Future<void> deleteVendor(VendorRecord vendor) async {
    await _api.deleteVendor(vendor.id);
  }

  Future<List<VendorJobRecord>> getJobs() async {
    final response = await _api.getMaintenanceRequests(limit: 100);
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .map(VendorJobRecord.fromJson)
        .toList();
  }

  Future<void> updateJob(VendorJobRecord job, Map<String, dynamic> data) async {
    await _api.updateMaintenanceRequest(job.id, data);
  }
}
