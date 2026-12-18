import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../services/inspection_service.dart';

class InspectionDetailProvider with ChangeNotifier {
  InspectionDetailProvider(this.inspectionId, {InspectionService? service})
      : _service = service ?? InspectionService();

  final int inspectionId;
  final InspectionService _service;
  Map<String, dynamic>? inspection;
  Map<String, dynamic>? reconciliation;
  List<dynamic> catalog = [];
  bool isLoading = true;
  bool isSavingChecklist = false;
  String? error;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      inspection = await _service.getInspection(inspectionId);
      final checklist = inspection?['checklist'];
      if (checklist is String && checklist.isNotEmpty) {
        try {
          inspection?['checklist'] = jsonDecode(checklist);
        } catch (_) {}
      }
      final catalogResponse = await _service.getCatalog();
      catalog = catalogResponse['catalog'] is List
          ? List<dynamic>.from(catalogResponse['catalog'] as List)
          : [];
      reconciliation = await _service.getReconciliation(inspectionId);
    } catch (value) {
      error = value.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<dynamic> get checklist {
    final value = inspection?['checklist'];
    return value is List ? value : const [];
  }

  Future<void> updateChecklist(List<dynamic> checklist) async {
    inspection?['checklist'] = checklist;
    notifyListeners();
    if (isSavingChecklist) return;
    isSavingChecklist = true;
    try {
      await _service.updateInspection(inspectionId, {'checklist': checklist});
    } finally {
      isSavingChecklist = false;
    }
  }

  Future<void> addDamage(Map<String, dynamic> data) async {
    await _service.addDamage(inspectionId, data);
    await load();
  }

  Future<void> deleteDamage(int damageId) async {
    await _service.deleteDamage(damageId);
    await load();
  }

  Future<void> updateStatus(String status) async {
    await _service.updateInspection(inspectionId, {'status': status});
    await load();
  }

  Future<void> finalizeRefund(Map<String, dynamic> data) async {
    await _service.finalizeRefund(inspectionId, data);
    await load();
  }
}
