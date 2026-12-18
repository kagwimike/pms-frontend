import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/widgets/responsive_helper.dart';
import '../../../widgets/plan_upgrade_modal.dart';
import '../dialogs/add_unit_dialog.dart';
import '../dialogs/delete_unit_dialog.dart';
import '../dialogs/edit_unit_dialog.dart';
import '../models/unit_record.dart';
import '../providers/units_provider.dart';
import '../widgets/unit_filter_chips.dart';
import '../widgets/unit_list_item.dart';
import '../widgets/unit_quota_banner.dart';
import 'unit_details_screen.dart';

class UnitsScreen extends StatelessWidget {
  const UnitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UnitsProvider()
        ..load()
        ..loadSubscription(),
      child: const _UnitsView(),
    );
  }
}

class _UnitsView extends StatelessWidget {
  const _UnitsView();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UnitsProvider>();
    final isSmall = MediaQuery.of(context).size.width < 400;
    return Padding(
      padding: EdgeInsets.all(isSmall ? 16 : 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _header(context, isSmall, provider),
        UnitQuotaBanner(
          subscription: provider.subscription,
          currentUnits: provider.units.length,
        ),
        SizedBox(height: isSmall ? 16 : 24),
        UnitFilterChips(
          selected: provider.statusFilter,
          onSelected: (status) =>
              context.read<UnitsProvider>().setStatusFilter(status),
        ),
        SizedBox(height: isSmall ? 16 : 24),
        Expanded(child: _content(context, provider)),
      ]),
    );
  }

  Widget _header(BuildContext context, bool isSmall, UnitsProvider provider) {
    return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('Units',
                    style: GoogleFonts.bricolageGrotesque(
                        fontSize: isSmall ? 22 : 26,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.navy)),
                const SizedBox(height: 4),
                Text('Manage all units across your properties',
                    style: GoogleFonts.dmSans(
                        fontSize: isSmall ? 12 : 14,
                        color: AppTheme.mutedText)),
              ])),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: () => _showAdd(context, provider),
            icon: const Icon(Icons.add, size: 18),
            label: Text(isSmall ? 'Add' : 'Add Unit'),
            style: AppTheme.actionButtonStyle,
          ),
        ]);
  }

  Future<void> _showAdd(BuildContext context, UnitsProvider provider) async {
    final subscription = provider.subscription;
    if (subscription != null) {
      final sub = subscription['subscription'];
      final status =
          sub is Map ? sub['status']?.toString().toUpperCase() : null;
      final plan = sub is Map ? sub['plan'] : null;
      final maxUnits =
          plan is Map ? ((plan['max_units'] as num?)?.toInt() ?? 100) : 100;
      if (status == 'EXPIRED') {
        await PlanUpgradeModal.show(context,
            message:
                'Your PMS Pro subscription has expired. Please renew your plan in Subscription & Billing to add more units.');
        return;
      }
      if (provider.units.length >= maxUnits) {
        await PlanUpgradeModal.show(context,
            message:
                'Plan limit reached: You have ${provider.units.length} of $maxUnits units on your ${plan is Map ? plan['name'] ?? 'current' : 'current'} plan. Upgrade to the next tier to add more units.');
        return;
      }
    }

    final result = await ResponsiveHelper.showResponsiveDialog<bool>(
      context: context,
      builder: (_) => const AddUnitDialog(),
    );
    if (result == true && context.mounted) {
      await provider.load();
      await provider.loadSubscription();
    }
  }

  Widget _content(BuildContext context, UnitsProvider provider) {
    if (provider.isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.teal));
    }
    if (provider.error != null) {
      return Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.error_outline, color: Colors.red.shade300, size: 48),
        const SizedBox(height: 16),
        Text(provider.error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.red.shade700)),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => context.read<UnitsProvider>().load(),
          child: const Text('Retry'),
        ),
      ]));
    }
    if (provider.units.isEmpty) {
      return Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.door_sliding_outlined,
            size: 64, color: AppTheme.mutedText.withValues(alpha: 0.3)),
        const SizedBox(height: 16),
        Text('No units found',
            style: GoogleFonts.bricolageGrotesque(
                fontSize: 20, color: AppTheme.navy)),
        const SizedBox(height: 8),
        Text('Try changing the filter or adding a new unit.',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(color: AppTheme.mutedText)),
      ]));
    }

    return ListView.builder(
      itemCount: provider.units.length,
      itemBuilder: (_, index) {
        final unit = provider.units[index];
        return UnitListItem(
          unit: unit,
          onOpen: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => UnitDetailsScreen(unit: unit))),
          onEdit: () => _edit(context, provider, unit),
          onDelete: () => _delete(context, provider, unit),
        );
      },
    );
  }

  Future<void> _edit(
      BuildContext context, UnitsProvider provider, UnitRecord unit) async {
    final result = await ResponsiveHelper.showResponsiveDialog<bool>(
      context: context,
      builder: (_) => EditUnitDialog(unit: unit),
    );
    if (result == true && context.mounted) await provider.load();
  }

  Future<void> _delete(
      BuildContext context, UnitsProvider provider, UnitRecord unit) async {
    final confirmed = await DeleteUnitDialog.show(context, unit);
    if (!confirmed || !context.mounted) return;
    final deleted = await provider.delete(unit);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(deleted ? 'Unit deleted' : 'Failed to delete unit'),
      backgroundColor: deleted ? Colors.green : Colors.red,
    ));
  }
}
