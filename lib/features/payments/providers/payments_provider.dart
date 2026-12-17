import 'package:flutter/foundation.dart';

import '../models/payment_record.dart';
import '../services/payment_service.dart';

class PaymentsProvider with ChangeNotifier {
  PaymentsProvider({PaymentService? service})
      : _service = service ?? PaymentService();

  final PaymentService _service;
  List<PaymentRecord> _payments = [];
  String _statusFilter = 'ALL';
  bool _isLoading = true;
  String? _error;

  List<PaymentRecord> get payments => List.unmodifiable(_payments);
  String get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _payments = await _service.getPayments(
        status: _statusFilter == 'ALL' ? null : _statusFilter,
      );
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setStatusFilter(String status) async {
    _statusFilter = status;
    await load();
  }

  Future<bool> updateStatus(PaymentRecord payment, String status) async {
    try {
      await _service.updateStatus(payment, status);
      await load();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }
}
