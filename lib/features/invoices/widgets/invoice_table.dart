import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/widgets/responsive_data_table.dart';
import '../models/invoice_record.dart';

class InvoiceTable extends StatelessWidget {
  const InvoiceTable({super.key, required this.invoices});

  final List<InvoiceRecord> invoices;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ResponsiveDataTable<InvoiceRecord>(
        columns: const [
          ResponsiveColumn(label: 'INVOICE & TENANT', flex: 3),
          ResponsiveColumn(label: 'UNIT', flex: 2),
          ResponsiveColumn(label: 'DUE DATE', flex: 2),
          ResponsiveColumn(label: 'AMOUNT', flex: 2, alignment: TextAlign.end),
          ResponsiveColumn(label: 'STATUS', flex: 2, alignment: TextAlign.end),
        ],
        items: invoices,
        buildMobileCard: (_, invoice) => _mobileCard(invoice),
        buildCells: (_, invoice) => [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: invoice.status == 'UNPAID'
                    ? Colors.red.withValues(alpha: 0.1)
                    : AppTheme.bgGreyGreen,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.receipt_long_outlined,
                  size: 16,
                  color:
                      invoice.status == 'UNPAID' ? Colors.red : AppTheme.navy),
            ),
            const SizedBox(width: 10),
            Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(invoice.invoiceNumber,
                      style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppTheme.navy)),
                  Text(invoice.tenantName,
                      style: GoogleFonts.dmSans(
                          fontSize: 12, color: AppTheme.mutedText)),
                ]),
          ]),
          Text('Unit ${invoice.unitNumber}',
              style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: AppTheme.navy)),
          Text(invoice.dueDate,
              style: GoogleFonts.dmSans(
                  fontSize: 13,
                  color: invoice.status == 'UNPAID'
                      ? Colors.red
                      : AppTheme.mutedText)),
          Text('KSh ${invoice.amount}',
              style: GoogleFonts.bricolageGrotesque(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppTheme.navy)),
          _statusBadge(invoice.status),
        ],
      ),
    );
  }

  Widget _mobileCard(InvoiceRecord invoice) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: invoice.status == 'UNPAID'
                  ? Colors.red.withValues(alpha: 0.1)
                  : AppTheme.bgGreyGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.receipt_long_outlined,
                color: invoice.status == 'UNPAID' ? Colors.red : AppTheme.navy,
                size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(invoice.invoiceNumber,
                    style: GoogleFonts.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.navy)),
                const SizedBox(height: 4),
                Text('${invoice.tenantName} • Unit ${invoice.unitNumber}',
                    style: GoogleFonts.dmSans(
                        fontSize: 12, color: AppTheme.mutedText)),
                Text('Due: ${invoice.dueDate}',
                    style: GoogleFonts.dmSans(
                        fontSize: 11,
                        color: invoice.status == 'UNPAID'
                            ? Colors.red
                            : AppTheme.mutedText)),
              ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('KSh ${invoice.amount}',
                style: GoogleFonts.bricolageGrotesque(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.navy)),
            const SizedBox(height: 4),
            _statusBadge(invoice.status),
          ]),
        ]),
      ),
    );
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
              fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }

  Color _statusColor(String status) {
    if (status == 'PAID') return Colors.green;
    if (status == 'UNPAID') return Colors.red;
    if (status == 'PARTIAL') return Colors.orange;
    return Colors.grey;
  }
}
