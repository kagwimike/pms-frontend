import 'package:flutter/foundation.dart';

import '../models/maintenance_request.dart';
import '../services/maintenance_service.dart';

class MaintenanceProvider with ChangeNotifier {
  MaintenanceProvider({MaintenanceService? service})
      : _service = service ?? MaintenanceService();

  final MaintenanceService _service;
  List<MaintenanceRequestRecord> _requests = [];
  String _statusFilter = 'ALL';
  bool _isLoading = true;
  String? _error;

  List<MaintenanceRequestRecord> get requests => List.unmodifiable(_requests);
  String get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _requests = await _service.getRequests(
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
