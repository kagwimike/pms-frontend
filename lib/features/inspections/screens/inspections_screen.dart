import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../theme/app_theme.dart';
import '../dialogs/add_inspection_dialog.dart';
import '../providers/inspections_provider.dart';
import '../widgets/inspection_card.dart';
import '../widgets/inspection_filter_chips.dart';
import 'inspection_detail_screen.dart';

class InspectionsScreen extends StatelessWidget {
  const InspectionsScreen({super.key, required this.isOwner});

  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => InspectionsProvider()..load(),
      child: _InspectionsView(isOwner: isOwner),
    );
  }
}

class _InspectionsView extends StatelessWidget {
  const _InspectionsView({required this.isOwner});

  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InspectionsProvider>();
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(isMobile ? 'Inspections' : 'Unit Inspections & Settlements',
            style: GoogleFonts.inter(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: isMobile ? 17 : 18),
            overflow: TextOverflow.ellipsis),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh, color: Colors.black87),
            onPressed: () => context.read<InspectionsProvider>().load(),
          ),
          if (isOwner)
            Padding(
                padding: const EdgeInsets.only(right: 12),
                child: isMobile
                    ? IconButton.filled(
                        tooltip: 'New Inspection',
                        style: IconButton.styleFrom(
                          backgroundColor: AppTheme.primaryGreen,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.add, size: 20),
                        onPressed: () => _showCreate(context),
                      )
                    : ElevatedButton.icon(
                        onPressed: () => _showCreate(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('New Inspection'),
                        style: AppTheme.actionButtonStyle,
                      )),
        ],
      ),
      body: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: Colors.white,
          child: InspectionFilterChips(
            selected: provider.filter,
            onSelected: (filter) =>
                context.read<InspectionsProvider>().setFilter(filter),
          ),
        ),
        const Divider(height: 1),
        Expanded(child: _content(context, provider)),
      ]),
    );
  }

  Future<void> _showCreate(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const AddInspectionDialog(),
    );
    if (result == true && context.mounted) {
      await context.read<InspectionsProvider>().load();
    }
  }

  Widget _content(BuildContext context, InspectionsProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null) {
      return Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('Error: ${provider.error}',
            style: const TextStyle(color: Colors.red)),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => context.read<InspectionsProvider>().load(),
          child: const Text('Retry'),
        ),
      ]));
    }
    if (provider.inspections.isEmpty) {
      return Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.fact_check_outlined, size: 56, color: Colors.grey.shade400),
        const SizedBox(height: 12),
        Text(
            provider.filter == 'ALL'
                ? 'No inspections recorded yet.'
                : 'No ${provider.filter} inspections found.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
        if (isOwner) ...[
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showCreate(context),
            icon: const Icon(Icons.add),
            label: const Text('Schedule First Inspection'),
            style: AppTheme.actionButtonStyle,
          ),
        ],
      ]));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.inspections.length,
      itemBuilder: (_, index) {
        final inspection = provider.inspections[index];
        return InspectionCard(
          inspection: inspection,
          onOpen: () async {
            final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                    builder: (_) => InspectionDetailScreen(
                          inspectionId: inspection.id,
                          isOwner: isOwner,
                        )));
            if (result == true && context.mounted) {
              await context.read<InspectionsProvider>().load();
            }
          },
        );
      },
    );
  }
}
