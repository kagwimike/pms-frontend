import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../theme/app_theme.dart';
import '../dialogs/add_payment_dialog.dart';
import '../models/payment_record.dart';
import '../providers/payments_provider.dart';
import '../widgets/payment_status_filter.dart';
import '../widgets/payment_table.dart';

class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key, required this.isOwner});

  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PaymentsProvider()..load(),
      child: _PaymentsView(isOwner: isOwner),
    );
  }
}

class _PaymentsView extends StatelessWidget {
  const _PaymentsView({required this.isOwner});

  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PaymentsProvider>();
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text('Payments',
            style: GoogleFonts.inter(
                color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (!isOwner)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: ElevatedButton.icon(
                onPressed: () => _showAddPayment(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Make Payment'),
                style: AppTheme.actionButtonStyle,
              ),
            ),
        ],
      ),
      body: Column(children: [
        PaymentStatusFilter(
          selected: provider.statusFilter,
          onSelected: (status) =>
              context.read<PaymentsProvider>().setStatusFilter(status),
        ),
        Expanded(child: _content(context, provider)),
      ]),
    );
  }

  Widget _content(BuildContext context, PaymentsProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null) {
      return Center(
          child: Text('Error: ${provider.error}',
              style: const TextStyle(color: Colors.red)));
    }
    if (provider.payments.isEmpty) {
      return const Center(child: Text('No payments found.'));
    }
    return PaymentTable(
      payments: provider.payments,
      isOwner: isOwner,
      onUpdateStatus: (payment, status) =>
          _updateStatus(context, payment, status),
    );
  }

  Future<void> _showAddPayment(BuildContext context) async {
    final provider = context.read<PaymentsProvider>();
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const AddPaymentDialog(),
    );
    if (result == true && context.mounted) await provider.load();
  }

  Future<void> _updateStatus(
    BuildContext context,
    PaymentRecord payment,
    String status,
  ) async {
    final provider = context.read<PaymentsProvider>();
    final updated = await provider.updateStatus(payment, status);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
          updated ? 'Status updated to $status' : 'Failed to update payment'),
      backgroundColor: updated ? Colors.green : Colors.red,
    ));
  }
}
