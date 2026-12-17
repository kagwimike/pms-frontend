import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../widgets/bank_payment_channel.dart';
import '../widgets/mpesa_payment_channel.dart';

class TenantPaymentDialog extends StatefulWidget {
  const TenantPaymentDialog({
    super.key,
    required this.invoice,
    required this.onPaymentCompleted,
  });

  final Map<String, dynamic> invoice;
  final VoidCallback onPaymentCompleted;

  static Future<void> show(
    BuildContext context, {
    required Map<String, dynamic> invoice,
    required VoidCallback onPaymentCompleted,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => TenantPaymentDialog(
        invoice: invoice,
        onPaymentCompleted: onPaymentCompleted,
      ),
    );
  }

  @override
  State<TenantPaymentDialog> createState() => _TenantPaymentDialogState();
}

class _TenantPaymentDialogState extends State<TenantPaymentDialog> {
  final _api = ApiService();
  final _phone = TextEditingController(text: '07');
  List<dynamic> _bankAccounts = [];
  bool _loadingGateways = true;
  bool _submittingMpesa = false;
  String _channel = 'MPESA';

  double get _outstandingBalance {
    final total =
        double.tryParse(widget.invoice['amount']?.toString() ?? '0') ?? 0;
    final paid =
        double.tryParse(widget.invoice['amount_paid']?.toString() ?? '0') ?? 0;
    final balance = total - paid;
    return balance > 0 ? balance : total;
  }

  @override
  void initState() {
    super.initState();
    _fetchGateways();
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _fetchGateways() async {
    try {
      final response =
          await _api.getPaymentGateways(invoiceId: widget.invoice['id']);
      final data = response['data'];
      if (data is Map && data['bank'] is Map) {
        final accounts = data['bank']['accounts'];
        if (accounts is List) _bankAccounts = List<dynamic>.from(accounts);
      }
    } catch (_) {
      // The M-Pesa channel remains available if gateway lookup fails.
    } finally {
      if (mounted) setState(() => _loadingGateways = false);
    }
  }

  Future<void> _payMpesa() async {
    final phone = _phone.text.trim();
    if (phone.isEmpty || phone.length < 9) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please enter a valid M-Pesa phone number'),
      ));
      return;
    }

    setState(() => _submittingMpesa = true);
    try {
      await _api.initiateMpesaPayment(
        widget.invoice['id'],
        phone,
        _outstandingBalance,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'M-Pesa STK push prompt sent to your phone. Enter PIN to complete.'),
        backgroundColor: Color(0xFF0F6B4F),
        duration: Duration(seconds: 5),
      ));
      widget.onPaymentCompleted();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('M-Pesa initiation failed: $error'),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _submittingMpesa = false);
    }
  }

  Future<void> _submitBankProof(
    Map<String, dynamic>? account,
    String reference,
    String notes,
  ) async {
    try {
      await _api.submitBankPaymentProof(
        invoiceId: widget.invoice['id'],
        amount: _outstandingBalance,
        reference: reference,
        bankAccountId: account?['id'],
        notes: notes,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'Bank deposit proof submitted! It will be verified against the bank statement.'),
        backgroundColor: Color(0xFF0F6B4F),
        duration: Duration(seconds: 5),
      ));
      widget.onPaymentCompleted();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Submission failed: $error'),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final invoiceId = widget.invoice['id'];
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Pay Invoice #$invoiceId',
                                style: GoogleFonts.bricolageGrotesque(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.navy)),
                            Text(
                                'Outstanding: KSh ${_outstandingBalance.toStringAsFixed(2)}',
                                style: GoogleFonts.dmSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0F6B4F))),
                          ]),
                      IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context)),
                    ]),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(children: [
                    Expanded(
                        child: _channelTab('MPESA', 'M-Pesa Express',
                            Icons.phonelink_ring_outlined)),
                    const SizedBox(width: 4),
                    Expanded(
                        child: _channelTab('BANK', 'Bank Transfer / Deposit',
                            Icons.account_balance_outlined)),
                  ]),
                ),
                const SizedBox(height: 20),
                if (_channel == 'MPESA')
                  MpesaPaymentChannel(
                    phoneController: _phone,
                    isSubmitting: _submittingMpesa,
                    outstandingBalance: _outstandingBalance,
                    onSubmit: _payMpesa,
                  )
                else if (_loadingGateways)
                  const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFF0F6B4F))))
                else
                  BankPaymentChannel(
                    accounts: _bankAccounts,
                    invoiceId: invoiceId,
                    onSubmit: _submitBankProof,
                  ),
              ]),
        ),
      ),
    );
  }

  Widget _channelTab(String channel, String label, IconData icon) {
    final selected = _channel == channel;
    return GestureDetector(
      onTap: () => setState(() => _channel = channel),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon,
              size: 18,
              color:
                  selected ? const Color(0xFF0F6B4F) : const Color(0xFF6B7280)),
          const SizedBox(width: 8),
          Text(label,
              style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? const Color(0xFF0F6B4F)
                      : const Color(0xFF6B7280))),
        ]),
      ),
    );
  }
}
