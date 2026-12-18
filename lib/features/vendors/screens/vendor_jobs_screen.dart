import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../theme/app_theme.dart';
import '../dialogs/vendor_job_update_dialog.dart';
import '../models/vendor_job_record.dart';
import '../providers/vendor_jobs_provider.dart';
import '../widgets/vendor_job_card.dart';

class VendorJobsScreen extends StatelessWidget {
  const VendorJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VendorJobsProvider()..load(),
      child: const _VendorJobsView(),
    );
  }
}

class _VendorJobsView extends StatelessWidget {
  const _VendorJobsView();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VendorJobsProvider>();
    if (provider.isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.teal));
    }
    if (provider.error != null) {
      return Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Failed to load jobs: ${provider.error}'),
          TextButton(
            onPressed: () => context.read<VendorJobsProvider>().load(),
            child: const Text('Retry'),
          ),
        ],
      ));
    }
    if (provider.jobs.isEmpty) {
      return Center(
          child: Text(
        'No assigned jobs at the moment.',
        style: GoogleFonts.dmSans(color: AppTheme.mutedText),
      ));
    }

    return RefreshIndicator(
      onRefresh: () => context.read<VendorJobsProvider>().load(),
      child: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: provider.jobs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (_, index) {
          final job = provider.jobs[index];
          return VendorJobCard(
            job: job,
            onUpdate: () => _showUpdate(context, job),
          );
        },
      ),
    );
  }

  Future<void> _showUpdate(BuildContext context, VendorJobRecord job) async {
    final provider = context.read<VendorJobsProvider>();
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => VendorJobUpdateDialog(job: job),
    );
    if (updated == true && context.mounted) await provider.load();
  }
}
