import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/widgets/responsive_data_table.dart';
import '../models/payment_record.dart';

class PaymentTable extends StatelessWidget {
  const PaymentTable({
    super.key,
    required this.payments,
    required this.isOwner,
    required this.onUpdateStatus,
  });

  final List<PaymentRecord> payments;
  final bool isOwner;
  final void Function(PaymentRecord payment, String status) onUpdateStatus;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ResponsiveDataTable<PaymentRecord>(
        columns: [
          const ResponsiveColumn(label: 'REFERENCE / TENANT', flex: 3),
          const ResponsiveColumn(label: 'METHOD', flex: 2),
          const ResponsiveColumn(label: 'INVOICE', flex: 2),
          const ResponsiveColumn(
              label: 'AMOUNT', flex: 2, alignment: TextAlign.end),
          const ResponsiveColumn(
              label: 'STATUS', flex: 2, alignment: TextAlign.center),
          if (isOwner)
            const ResponsiveColumn(
                label: 'ACTIONS', flex: 2, alignment: TextAlign.end),
        ],
        items: payments,
        buildMobileCard: (_, payment) => _mobileCard(payment),
        buildCells: (_, payment) => [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(payment.reference,
                style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
            if (payment.tenant != null && isOwner)
              Text(payment.tenant!['username']?.toString() ?? '',
                  style: GoogleFonts.dmSans(
                      fontSize: 12, color: AppTheme.mutedText)),
          ]),
          Text(payment.method,
              style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w500, fontSize: 13)),
          Text(
              payment.invoice == null
                  ? 'No Invoice'
                  : 'Invoice #${payment.invoice!['id']}',
              style:
                  GoogleFonts.dmSans(fontSize: 13, color: AppTheme.mutedText)),
          Text(_formatAmount(payment.amount),
              style: GoogleFonts.bricolageGrotesque(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppTheme.navy)),
          _statusBadge(payment.status),
          if (isOwner) _actions(payment),
        ],
      ),
    );
  }

  Widget _mobileCard(PaymentRecord payment) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(_formatAmount(payment.amount),
                style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold, fontSize: 18)),
            _statusBadge(payment.status),
          ]),
          const SizedBox(height: 8),
          Text('Ref: ${payment.reference}',
              style: TextStyle(color: Colors.grey.shade700)),
          Text('Method: ${payment.method}',
              style: TextStyle(color: Colors.grey.shade700)),
          const SizedBox(height: 8),
          if (payment.invoice != null)
            Text('Invoice #${payment.invoice!['id']}',
                style: const TextStyle(fontWeight: FontWeight.w500)),
          if (payment.tenant != null && isOwner)
            Text('Tenant: ${payment.tenant!['username'] ?? 'N/A'}'),
          if (isOwner) ...[
            const SizedBox(height: 8),
            _actions(payment),
          ],
        ]),
      ),
    );
  }

  Widget _actions(PaymentRecord payment) {
    return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (payment.status == 'PENDING' || payment.status == 'UNMATCHED')
            IconButton(
              icon: const Icon(Icons.check_circle_outline,
                  color: AppTheme.teal, size: 20),
              tooltip: 'Confirm',
              onPressed: () => onUpdateStatus(payment, 'CONFIRMED'),
            ),
          if (payment.status == 'PENDING')
            IconButton(
              icon: const Icon(Icons.cancel_outlined,
                  color: Colors.red, size: 20),
              tooltip: 'Mark Failed',
              onPressed: () => onUpdateStatus(payment, 'FAILED'),
            ),
        ]);
  }

  Widget _statusBadge(String status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status,
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: color,
          )),
    );
  }

  String _formatAmount(String amount) {
    final value = double.tryParse(amount) ?? 0;
    return NumberFormat.currency(symbol: 'KSh ', decimalDigits: 2)
        .format(value);
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'CONFIRMED':
        return AppTheme.teal;
      case 'FAILED':
        return Colors.red;
      case 'REVERSED':
        return Colors.redAccent;
      case 'REFUNDED':
        return Colors.purple;
      case 'UNMATCHED':
        return Colors.brown;
      case 'CANCELLED':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }
}
