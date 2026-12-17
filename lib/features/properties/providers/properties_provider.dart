import 'package:flutter/foundation.dart';

import '../models/property_record.dart';
import '../services/property_service.dart';

class PropertiesProvider with ChangeNotifier {
  PropertiesProvider({PropertyService? service})
      : _service = service ?? PropertyService();

  final PropertyService _service;
  List<PropertyRecord> _properties = [];
  bool _isLoading = true;
  String? _error;

  List<PropertyRecord> get properties => List.unmodifiable(_properties);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _properties = await _service.getProperties();
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteProperty(PropertyRecord property) async {
    try {
      await _service.deleteProperty(property);
      await load();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }
}
