import 'package:flutter/foundation.dart';

import '../models/tenant.dart';
import '../services/tenant_service.dart';

class TenantsProvider with ChangeNotifier {
  TenantsProvider({TenantService? service})
      : _service = service ?? TenantService();

  final TenantService _service;
  List<Tenant> _tenants = [];
  String _roleFilter = 'TENANT';
  bool _isLoading = true;
  String? _error;

  List<Tenant> get tenants => List.unmodifiable(_tenants);
  String get roleFilter => _roleFilter;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final all = await _service.getTenants();
      if (_roleFilter == 'ALL') {
        _tenants = all
            .where((tenant) =>
                tenant.role == 'TENANT' || tenant.role == 'FORMER_TENANT')
            .toList();
      } else {
        _tenants = all.where((tenant) => tenant.role == _roleFilter).toList();
      }
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setRoleFilter(String role) async {
    _roleFilter = role;
    await load();
  }

  Future<bool> archive(Tenant tenant) async {
    try {
      await _service.archiveTenant(tenant);
      await load();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }
}
