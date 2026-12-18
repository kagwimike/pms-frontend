import 'package:flutter/foundation.dart';

import '../models/vendor_job_record.dart';
import '../services/vendor_service.dart';

class VendorJobsProvider with ChangeNotifier {
  VendorJobsProvider({VendorService? service})
      : _service = service ?? VendorService();

  final VendorService _service;
  List<VendorJobRecord> _jobs = [];
  bool _isLoading = true;
  String? _error;

  List<VendorJobRecord> get jobs => List.unmodifiable(_jobs);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _jobs = await _service.getJobs();
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> update(VendorJobRecord job, Map<String, dynamic> data) async {
    try {
      await _service.updateJob(job, data);
      await load();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }
}
