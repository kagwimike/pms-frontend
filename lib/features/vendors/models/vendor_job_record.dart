class VendorJobRecord {
  VendorJobRecord({required this.id, required this.raw});

  final int id;
  final Map<String, dynamic> raw;

  factory VendorJobRecord.fromJson(Map<String, dynamic> json) {
    return VendorJobRecord(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      raw: json,
    );
  }

  String get title => raw['title']?.toString() ?? 'No Title';
  String get status => raw['status']?.toString() ?? 'PENDING';
  String get vendorNotes => raw['vendor_notes']?.toString() ?? '';

  Map<String, dynamic> get unit {
    final value = raw['unit'];
    return value is Map ? Map<String, dynamic>.from(value) : const {};
  }

  Map<String, dynamic> get property {
    final value = raw['property'];
    return value is Map ? Map<String, dynamic>.from(value) : const {};
  }

  String get unitNumber => unit['unit_number']?.toString() ?? 'Unknown Unit';
  String get propertyName => property['name']?.toString() ?? 'Unknown Property';
}
