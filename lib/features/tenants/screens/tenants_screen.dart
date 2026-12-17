import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/widgets/responsive_helper.dart';
import '../dialogs/add_tenant_dialog.dart';
import '../dialogs/archive_tenant_dialog.dart';
import '../models/tenant.dart';
import '../providers/tenants_provider.dart';
import '../widgets/tenant_filter_chips.dart';
import '../widgets/tenant_table.dart';

class TenantsScreen extends StatelessWidget {
  const TenantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TenantsProvider()..load(),
      child: const _TenantsView(),
    );
  }
}

class _TenantsView extends StatelessWidget {
  const _TenantsView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(context),
          const SizedBox(height: 20),
          TenantFilterChips(
            selected: context.watch<TenantsProvider>().roleFilter,
            onSelected: (role) =>
                context.read<TenantsProvider>().setRoleFilter(role),
          ),
          const SizedBox(height: 24),
          Expanded(child: _content(context)),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Tenants',
              style: GoogleFonts.bricolageGrotesque(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy)),
          const SizedBox(height: 4),
          Text('Manage tenant profiles and assignments',
              style:
                  GoogleFonts.dmSans(fontSize: 14, color: AppTheme.mutedText)),
        ]),
        ElevatedButton.icon(
          onPressed: () => _showAddTenantDialog(context),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Tenant'),
          style: AppTheme.actionButtonStyle,
        ),
      ],
    );
  }

  Future<void> _showAddTenantDialog(BuildContext context) async {
    final provider = context.read<TenantsProvider>();
    final result = await ResponsiveHelper.showResponsiveDialog<bool>(
      context: context,
      builder: (_) => const AddTenantDialog(),
    );
    if (result == true) await provider.load();
  }

  Widget _content(BuildContext context) {
    final provider = context.watch<TenantsProvider>();
    if (provider.isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.teal));
    }
    if (provider.error != null) {
      return _error(context, provider.error!);
    }
    if (provider.tenants.isEmpty) {
      return _empty();
    }
    return SingleChildScrollView(
      child: TenantTable(
        tenants: provider.tenants,
        onArchive: (tenant) => _archive(context, tenant),
      ),
    );
  }

  Widget _error(BuildContext context, String message) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.error_outline, color: Colors.red.shade300, size: 48),
        const SizedBox(height: 16),
        Text(message, style: TextStyle(color: Colors.red.shade700)),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => context.read<TenantsProvider>().load(),
          child: const Text('Retry'),
        ),
      ]),
    );
  }

  Widget _empty() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.people_outline,
            size: 64, color: AppTheme.mutedText.withValues(alpha: 0.3)),
        const SizedBox(height: 16),
        Text('No tenants found',
            style: GoogleFonts.bricolageGrotesque(
                fontSize: 20, color: AppTheme.navy)),
        const SizedBox(height: 8),
        Text('Tenants register via the app and appear here once assigned.',
            style: GoogleFonts.dmSans(color: AppTheme.mutedText)),
      ]),
    );
  }

  Future<void> _archive(BuildContext context, Tenant tenant) async {
    final confirmed = await ArchiveTenantDialog.show(context, tenant);
    if (!confirmed || !context.mounted) return;

    final provider = context.read<TenantsProvider>();
    final archived = await provider.archive(tenant);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(archived
          ? '${tenant.username ?? tenant.displayName} archived successfully'
          : 'Failed to archive tenant'),
      backgroundColor: archived ? Colors.green : Colors.red,
    ));
  }
}
