import 'package:flutter/foundation.dart';

import '../models/invoice_record.dart';
import '../services/invoice_service.dart';

class InvoicesProvider with ChangeNotifier {
  InvoicesProvider({InvoiceService? service})
      : _service = service ?? InvoiceService();

  final InvoiceService _service;
  List<InvoiceRecord> _invoices = [];
  String _statusFilter = 'ALL';
  bool _isLoading = true;
  String? _error;

  List<InvoiceRecord> get invoices => List.unmodifiable(_invoices);
  String get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _invoices = await _service.getInvoices(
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
}
