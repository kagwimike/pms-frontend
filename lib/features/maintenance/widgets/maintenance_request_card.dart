import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../../../widgets/ticket_chat_widget.dart';
import '../models/maintenance_request.dart';

class MaintenanceRequestCard extends StatelessWidget {
  const MaintenanceRequestCard({
    super.key,
    required this.request,
    required this.isOwner,
    this.onStatusUpdate,
  });

  final MaintenanceRequestRecord request;
  final bool isOwner;
  final VoidCallback? onStatusUpdate;

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 400;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: EdgeInsets.all(isSmall ? 14 : 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _statusColor(request.status).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.build_outlined,
                  color: _statusColor(request.status), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(request.title,
                      style: GoogleFonts.dmSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.navy)),
                  const SizedBox(height: 4),
                  if (isOwner)
                    Text('Unit ${request.unitNumber} • ${request.tenantName}',
                        style: GoogleFonts.dmSans(
                            fontSize: 13, color: AppTheme.mutedText)),
                ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              _badge(request.status, _statusColor(request.status)),
              const SizedBox(height: 6),
              _badge(request.priority, _priorityColor(request.priority)),
            ]),
          ]),
          if (request.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(request.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                    fontSize: 13, color: AppTheme.mutedText, height: 1.4)),
          ],
          if (request.vendor != null) ...[
            const SizedBox(height: 12),
            Row(children: [
              const Icon(Icons.engineering_outlined,
                  size: 16, color: AppTheme.teal),
              const SizedBox(width: 8),
              Text('Assigned to: ${request.vendor!['name']}',
                  style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.navy)),
            ]),
          ],
          if (isOwner && onStatusUpdate != null) ...[
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton.icon(
                onPressed: () => _openChat(context),
                icon: const Icon(Icons.forum_outlined, size: 16),
                label: const Text('Ticket Chat'),
                style: TextButton.styleFrom(foregroundColor: AppTheme.navy),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onStatusUpdate,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Update Status'),
                style: TextButton.styleFrom(foregroundColor: AppTheme.teal),
              ),
            ]),
          ],
        ]),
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
          child: TicketChatWidget(maintenanceId: request.id),
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text,
          style: GoogleFonts.dmSans(
              fontSize: 10, fontWeight: FontWeight.w700, color: color)),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'ASSIGNED':
        return Colors.blueAccent;
      case 'IN_PROGRESS':
        return Colors.blue;
      case 'COMPLETED':
        return Colors.green;
      case 'VERIFIED':
        return AppTheme.teal;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'URGENT':
        return Colors.red;
      case 'HIGH':
        return Colors.orange;
      case 'MEDIUM':
        return AppTheme.brass;
      case 'LOW':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
