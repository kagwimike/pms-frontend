import 'package:flutter/foundation.dart';

import '../models/vendor_record.dart';
import '../services/vendor_service.dart';

class VendorsProvider with ChangeNotifier {
  VendorsProvider({VendorService? service})
      : _service = service ?? VendorService();

  final VendorService _service;
  List<VendorRecord> _vendors = [];
  bool _isLoading = true;
  String? _error;

  List<VendorRecord> get vendors => List.unmodifiable(_vendors);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _vendors = await _service.getVendors();
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> delete(VendorRecord vendor) async {
    try {
      await _service.deleteVendor(vendor);
      await load();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }
}
