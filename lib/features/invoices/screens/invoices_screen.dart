import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../theme/app_theme.dart';
import '../dialogs/add_invoice_dialog.dart';
import '../providers/invoices_provider.dart';
import '../widgets/invoice_filter_chips.dart';
import '../widgets/invoice_table.dart';

class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => InvoicesProvider()..load(),
      child: const _InvoicesView(),
    );
  }
}

class _InvoicesView extends StatelessWidget {
  const _InvoicesView();

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 400;
    return Padding(
      padding: EdgeInsets.all(isSmall ? 16 : 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _header(context, isSmall),
        SizedBox(height: isSmall ? 16 : 24),
        InvoiceFilterChips(
          selected: context.watch<InvoicesProvider>().statusFilter,
          onSelected: (status) =>
              context.read<InvoicesProvider>().setStatusFilter(status),
        ),
        SizedBox(height: isSmall ? 16 : 24),
        Expanded(child: _content(context)),
      ]),
    );
  }

  Widget _header(BuildContext context, bool isSmall) {
    return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(isSmall ? 'Rent & Invoices' : 'Rent Collection & Invoices',
                    style: GoogleFonts.bricolageGrotesque(
                        fontSize: isSmall ? 20 : 26,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.navy)),
                const SizedBox(height: 4),
                Text('Track invoices and payments',
                    style: GoogleFonts.dmSans(
                        fontSize: isSmall ? 12 : 14,
                        color: AppTheme.mutedText)),
              ])),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: () => _showCreate(context),
            icon: const Icon(Icons.add, size: 18),
            label: Text(isSmall ? 'Create' : 'Create Invoice'),
            style: AppTheme.actionButtonStyle,
          ),
        ]);
  }

  Future<void> _showCreate(BuildContext context) async {
    final provider = context.read<InvoicesProvider>();
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const AddInvoiceDialog(),
    );
    if (result == true && context.mounted) await provider.load();
  }

  Widget _content(BuildContext context) {
    final provider = context.watch<InvoicesProvider>();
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
          onPressed: () => context.read<InvoicesProvider>().load(),
          child: const Text('Retry'),
        ),
      ]));
    }
    if (provider.invoices.isEmpty) {
      return Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.receipt_long_outlined,
            size: 64, color: AppTheme.mutedText.withValues(alpha: 0.3)),
        const SizedBox(height: 16),
        Text('No invoices found',
            style: GoogleFonts.bricolageGrotesque(
                fontSize: 20, color: AppTheme.navy)),
        const SizedBox(height: 8),
        Text('Try changing the filter or creating a new invoice.',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(color: AppTheme.mutedText)),
      ]));
    }
    return InvoiceTable(invoices: provider.invoices);
  }
}
