class InvoiceRecord {
  InvoiceRecord({required this.id, required this.raw});

  final int id;
  final Map<String, dynamic> raw;

  factory InvoiceRecord.fromJson(Map<String, dynamic> json) {
    return InvoiceRecord(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      raw: json,
    );
  }

  String get status {
    final value = raw['status']?.toString() ?? 'UNKNOWN';
    return value == 'PENDING' ? 'UNPAID' : value;
  }

  String get amount => raw['amount']?.toString() ?? '0';
  String get dueDate => raw['due_date']?.toString() ?? '-';

  Map<String, dynamic> get lease {
    final value = raw['lease'];
    return value is Map ? Map<String, dynamic>.from(value) : const {};
  }

  Map<String, dynamic> get tenant {
    final value = lease['tenant'];
    return value is Map ? Map<String, dynamic>.from(value) : const {};
  }

  Map<String, dynamic> get unit {
    final value = lease['unit'];
    return value is Map ? Map<String, dynamic>.from(value) : const {};
  }

  String get tenantName => tenant['username']?.toString() ?? 'No tenant';
  String get unitNumber => unit['unit_number']?.toString() ?? '-';
  String get invoiceNumber => 'INV-${id.toString().padLeft(4, '0')}';
}
