import '../../../services/api_service.dart';
import '../models/invoice_record.dart';

class InvoiceService {
  InvoiceService({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<List<InvoiceRecord>> getInvoices({String? status}) async {
    final response = await _api.getInvoices(limit: 100, status: status);
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .map(InvoiceRecord.fromJson)
        .toList();
  }

  Future<List<Map<String, dynamic>>> getActiveLeases() async {
    final response = await _api.getLeases(limit: 100, status: 'ACTIVE');
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  Future<void> createInvoice(Map<String, dynamic> data) async {
    await _api.createInvoice(data);
  }
}
