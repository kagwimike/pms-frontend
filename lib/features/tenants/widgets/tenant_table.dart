import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/widgets/responsive_data_table.dart';
import '../models/tenant.dart';
import 'tenant_mobile_card.dart';

class TenantTable extends StatelessWidget {
  const TenantTable({
    super.key,
    required this.tenants,
    required this.onArchive,
  });

  final List<Tenant> tenants;
  final ValueChanged<Tenant> onArchive;

  @override
  Widget build(BuildContext context) {
    return ResponsiveDataTable<Tenant>(
      breakpoint: 750,
      columns: const [
        ResponsiveColumn(label: 'TENANT', flex: 3),
        ResponsiveColumn(label: 'EMAIL', flex: 3),
        ResponsiveColumn(label: 'PHONE', flex: 2),
        ResponsiveColumn(label: 'STATUS', flex: 2, alignment: TextAlign.center),
        ResponsiveColumn(label: 'ACTIONS', flex: 1, alignment: TextAlign.end),
      ],
      items: tenants,
      buildMobileCard: (context, tenant) => TenantMobileCard(
        tenant: tenant,
        onArchive: () => onArchive(tenant),
      ),
      buildCells: (context, tenant) => [
        _tenantIdentity(tenant),
        _text(tenant.email ?? '-', overflow: true),
        _text(tenant.phone ?? '-', overflow: true),
        _status(tenant),
        tenant.isActive
            ? IconButton(
                icon: Icon(Icons.archive_outlined,
                    color: Colors.orange.shade700, size: 18),
                tooltip: 'Archive Tenant',
                onPressed: () => onArchive(tenant),
              )
            : const SizedBox.shrink(),
      ],
    );
  }

  Widget _tenantIdentity(Tenant tenant) {
    return Row(children: [
      CircleAvatar(
        radius: 16,
        backgroundColor: tenant.isActive
            ? AppTheme.teal.withValues(alpha: 0.15)
            : Colors.grey.withValues(alpha: 0.15),
        child: Text(
          tenant.initials,
          style: GoogleFonts.bricolageGrotesque(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            color: tenant.isActive ? AppTheme.teal : Colors.grey,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          tenant.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppTheme.navy,
          ),
        ),
      ),
    ]);
  }

  Widget _text(String text, {bool overflow = false}) {
    return Text(
      text,
      maxLines: overflow ? 1 : null,
      overflow: overflow ? TextOverflow.ellipsis : null,
      style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.mutedText),
    );
  }

  Widget _status(Tenant tenant) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tenant.isActive
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        tenant.role,
        style: GoogleFonts.dmSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color:
              tenant.isActive ? Colors.green.shade700 : Colors.orange.shade700,
        ),
      ),
    );
  }
}
