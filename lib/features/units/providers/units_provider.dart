import 'package:flutter/foundation.dart';

import '../../../services/auth_service.dart';
import '../models/unit_record.dart';
import '../services/unit_service.dart';

class UnitsProvider with ChangeNotifier {
  UnitsProvider({UnitService? service}) : _service = service ?? UnitService();

  final UnitService _service;
  List<UnitRecord> _units = [];
  String _statusFilter = 'ALL';
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _subscription;

  List<UnitRecord> get units => List.unmodifiable(_units);
  String get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get subscription => _subscription;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _units = await _service.getUnits(
        status: _statusFilter == 'ALL' ? null : _statusFilter,
      );
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSubscription() async {
    final role = AuthService().user?.role;
    if (role != 'OWNER' && role != 'AGENT' && role != 'ADMIN') return;
    try {
      _subscription = await _service.getSubscription();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setStatusFilter(String status) async {
    _statusFilter = status;
    await load();
  }

  Future<bool> delete(UnitRecord unit) async {
    try {
      await _service.deleteUnit(unit);
      await load();
      await loadSubscription();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }
}
