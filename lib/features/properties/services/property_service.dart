import 'package:http/http.dart' as http;

import '../../../services/api_service.dart';
import '../models/property_record.dart';

class PropertyService {
  PropertyService({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<List<PropertyRecord>> getProperties() async {
    final response = await _api.getProperties(limit: 100);
    return ApiService.extractList(response)
        .whereType<Map<String, dynamic>>()
        .map(PropertyRecord.fromJson)
        .toList();
  }

  Future<void> createProperty(
    Map<String, dynamic> data, {
    List<http.MultipartFile> images = const [],
  }) async {
    await _api.createProperty(data, images: images);
  }

  Future<void> updateProperty(
      PropertyRecord property, Map<String, dynamic> data) async {
    await _api.updateProperty(property.id, data);
  }

  Future<void> deleteProperty(PropertyRecord property) async {
    await _api.deleteProperty(property.id);
  }
}
