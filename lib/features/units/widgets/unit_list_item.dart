import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../models/unit_record.dart';

class UnitListItem extends StatelessWidget {
  const UnitListItem({
    super.key,
    required this.unit,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final UnitRecord unit;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(unit.status);
    final isSmall = MediaQuery.of(context).size.width < 400;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border.withValues(alpha: 0.5)),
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
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                    child: Icon(Icons.door_sliding_outlined,
                        color: statusColor, size: 20)),
              ),
              SizedBox(width: isSmall ? 10 : 16),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Unit ${unit.unitNumber}',
                        style: GoogleFonts.dmSans(
                            fontSize: isSmall ? 13 : 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.navy)),
                    const SizedBox(height: 4),
                    Text(unit.propertyName,
                        style: GoogleFonts.dmSans(
                            fontSize: 12, color: AppTheme.mutedText),
                        overflow: TextOverflow.ellipsis),
                  ])),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('KSh ${unit.rentPrice}',
                    style: GoogleFonts.bricolageGrotesque(
                        fontSize: isSmall ? 13 : 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.navy)),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(unit.status,
                      style: GoogleFonts.dmSans(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: statusColor)),
                ),
              ]),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz, color: AppTheme.mutedText),
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    if (status == 'VACANT') return Colors.green;
    if (status == 'OCCUPIED') return AppTheme.navy;
    if (status == 'MAINTENANCE') return Colors.orange;
    return Colors.grey;
  }
}
