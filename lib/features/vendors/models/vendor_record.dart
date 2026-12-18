class VendorRecord {
  VendorRecord({required this.id, required this.raw});

  final int id;
  final Map<String, dynamic> raw;

  factory VendorRecord.fromJson(Map<String, dynamic> json) {
    return VendorRecord(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      raw: json,
    );
  }

  String get name => raw['name']?.toString() ?? '';
  String get email => raw['email']?.toString() ?? '';
  String get phone => raw['phone']?.toString() ?? '';
}
