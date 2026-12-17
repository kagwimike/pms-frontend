import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../models/lease_record.dart';

class LeaseListItem extends StatelessWidget {
  const LeaseListItem({
    super.key,
    required this.lease,
    required this.onOpen,
    required this.onChangeStatus,
  });

  final LeaseRecord lease;
  final VoidCallback onOpen;
  final VoidCallback onChangeStatus;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(lease.status);
    final isSmall = MediaQuery.of(context).size.width < 400;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.01),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onOpen,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isSmall ? 12 : 20,
              vertical: isSmall ? 12 : 16,
            ),
            child: Row(children: [
              Container(
                width: isSmall ? 40 : 48,
                height: isSmall ? 40 : 48,
                decoration: BoxDecoration(
                  color: AppTheme.brass.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(Icons.description_outlined,
                      color: AppTheme.brass, size: 20),
                ),
              ),
              SizedBox(width: isSmall ? 10 : 16),
              Expanded(child: _details(isSmall)),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('KSh ${lease.rentAmount}',
                    style: GoogleFonts.bricolageGrotesque(
                      fontSize: isSmall ? 13 : 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.navy,
                    )),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(lease.status,
                      style: GoogleFonts.dmSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      )),
                ),
              ]),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz, color: AppTheme.mutedText),
                onSelected: (value) {
                  if (value == 'status') onChangeStatus();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'status', child: Text('Change Status')),
                ],
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _details(bool isSmall) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Unit ${lease.unitNumber} • ${lease.tenantName}',
          style: GoogleFonts.dmSans(
            fontSize: isSmall ? 13 : 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.navy,
          ),
          overflow: TextOverflow.ellipsis),
      const SizedBox(height: 4),
      Row(children: [
        const Icon(Icons.calendar_today_outlined,
            size: 12, color: AppTheme.mutedText),
        const SizedBox(width: 4),
        Flexible(
            child: Text(
          '${lease.startDate} to ${lease.endDate}',
          style: GoogleFonts.dmSans(fontSize: 11, color: AppTheme.mutedText),
          overflow: TextOverflow.ellipsis,
        )),
      ]),
    ]);
  }

  Color _statusColor(String status) {
    if (status == 'ACTIVE') return Colors.green;
    if (status == 'PENDING') return Colors.orange;
    if (status == 'TERMINATED') return Colors.red;
    if (status == 'RENEWED') return Colors.blue;
    return Colors.grey;
  }
}
