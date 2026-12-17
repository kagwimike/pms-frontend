import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../config.dart';
import '../../../theme/app_theme.dart';
import '../models/property_record.dart';

class PropertyCard extends StatelessWidget {
  const PropertyCard({
    super.key,
    required this.property,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final PropertyRecord property;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _image(),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _statusBadge(),
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      iconSize: 18,
                      icon: const Icon(Icons.more_horiz,
                          color: AppTheme.mutedText),
                      onSelected: (value) {
                        if (value == 'edit') onEdit();
                        if (value == 'delete') onDelete();
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  property.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.bricolageGrotesque(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.location_on_outlined,
                      size: 14, color: AppTheme.mutedText),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${property.address}, ${property.city}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.dmSans(
                          fontSize: 12, color: AppTheme.mutedText),
                    ),
                  ),
                ]),
                if (property.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(property.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.dmSans(
                          fontSize: 11,
                          color: AppTheme.navy.withValues(alpha: 0.7))),
                ],
                const Spacer(),
                const Divider(height: 1),
                const SizedBox(height: 6),
                Row(children: [
                  Expanded(
                      child: _miniStat(Icons.door_sliding_outlined,
                          '${property.totalUnits} Units')),
                  Expanded(
                      child: _miniStat(
                          Icons.category_outlined, property.propertyType)),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _image() {
    if (property.images.isEmpty) {
      return Container(
        height: 100,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border),
        ),
        child: Icon(Icons.home_work_outlined,
            size: 40, color: Colors.grey.shade300),
      );
    }

    final first = property.images.first;
    final imageName =
        first is Map ? first['image']?.toString() : first.toString();
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        '${AppConfig.apiBaseUrl.replaceFirst('/api', '')}/media/$imageName',
        height: 100,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: 100,
          color: Colors.grey.shade100,
          child: const Icon(Icons.broken_image, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _statusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: property.isActive
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        property.status,
        style: GoogleFonts.dmSans(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: property.isActive
              ? Colors.green.shade700
              : Colors.orange.shade700,
        ),
      ),
    );
  }

  Widget _miniStat(IconData icon, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: AppTheme.navy),
      const SizedBox(width: 4),
      Flexible(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmSans(fontSize: 11, color: AppTheme.navy))),
    ]);
  }
}
