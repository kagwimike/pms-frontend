class MaintenanceRequestRecord {
  MaintenanceRequestRecord({required this.id, required this.raw});

  final int id;
  final Map<String, dynamic> raw;

  factory MaintenanceRequestRecord.fromJson(Map<String, dynamic> json) {
    return MaintenanceRequestRecord(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      raw: json,
    );
  }

  String get title => raw['title']?.toString() ?? 'Untitled';
  String get description => raw['description']?.toString() ?? '';
  String get status => raw['status']?.toString() ?? 'UNKNOWN';
  String get priority => raw['priority']?.toString() ?? 'MEDIUM';
  String get vendorNotes => raw['vendor_notes']?.toString() ?? '';
  int? get assignedVendorId {
    final value = raw['assigned_vendor_id'];
    return value == null ? null : int.tryParse(value.toString());
  }

  Map<String, dynamic> get tenant {
    final value = raw['tenant'];
    return value is Map ? Map<String, dynamic>.from(value) : const {};
  }

  Map<String, dynamic> get unit {
    final value = raw['unit'];
    return value is Map ? Map<String, dynamic>.from(value) : const {};
  }

  Map<String, dynamic>? get vendor {
    final value = raw['assigned_vendor'];
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }

  String get tenantName => tenant['username']?.toString() ?? 'Unknown Tenant';
  String get unitNumber => unit['unit_number']?.toString() ?? '?';
}
