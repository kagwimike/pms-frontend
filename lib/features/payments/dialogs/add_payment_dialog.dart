import 'package:flutter/material.dart';

import '../../../services/api_service.dart';

class AddPaymentDialog extends StatefulWidget {
  const AddPaymentDialog({super.key});

  @override
  State<AddPaymentDialog> createState() => _AddPaymentDialogState();
}

class _AddPaymentDialogState extends State<AddPaymentDialog> {
  final _api = ApiService();
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  final _phone = TextEditingController();
  String _method = 'MPESA';
  String? _invoiceId;
  List<dynamic> _invoices = [];
  bool _loadingInvoices = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadInvoices();
  }

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _loadInvoices() async {
    try {
      final response = await _api.getInvoices(status: 'PENDING');
      if (!mounted) return;
      setState(() {
        _invoices = ApiService.extractList(response);
        _loadingInvoices = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingInvoices = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_method == 'MPESA' && _invoiceId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please select an invoice for M-Pesa payments.'),
      ));
      return;
    }

    setState(() => _submitting = true);
    try {
      if (_method == 'MPESA') {
        await _api.initiateMpesaPayment(
          int.parse(_invoiceId!),
          _phone.text,
          double.parse(_amount.text),
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('STK Push sent to your phone!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ));
        Navigator.pop(context, true);
      } else {
        await _api.createPayment({
          'amount': double.parse(_amount.text),
          'payment_method': _method,
          'transaction_reference': _reference.text,
          if (_invoiceId != null) 'invoice_id': int.parse(_invoiceId!),
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Payment added successfully!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ));
        Navigator.pop(context, true);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Failed to submit payment. Please check your connection.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Make a Payment'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (_loadingInvoices)
                const CircularProgressIndicator()
              else
                DropdownButtonFormField<String>(
                  decoration: _decoration('Select Invoice (Optional)'),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('No Invoice / Unmatched'),
                    ),
                    ..._invoices.map((invoice) => DropdownMenuItem<String>(
                          value: invoice['id'].toString(),
                          child: Text(
                              'Inv #${invoice['id']} - KSh ${invoice['amount']}'),
                        )),
                  ],
                  onChanged: _submitting
                      ? null
                      : (value) => setState(() => _invoiceId = value),
                ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _method,
                decoration: _decoration('Payment Method'),
                items: const [
                  DropdownMenuItem(value: 'MPESA', child: Text('M-Pesa')),
                  DropdownMenuItem(
                      value: 'BANK_TRANSFER', child: Text('Bank Transfer')),
                  DropdownMenuItem(value: 'CARD', child: Text('Card')),
                  DropdownMenuItem(value: 'CASH', child: Text('Cash')),
                ],
                onChanged: _submitting
                    ? null
                    : (value) => setState(() => _method = value!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amount,
                decoration: _decoration('Amount (KSh)'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Required' : null,
                enabled: !_submitting,
              ),
              if (_method != 'MPESA') ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _reference,
                  decoration: _decoration('Transaction Reference'),
                  validator: (value) => value!.isEmpty ? 'Required' : null,
                  enabled: !_submitting,
                ),
              ],
              if (_method == 'MPESA') ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phone,
                  decoration: _decoration('M-Pesa Phone Number (254...)'),
                  validator: (value) => value!.isEmpty ? 'Required' : null,
                  enabled: !_submitting,
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('SUBMIT'),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
