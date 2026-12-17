import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../models/tenant.dart';

class TenantMobileCard extends StatelessWidget {
  const TenantMobileCard({
    super.key,
    required this.tenant,
    required this.onArchive,
  });

  final Tenant tenant;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: tenant.isActive
                  ? AppTheme.teal.withValues(alpha: 0.15)
                  : Colors.grey.withValues(alpha: 0.15),
              child: Text(
                tenant.initials,
                style: GoogleFonts.bricolageGrotesque(
                  fontWeight: FontWeight.w700,
                  color: tenant.isActive ? AppTheme.teal : Colors.grey,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(child: _details()),
            _statusBadge(),
            if (tenant.isActive) ...[
              const SizedBox(width: 12),
              IconButton(
                icon: Icon(Icons.archive_outlined,
                    color: Colors.orange.shade700, size: 20),
                tooltip: 'Archive Tenant',
                onPressed: onArchive,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _details() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tenant.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.dmSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.navy,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _info(Icons.email_outlined, tenant.email ?? ''),
            if (tenant.phone != null)
              _info(Icons.phone_outlined, tenant.phone!),
          ],
        ),
      ],
    );
  }

  Widget _info(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.mutedText),
        const SizedBox(width: 4),
        Text(text,
            style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.mutedText)),
      ],
    );
  }

  Widget _statusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tenant.isActive
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        tenant.role,
        style: GoogleFonts.dmSans(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color:
              tenant.isActive ? Colors.green.shade700 : Colors.orange.shade700,
        ),
      ),
    );
  }
}
