import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../theme/app_theme.dart';
import '../providers/inspection_detail_provider.dart';
import '../widgets/inspection_checklist_tab.dart';
import '../widgets/inspection_damages_tab.dart';
import '../widgets/inspection_reconciliation_tab.dart';

class InspectionDetailScreen extends StatelessWidget {
  const InspectionDetailScreen({
    super.key,
    required this.inspectionId,
    required this.isOwner,
  });

  final int inspectionId;
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => InspectionDetailProvider(inspectionId)..load(),
      child: _InspectionDetailView(isOwner: isOwner),
    );
  }
}

class _InspectionDetailView extends StatefulWidget {
  const _InspectionDetailView({required this.isOwner});
  final bool isOwner;

  @override
  State<_InspectionDetailView> createState() => _InspectionDetailViewState();
}

class _InspectionDetailViewState extends State<_InspectionDetailView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InspectionDetailProvider>();
    if (provider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Inspection Details')),
        body: const Center(
            child: CircularProgressIndicator(color: AppTheme.teal)),
      );
    }
    if (provider.error != null || provider.inspection == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Inspection Details')),
        body: Center(
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text('Failed to load inspection: ${provider.error}',
              style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.read<InspectionDetailProvider>().load(),
            child: const Text('Retry'),
          ),
        ])),
      );
    }

    final inspection = provider.inspection!;
    final type =
        inspection['inspection_type']?.toString().toUpperCase() ?? 'ROUTINE';
    final status =
        inspection['status']?.toString().toUpperCase() ?? 'SCHEDULED';
    final lease = inspection['lease'] is Map
        ? Map<String, dynamic>.from(inspection['lease'] as Map)
        : const <String, dynamic>{};
    final unit = lease['unit'] is Map
        ? Map<String, dynamic>.from(lease['unit'] as Map)
        : const <String, dynamic>{};
    final property = unit['property'] is Map
        ? Map<String, dynamic>.from(unit['property'] as Map)
        : const <String, dynamic>{};
    final tenant = lease['tenant'] is Map
        ? Map<String, dynamic>.from(lease['tenant'] as Map)
        : const <String, dynamic>{};
    final date = DateTime.tryParse(inspection['date']?.toString() ?? '');

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('$type Inspection #${inspection['id']}',
            style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<InspectionDetailProvider>().load(),
          ),
          if (widget.isOwner)
            PopupMenuButton<String>(
              onSelected: (value) async {
                final detail = context.read<InspectionDetailProvider>();
                await detail.updateStatus(value);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                    value: 'COMPLETED', child: Text('Mark as Completed')),
                PopupMenuItem(
                    value: 'SCHEDULED', child: Text('Mark as Scheduled')),
              ],
            ),
        ],
        bottom: TabBar(controller: _tabs, tabs: const [
          Tab(icon: Icon(Icons.checklist_rounded), text: 'Checklist'),
          Tab(icon: Icon(Icons.build_circle_outlined), text: 'Damages'),
          Tab(
              icon: Icon(Icons.account_balance_wallet_outlined),
              text: 'Settlement'),
        ]),
      ),
      body: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          color: Colors.white,
          child: Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(
                      unit.isNotEmpty
                          ? 'Unit ${unit['unit_number']} • ${property['name'] ?? ''}'
                          : 'Unit Inspection',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(
                    'Tenant: ${tenant['first_name'] ?? ''} ${tenant['last_name'] ?? ''} • Date: ${date != null ? DateFormat('MMM d, yyyy').format(date) : 'Not set'}',
                    style: GoogleFonts.dmSans(
                        fontSize: 12.5, color: Colors.grey.shade600),
                  ),
                ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.teal.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(status,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.teal)),
            ),
          ]),
        ),
        Expanded(
            child: TabBarView(controller: _tabs, children: [
          InspectionChecklistTab(provider: provider, isOwner: widget.isOwner),
          InspectionDamagesTab(provider: provider, isOwner: widget.isOwner),
          InspectionReconciliationTab(
              provider: provider, isOwner: widget.isOwner),
        ])),
      ]),
    );
  }
}
