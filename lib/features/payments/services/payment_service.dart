import '../../../services/api_service.dart';
import '../models/payment_record.dart';

class PaymentService {
  PaymentService({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<List<PaymentRecord>> getPayments({String? status}) async {
    final response = await _api.getPayments(limit: 100, status: status);
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .map(PaymentRecord.fromJson)
        .toList();
  }

  Future<void> updateStatus(PaymentRecord payment, String status) async {
    await _api.updatePaymentStatus(payment.id, status);
  }

  Future<void> createManualPayment(Map<String, dynamic> data) async {
    await _api.createPayment(data);
  }

  Future<void> initiateMpesa(int invoiceId, String phone, double amount) async {
    await _api.initiateMpesaPayment(invoiceId, phone, amount);
  }
}
