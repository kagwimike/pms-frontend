class UnitRecord {
  UnitRecord({required this.id, required this.raw});

  final int id;
  final Map<String, dynamic> raw;

  factory UnitRecord.fromJson(Map<String, dynamic> json) {
    return UnitRecord(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      raw: json,
    );
  }

  String get unitNumber => raw['unit_number']?.toString() ?? 'Unit';
  String get status => raw['status']?.toString() ?? 'UNKNOWN';
  String get rentPrice => raw['rent_price']?.toString() ?? '0';
  String get floor => raw['floor']?.toString() ?? 'N/A';
  String get bedrooms => raw['bedrooms']?.toString() ?? 'N/A';

  int? get propertyId {
    final value = raw['property_id'];
    return value == null ? null : int.tryParse(value.toString());
  }

  Map<String, dynamic> get property {
    final value = raw['property'];
    return value is Map ? Map<String, dynamic>.from(value) : const {};
  }

  String get propertyName =>
      property['name']?.toString() ??
      'Property ${propertyId?.toString() ?? 'Unknown'}';
}
