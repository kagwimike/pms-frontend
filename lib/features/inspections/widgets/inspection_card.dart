import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';
import '../models/inspection_record.dart';

class InspectionCard extends StatelessWidget {
  const InspectionCard(
      {super.key, required this.inspection, required this.onOpen});

  final InspectionRecord inspection;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(inspection.date);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _typeColor(inspection.type).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(_typeIcon(inspection.type),
                  color: _typeColor(inspection.type), size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Row(children: [
                    Expanded(
                        child: Text(_typeName(inspection.type),
                            style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold, fontSize: 15),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: 8),
                    _statusBadge(inspection.status),
                  ]),
                  const SizedBox(height: 4),
                  Text('${inspection.unitName} • ${inspection.tenantName}',
                      style: TextStyle(
                          color: Colors.grey.shade800,
                          fontSize: 13,
                          fontWeight: FontWeight.w500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Wrap(spacing: 14, runSpacing: 4, children: [
                    if (date != null)
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.calendar_today,
                            size: 12, color: Colors.grey.shade600),
                        const SizedBox(width: 4),
                        Text(DateFormat('MMM d, yyyy').format(date),
                            style: TextStyle(
                                color: Colors.grey.shade600, fontSize: 12)),
                      ]),
                    if (inspection.totalDeductions > 0)
                      Text(
                          'Deductions: KES ${inspection.totalDeductions.toStringAsFixed(0)}',
                          style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                  ]),
                ])),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ]),
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(status,
          style: TextStyle(
              color: color, fontWeight: FontWeight.w700, fontSize: 11)),
    );
  }

  String _typeName(String type) {
    if (type == 'MOVE_IN' || type == 'CHECKIN') return 'Move-In Inspection';
    if (type == 'MOVE_OUT' || type == 'CHECKOUT') return 'Move-Out Inspection';
    return 'Routine Inspection';
  }

  IconData _typeIcon(String type) {
    if (type == 'MOVE_IN' || type == 'CHECKIN') return Icons.login;
    if (type == 'MOVE_OUT' || type == 'CHECKOUT') return Icons.logout;
    return Icons.fact_check_outlined;
  }

  Color _typeColor(String type) {
    if (type == 'MOVE_IN' || type == 'CHECKIN') {
      return const Color(0xFF0284C7);
    }
    if (type == 'MOVE_OUT' || type == 'CHECKOUT') {
      return const Color(0xFFE11D48);
    }
    return const Color(0xFF4F46E5);
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'SCHEDULED':
        return Colors.orange;
      case 'IN_PROGRESS':
        return Colors.blue;
      case 'COMPLETED':
        return AppTheme.teal;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }
}
