class PaymentRecord {
  PaymentRecord({required this.id, required this.raw});

  final int id;
  final Map<String, dynamic> raw;

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    return PaymentRecord(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      raw: json,
    );
  }

  String get status => raw['status']?.toString() ?? 'PENDING';
  String get amount => raw['amount']?.toString() ?? '0';
  String get method => raw['payment_method']?.toString() ?? 'UNKNOWN';
  String get reference => raw['transaction_reference']?.toString() ?? 'N/A';

  Map<String, dynamic>? get invoice {
    final value = raw['invoice'];
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }

  Map<String, dynamic>? get tenant {
    final value = raw['tenant'];
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }
}
