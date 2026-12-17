class PropertyRecord {
  PropertyRecord({
    required this.id,
    required this.raw,
  });

  final int id;
  final Map<String, dynamic> raw;

  factory PropertyRecord.fromJson(Map<String, dynamic> json) {
    return PropertyRecord(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      raw: json,
    );
  }

  String get name => raw['name']?.toString() ?? 'Unnamed Property';
  String get address => raw['address']?.toString() ?? '';
  String get city => raw['city']?.toString() ?? '';
  String get country => raw['country']?.toString() ?? '';
  String get status => raw['status']?.toString() ?? 'UNKNOWN';
  String get propertyType => raw['property_type']?.toString() ?? 'Property';
  String get description => raw['description']?.toString() ?? '';
  String get totalUnits => raw['total_units']?.toString() ?? '0';
  bool get isActive => status == 'ACTIVE';

  List<dynamic> get images {
    final value = raw['images'];
    return value is List ? value : const [];
  }

  List<dynamic> get amenities {
    final value = raw['amenities'];
    return value is List ? value : const [];
  }
}
