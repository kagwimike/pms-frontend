import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/widgets/responsive_helper.dart';
import '../dialogs/add_lease_dialog.dart';
import '../dialogs/change_lease_status_dialog.dart';
import '../models/lease_record.dart';
import '../providers/leases_provider.dart';
import '../widgets/lease_filter_chips.dart';
import '../widgets/lease_list_item.dart';
import 'lease_details_screen.dart';

class LeasesScreen extends StatelessWidget {
  const LeasesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LeasesProvider()..load(),
      child: const _LeasesView(),
    );
  }
}

class _LeasesView extends StatelessWidget {
  const _LeasesView();

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 400;
    return Padding(
      padding: EdgeInsets.all(isSmall ? 16 : 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _header(context, isSmall),
        SizedBox(height: isSmall ? 16 : 24),
        LeaseFilterChips(
          selected: context.watch<LeasesProvider>().statusFilter,
          onSelected: (status) =>
              context.read<LeasesProvider>().setStatusFilter(status),
        ),
        SizedBox(height: isSmall ? 16 : 24),
        Expanded(child: _content(context)),
      ]),
    );
  }

  Widget _header(BuildContext context, bool isSmall) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Leases',
            style: GoogleFonts.bricolageGrotesque(
                fontSize: isSmall ? 22 : 26,
                fontWeight: FontWeight.w700,
                color: AppTheme.navy)),
        const SizedBox(height: 4),
        Text('Create and manage lease agreements',
            style: GoogleFonts.dmSans(
                fontSize: isSmall ? 12 : 14, color: AppTheme.mutedText)),
      ])),
      const SizedBox(width: 16),
      ElevatedButton.icon(
        onPressed: () => _showAdd(context),
        icon: const Icon(Icons.add, size: 18),
        label: Text(isSmall ? 'Create' : 'Create Lease'),
        style: AppTheme.actionButtonStyle,
      ),
    ]);
  }

  Future<void> _showAdd(BuildContext context) async {
    final provider = context.read<LeasesProvider>();
    final result = await ResponsiveHelper.showResponsiveDialog<bool>(
      context: context,
      builder: (_) => const AddLeaseDialog(),
    );
    if (result == true && context.mounted) await provider.load();
  }

  Widget _content(BuildContext context) {
    final provider = context.watch<LeasesProvider>();
    if (provider.isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.teal));
    }
    if (provider.error != null) return _error(context, provider.error!);
    if (provider.leases.isEmpty) return _empty();

    return ListView.builder(
      itemCount: provider.leases.length,
      itemBuilder: (_, index) {
        final lease = provider.leases[index];
        return LeaseListItem(
          lease: lease,
          onOpen: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LeaseDetailsScreen(lease: lease),
            ),
          ),
          onChangeStatus: () => _changeStatus(context, lease),
        );
      },
    );
  }

  Future<void> _changeStatus(BuildContext context, LeaseRecord lease) async {
    final status = await ChangeLeaseStatusDialog.show(context, lease);
    if (status == null || status == lease.status || !context.mounted) return;

    final provider = context.read<LeasesProvider>();
    final updated = await provider.updateStatus(lease, status);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(updated
          ? 'Status updated to $status'
          : 'Failed to update lease status'),
      backgroundColor: updated ? Colors.green : Colors.red,
    ));
  }

  Widget _error(BuildContext context, String message) {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.error_outline, color: Colors.red.shade300, size: 48),
      const SizedBox(height: 16),
      Text(message,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.red.shade700)),
      const SizedBox(height: 16),
      ElevatedButton(
        onPressed: () => context.read<LeasesProvider>().load(),
        child: const Text('Retry'),
      ),
    ]));
  }

  Widget _empty() {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.description_outlined,
          size: 64, color: AppTheme.mutedText.withValues(alpha: 0.3)),
      const SizedBox(height: 16),
      Text('No leases found',
          style: GoogleFonts.bricolageGrotesque(
              fontSize: 20, color: AppTheme.navy)),
      const SizedBox(height: 8),
      Text('Try changing the filter or creating a new lease.',
          textAlign: TextAlign.center,
          style: GoogleFonts.dmSans(color: AppTheme.mutedText)),
    ]));
  }
}
