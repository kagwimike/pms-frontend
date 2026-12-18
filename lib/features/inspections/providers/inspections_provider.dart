import 'package:flutter/foundation.dart';

import '../models/inspection_record.dart';
import '../services/inspection_service.dart';

class InspectionsProvider with ChangeNotifier {
  InspectionsProvider({InspectionService? service})
      : _service = service ?? InspectionService();

  final InspectionService _service;
  List<InspectionRecord> _inspections = [];
  String _filter = 'ALL';
  bool _isLoading = true;
  String? _error;

  List<InspectionRecord> get inspections => List.unmodifiable(_filtered);
  String get filter => _filter;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<InspectionRecord> get _filtered {
    if (_filter == 'ALL') return _inspections;
    return _inspections.where((inspection) {
      if (_filter == 'MOVE_IN') {
        return inspection.type == 'MOVE_IN' || inspection.type == 'CHECKIN';
      }
      if (_filter == 'MOVE_OUT') {
        return inspection.type == 'MOVE_OUT' || inspection.type == 'CHECKOUT';
      }
      return inspection.type == _filter;
    }).toList();
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _inspections = await _service.getInspections();
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setFilter(String filter) async {
    _filter = filter;
    notifyListeners();
  }
}
