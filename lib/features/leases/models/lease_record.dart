class LeaseRecord {
  LeaseRecord({required this.id, required this.raw});

  final int id;
  final Map<String, dynamic> raw;

  factory LeaseRecord.fromJson(Map<String, dynamic> json) {
    return LeaseRecord(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      raw: json,
    );
  }

  String get status => raw['status']?.toString() ?? 'UNKNOWN';
  String get startDate => raw['start_date']?.toString() ?? '';
  String get endDate => raw['end_date']?.toString() ?? '';
  String get rentAmount => raw['rent_amount']?.toString() ?? '0';
  String get depositAmount => raw['deposit_amount']?.toString() ?? '0';
  String get notes => raw['notes']?.toString() ?? '';

  Map<String, dynamic> get unit {
    final value = raw['unit'];
    return value is Map ? Map<String, dynamic>.from(value) : const {};
  }

  Map<String, dynamic> get tenant {
    final value = raw['tenant'];
    return value is Map ? Map<String, dynamic>.from(value) : const {};
  }

  String get unitNumber => unit['unit_number']?.toString() ?? '?';
  String get tenantName => tenant['username']?.toString() ?? '?';
  String get tenantEmail => tenant['email']?.toString() ?? 'No email provided';
}
