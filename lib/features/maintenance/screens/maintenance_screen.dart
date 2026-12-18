import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/widgets/responsive_helper.dart';
import '../dialogs/create_maintenance_dialog.dart';
import '../dialogs/update_maintenance_dialog.dart';
import '../models/maintenance_request.dart';
import '../providers/maintenance_provider.dart';
import '../widgets/maintenance_request_card.dart';
import '../widgets/maintenance_status_filter.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key, this.isOwner = true});

  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MaintenanceProvider()..load(),
      child: _MaintenanceView(isOwner: isOwner),
    );
  }
}

class _MaintenanceView extends StatelessWidget {
  const _MaintenanceView({required this.isOwner});

  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MaintenanceProvider>();
    final isSmall = MediaQuery.of(context).size.width < 400;
    return Padding(
      padding: EdgeInsets.all(isSmall ? 16 : 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _header(context, isSmall),
        const SizedBox(height: 24),
        MaintenanceStatusFilter(
          selected: provider.statusFilter,
          onSelected: (status) =>
              context.read<MaintenanceProvider>().setStatusFilter(status),
        ),
        const SizedBox(height: 24),
        Expanded(child: _content(context, provider)),
      ]),
    );
  }

  Widget _header(BuildContext context, bool isSmall) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Maintenance',
              style: GoogleFonts.bricolageGrotesque(
                  fontSize: isSmall ? 22 : 26,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy)),
          const SizedBox(height: 4),
          Text(
              isOwner
                  ? 'Manage maintenance requests'
                  : 'Report and track issues',
              style: GoogleFonts.dmSans(
                  fontSize: isSmall ? 12 : 14, color: AppTheme.mutedText)),
        ]),
        if (!isOwner)
          ElevatedButton.icon(
            onPressed: () => _showCreate(context),
            icon: const Icon(Icons.add, size: 18),
            label: Text(isSmall ? 'Report' : 'Report Issue'),
            style: AppTheme.actionButtonStyle,
          ),
      ],
    );
  }

  Future<void> _showCreate(BuildContext context) async {
    final provider = context.read<MaintenanceProvider>();
    final result = await ResponsiveHelper.showResponsiveDialog<bool>(
      context: context,
      builder: (_) => CreateMaintenanceDialog(isOwner: isOwner),
    );
    if (result == true && context.mounted) await provider.load();
  }

  Widget _content(BuildContext context, MaintenanceProvider provider) {
    if (provider.isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.teal));
    }
    if (provider.error != null) {
      return Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.error_outline, color: Colors.red.shade300, size: 48),
        const SizedBox(height: 16),
        Text(provider.error!, style: TextStyle(color: Colors.red.shade700)),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => context.read<MaintenanceProvider>().load(),
          child: const Text('Retry'),
        ),
      ]));
    }
    if (provider.requests.isEmpty) {
      return Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.build_outlined,
            size: 64, color: AppTheme.mutedText.withValues(alpha: 0.3)),
        const SizedBox(height: 16),
        Text('No maintenance requests',
            style: GoogleFonts.bricolageGrotesque(
                fontSize: 20, color: AppTheme.navy)),
        const SizedBox(height: 8),
        Text('Everything is in great shape!',
            style: GoogleFonts.dmSans(color: AppTheme.mutedText)),
      ]));
    }

    return ListView.builder(
      itemCount: provider.requests.length,
      itemBuilder: (_, index) {
        final request = provider.requests[index];
        return MaintenanceRequestCard(
          request: request,
          isOwner: isOwner,
          onStatusUpdate: isOwner ? () => _showUpdate(context, request) : null,
        );
      },
    );
  }

  Future<void> _showUpdate(
      BuildContext context, MaintenanceRequestRecord request) async {
    final provider = context.read<MaintenanceProvider>();
    final result = await ResponsiveHelper.showResponsiveDialog<bool>(
      context: context,
      builder: (_) => UpdateMaintenanceDialog(request: request),
    );
    if (result == true && context.mounted) await provider.load();
  }
}
