import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../models/unit_record.dart';

class UnitDetailsScreen extends StatelessWidget {
  const UnitDetailsScreen({super.key, required this.unit});

  final UnitRecord unit;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(unit.status);
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text('Unit ${unit.unitNumber}',
            style: GoogleFonts.bricolageGrotesque(
                color: AppTheme.navy, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.navy),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(
                child: Text('Unit ${unit.unitNumber}',
                    style: GoogleFonts.bricolageGrotesque(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.navy))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(unit.status,
                  style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: statusColor)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(unit.propertyName,
              style:
                  GoogleFonts.dmSans(fontSize: 16, color: AppTheme.mutedText)),
          const SizedBox(height: 32),
          Text('Financials',
              style: GoogleFonts.bricolageGrotesque(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.navy)),
          const SizedBox(height: 16),
          _detailCard(),
          const SizedBox(height: 32),
          Text('Unit Specifications',
              style: GoogleFonts.bricolageGrotesque(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.navy)),
          const SizedBox(height: 16),
          Wrap(spacing: 16, runSpacing: 16, children: [
            _detailChip(Icons.stairs_outlined, 'Floor', unit.floor),
            _detailChip(Icons.bed_outlined, 'Bedrooms', unit.bedrooms),
          ]),
        ]),
      ),
    );
  }

  Widget _detailCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.teal.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.payments_outlined,
              color: AppTheme.teal, size: 28),
        ),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Monthly Rent',
              style:
                  GoogleFonts.dmSans(fontSize: 14, color: AppTheme.mutedText)),
          const SizedBox(height: 4),
          Text('KSh ${unit.rentPrice}',
              style: GoogleFonts.bricolageGrotesque(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.teal)),
        ]),
      ]),
    );
  }

  Widget _detailChip(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: AppTheme.navy, size: 20),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style:
                  GoogleFonts.dmSans(fontSize: 12, color: AppTheme.mutedText)),
          Text(value,
              style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy)),
        ]),
      ]),
    );
  }

  Color _statusColor(String status) {
    if (status == 'VACANT') return Colors.green;
    if (status == 'OCCUPIED') return AppTheme.navy;
    if (status == 'MAINTENANCE') return Colors.orange;
    return Colors.grey;
  }
}
