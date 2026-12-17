import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';
import '../models/lease_record.dart';

class LeaseDetailsScreen extends StatelessWidget {
  const LeaseDetailsScreen({super.key, required this.lease});

  final LeaseRecord lease;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(lease.status);
    final unit = lease.unit;
    final property = unit['property'] is Map
        ? Map<String, dynamic>.from(unit['property'] as Map)
        : const <String, dynamic>{};

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text('Lease Details',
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
                child: Text('Lease Agreement',
                    style: GoogleFonts.bricolageGrotesque(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.navy))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(lease.status,
                  style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: statusColor)),
            ),
          ]),
          const SizedBox(height: 32),
          _sectionTitle('Financials'),
          const SizedBox(height: 16),
          Wrap(spacing: 16, runSpacing: 16, children: [
            _InfoCard(Icons.payments_outlined, 'Monthly Rent',
                'KSh ${lease.rentAmount}'),
            _InfoCard(Icons.savings_outlined, 'Deposit',
                'KSh ${lease.depositAmount}'),
          ]),
          const SizedBox(height: 32),
          _sectionTitle('Term'),
          const SizedBox(height: 16),
          Wrap(spacing: 16, runSpacing: 16, children: [
            _InfoCard(Icons.calendar_today_outlined, 'Start Date',
                _formatDate(lease.startDate)),
            _InfoCard(Icons.event_busy_outlined, 'End Date',
                _formatDate(lease.endDate)),
          ]),
          const SizedBox(height: 32),
          _sectionTitle('Unit & Property'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Unit ${lease.unitNumber}',
                  style: GoogleFonts.bricolageGrotesque(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.navy)),
              const SizedBox(height: 8),
              Text(
                  property['name']?.toString() ??
                      'Property ID: ${unit['property_id']}',
                  style: GoogleFonts.dmSans(
                      fontSize: 14, color: AppTheme.mutedText)),
            ]),
          ),
          const SizedBox(height: 32),
          _sectionTitle('Tenant'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(children: [
              const CircleAvatar(
                backgroundColor: Color(0x1A18A999),
                child: Icon(Icons.person, color: AppTheme.teal),
              ),
              const SizedBox(width: 16),
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lease.tenantName,
                      style: GoogleFonts.bricolageGrotesque(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.navy)),
                  Text(lease.tenantEmail,
                      style: GoogleFonts.dmSans(
                          fontSize: 14, color: AppTheme.mutedText)),
                ],
              )),
            ]),
          ),
          if (lease.notes.isNotEmpty) ...[
            const SizedBox(height: 32),
            _sectionTitle('Notes'),
            const SizedBox(height: 8),
            Text(lease.notes,
                style: GoogleFonts.dmSans(
                    fontSize: 15,
                    color: AppTheme.navy.withValues(alpha: 0.8),
                    height: 1.5)),
          ],
          const SizedBox(height: 40),
        ]),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title,
        style: GoogleFonts.bricolageGrotesque(
            fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.navy));
  }

  String _formatDate(String value) {
    if (value.isEmpty) return 'N/A';
    try {
      return DateFormat('MMM dd, yyyy').format(DateTime.parse(value));
    } catch (_) {
      return value;
    }
  }

  Color _statusColor(String status) {
    if (status == 'ACTIVE') return Colors.green;
    if (status == 'PENDING') return Colors.orange;
    if (status == 'TERMINATED') return Colors.red;
    if (status == 'RENEWED') return Colors.blue;
    return Colors.grey;
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(children: [
        Icon(icon, color: AppTheme.teal, size: 24),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style:
                  GoogleFonts.dmSans(fontSize: 12, color: AppTheme.mutedText)),
          const SizedBox(height: 2),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.bricolageGrotesque(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy)),
        ])),
      ]),
    );
  }
}
