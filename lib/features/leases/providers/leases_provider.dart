import 'package:flutter/foundation.dart';

import '../models/lease_record.dart';
import '../services/lease_service.dart';

class LeasesProvider with ChangeNotifier {
  LeasesProvider({LeaseService? service})
      : _service = service ?? LeaseService();

  final LeaseService _service;
  List<LeaseRecord> _leases = [];
  String _statusFilter = 'ALL';
  bool _isLoading = true;
  String? _error;

  List<LeaseRecord> get leases => List.unmodifiable(_leases);
  String get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _leases = await _service.getLeases(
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

  Future<bool> updateStatus(LeaseRecord lease, String status) async {
    try {
      await _service.updateStatus(lease, status);
      await load();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }
}
