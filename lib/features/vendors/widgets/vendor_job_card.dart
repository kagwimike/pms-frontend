import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';
import '../../../widgets/status_badge.dart';
import '../../../widgets/ticket_chat_widget.dart';
import '../models/vendor_job_record.dart';

class VendorJobCard extends StatelessWidget {
  const VendorJobCard({
    super.key,
    required this.job,
    required this.onUpdate,
  });

  final VendorJobRecord job;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final createdAt = DateTime.tryParse(job.raw['createdAt']?.toString() ?? '');
    final date = createdAt != null
        ? DateFormat('MMM d, yyyy h:mm a').format(createdAt)
        : '';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: InkWell(
        onTap: onUpdate,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(
                  child: Text(job.title,
                      style: GoogleFonts.bricolageGrotesque(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.navy))),
              StatusBadge(status: job.status),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              const Icon(Icons.location_on_outlined,
                  size: 16, color: AppTheme.mutedText),
              const SizedBox(width: 8),
              Text('${job.propertyName} - Unit ${job.unitNumber}',
                  style: GoogleFonts.dmSans(color: AppTheme.mutedText)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 16, color: AppTheme.mutedText),
              const SizedBox(width: 8),
              Text(date, style: GoogleFonts.dmSans(color: AppTheme.mutedText)),
            ]),
            if (job.vendorNotes.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(children: [
                  const Icon(Icons.note_alt_outlined,
                      size: 16, color: AppTheme.mutedText),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(job.vendorNotes,
                          style: GoogleFonts.dmSans(color: AppTheme.navy))),
                ]),
              ),
            ],
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton.icon(
                onPressed: () => _openChat(context),
                icon: const Icon(Icons.forum_outlined, size: 16),
                label: const Text('Ticket Chat'),
                style: TextButton.styleFrom(foregroundColor: AppTheme.navy),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onUpdate,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Update'),
                style: TextButton.styleFrom(foregroundColor: AppTheme.teal),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  void _openChat(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, __) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: TicketChatWidget(maintenanceId: job.id),
        ),
      ),
    );
  }
}
