class Tenant {
  Tenant({
    required this.id,
    required this.role,
    this.username,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
  });

  final int id;
  final String role;
  final String? username;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phone;

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      role: json['role']?.toString() ?? 'UNKNOWN',
      username: json['username']?.toString(),
      firstName: json['first_name']?.toString(),
      lastName: json['last_name']?.toString(),
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
    );
  }

  String get displayName {
    final name = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    return name.isNotEmpty ? name : (username ?? 'Unknown');
  }

  String get initials {
    final value = displayName;
    return value.isNotEmpty ? value[0].toUpperCase() : '?';
  }

  bool get isActive => role == 'TENANT';
}
