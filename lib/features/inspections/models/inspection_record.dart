class InspectionRecord {
  InspectionRecord({required this.id, required this.raw});

  final int id;
  final Map<String, dynamic> raw;

  factory InspectionRecord.fromJson(Map<String, dynamic> json) {
    return InspectionRecord(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      raw: json,
    );
  }

  String get status => raw['status']?.toString() ?? 'SCHEDULED';
  String get type {
    final value = raw['inspection_type']?.toString() ?? raw['type']?.toString();
    return value ?? 'ROUTINE';
  }

  String get date =>
      raw['date']?.toString() ?? raw['inspection_date']?.toString() ?? '';
  double get totalDeductions =>
      double.tryParse(raw['total_deductions']?.toString() ?? '0') ?? 0;

  Map<String, dynamic> get lease {
    final value = raw['lease'] ?? raw['Lease'];
    return value is Map ? Map<String, dynamic>.from(value) : const {};
  }

  Map<String, dynamic> get unit {
    final value = lease['unit'] ?? lease['Unit'];
    return value is Map ? Map<String, dynamic>.from(value) : const {};
  }

  Map<String, dynamic> get tenant {
    final value = lease['tenant'] ?? lease['Tenant'];
    return value is Map ? Map<String, dynamic>.from(value) : const {};
  }

  String get unitName {
    final number = unit['unit_number'];
    return number == null ? 'Unit #${raw['lease_id'] ?? ''}' : 'Unit $number';
  }

  String get tenantName =>
      tenant['full_name']?.toString() ??
      tenant['username']?.toString() ??
      'Tenant';
}
