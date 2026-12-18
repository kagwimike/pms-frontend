import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';
import '../providers/inspection_detail_provider.dart';

class InspectionReconciliationTab extends StatelessWidget {
  const InspectionReconciliationTab({
    super.key,
    required this.provider,
    required this.isOwner,
  });

  final InspectionDetailProvider provider;
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final reconciliation = provider.reconciliation;
    if (reconciliation == null) {
      return const Center(child: Text('Deposit reconciliation unavailable.'));
    }

    final format = NumberFormat('#,##0.00');
    return ListView(padding: const EdgeInsets.all(16), children: [
      _card('Deposit Held',
          'KSh ${format.format(double.tryParse(reconciliation['deposit_held']?.toString() ?? '0') ?? 0)}'),
      _card('Damage Deductions',
          'KSh ${format.format(double.tryParse(reconciliation['total_damage_deductions']?.toString() ?? '0') ?? 0)}'),
      _card('Unpaid Bills / Rent',
          'KSh ${format.format(double.tryParse(reconciliation['total_unpaid_bills']?.toString() ?? '0') ?? 0)}'),
      _card('Net Refund',
          'KSh ${format.format(double.tryParse(reconciliation['net_refund_amount']?.toString() ?? '0') ?? 0)}',
          highlight: true),
    ]);
  }

  Widget _card(String label, String value, {bool highlight = false}) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: AppTheme.border),
      ),
      child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(label,
                style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.navy)),
            Text(value,
                style: GoogleFonts.bricolageGrotesque(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: highlight ? AppTheme.teal : AppTheme.navy)),
          ])),
    );
  }
}
