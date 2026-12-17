import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';

class BankPaymentChannel extends StatefulWidget {
  const BankPaymentChannel({
    super.key,
    required this.accounts,
    required this.invoiceId,
    required this.onSubmit,
  });

  final List<dynamic> accounts;
  final int invoiceId;
  final Future<void> Function(
      Map<String, dynamic>? account, String reference, String notes) onSubmit;

  @override
  State<BankPaymentChannel> createState() => _BankPaymentChannelState();
}

class _BankPaymentChannelState extends State<BankPaymentChannel> {
  Map<String, dynamic>? _selected;
  final _reference = TextEditingController();
  final _notes = TextEditingController();
  bool _showProof = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.accounts.isNotEmpty) {
      _selected = Map<String, dynamic>.from(widget.accounts.first as Map);
    }
  }

  @override
  void dispose() {
    _reference.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reference = _reference.text.trim();
    if (reference.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please enter the bank transaction reference / code'),
      ));
      return;
    }
    setState(() => _submitting = true);
    await widget.onSubmit(_selected, reference, _notes.text.trim());
    if (mounted) setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.accounts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF59E0B)),
        ),
        child: Column(children: [
          const Icon(Icons.account_balance, color: Color(0xFFD97706), size: 32),
          const SizedBox(height: 10),
          Text('No Direct Bank Accounts Configured',
              style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w700, color: const Color(0xFF92400E))),
          const SizedBox(height: 4),
          Text(
            'No agency bank account has been published. Please pay via M-Pesa or contact management.',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
                fontSize: 12, color: const Color(0xFF92400E)),
          ),
        ]),
      );
    }

    final narration = 'INV-${widget.invoiceId}';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (widget.accounts.length > 1) ...[
        Text('Select Destination Bank',
            style: GoogleFonts.dmSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.navy)),
        const SizedBox(height: 6),
        DropdownButtonFormField<Map<String, dynamic>>(
          initialValue: _selected,
          items: widget.accounts.map((account) {
            final map = Map<String, dynamic>.from(account as Map);
            return DropdownMenuItem(
              value: map,
              child: Text('${map['bank_name']} - ${map['account_number']}'),
            );
          }).toList(),
          onChanged: (value) => setState(() => _selected = value),
        ),
        const SizedBox(height: 14),
      ],
      _accountCard(narration),
      const SizedBox(height: 18),
      if (!_showProof)
        OutlinedButton.icon(
          onPressed: () => setState(() => _showProof = true),
          icon: const Icon(Icons.receipt_long, color: Color(0xFF0F6B4F)),
          label: const Text('I Have Made The Transfer • Submit Reference'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF0F6B4F),
            side: const BorderSide(color: Color(0xFF0F6B4F)),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        )
      else
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextField(
                controller: _reference,
                decoration: const InputDecoration(
                    labelText: 'Bank Transaction Code / Ref')),
            const SizedBox(height: 10),
            TextField(
                controller: _notes,
                decoration: const InputDecoration(
                    labelText: 'Additional Notes (Optional)')),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _submitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F6B4F),
                foregroundColor: Colors.white,
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('CONFIRM & SUBMIT TO MANAGEMENT'),
            ),
          ]),
        ),
    ]);
  }

  Widget _accountCard(String narration) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_selected?['bank_name']?.toString() ?? 'Bank Account',
            style: GoogleFonts.bricolageGrotesque(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.navy)),
        const SizedBox(height: 8),
        Text('Account: ${_selected?['account_number'] ?? 'N/A'}'),
        Text('Name: ${_selected?['account_name'] ?? 'Collection Account'}'),
        if (_selected?['branch_name'] != null)
          Text('Branch: ${_selected!['branch_name']}'),
        const SizedBox(height: 12),
        Text('Narration reference',
            style: GoogleFonts.dmSans(
                fontSize: 12, color: const Color(0xFF92400E))),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
              child: Text(narration,
                  style: GoogleFonts.bricolageGrotesque(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF92400E)))),
          ElevatedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: narration));
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Narration Reference copied: $narration'),
                duration: const Duration(seconds: 2),
              ));
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('COPY REF'),
          ),
        ]),
      ]),
    );
  }
}
