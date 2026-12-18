import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';

class AddInvoiceDialog extends StatefulWidget {
  const AddInvoiceDialog({super.key});

  @override
  State<AddInvoiceDialog> createState() => _AddInvoiceDialogState();
}

class _AddInvoiceDialogState extends State<AddInvoiceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _dueDate = TextEditingController();
  final _description = TextEditingController();
  final _api = ApiService();
  List<Map<String, dynamic>> _leases = [];
  int? _leaseId;
  String _invoiceType = 'RENT';
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLeases();
  }

  @override
  void dispose() {
    _amount.dispose();
    _dueDate.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _loadLeases() async {
    try {
      final response = await _api.getLeases(limit: 100, status: 'ACTIVE');
      final leases = ApiService.extractList(response)
          .whereType<Map<String, dynamic>>()
          .toList();
      if (!mounted) return;
      setState(() {
        _leases = leases;
        _leaseId = leases.isNotEmpty
            ? int.tryParse(leases.first['id'].toString())
            : null;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load active leases.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_leaseId == null) {
      setState(() => _error = 'Please select an active lease');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await _api.createInvoice({
        'lease_id': _leaseId,
        'amount': double.parse(_amount.text),
        'due_date': _dueDate.text,
        'status': 'UNPAID',
        'type': _invoiceType,
        'description': _description.text,
      });
      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Invoice created successfully!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'Failed to create invoice: Please check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 400;
    if (_loading) {
      return const Dialog(
        child: SizedBox(
          width: 100,
          height: 100,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Dialog(
      insetPadding:
          EdgeInsets.symmetric(horizontal: isSmall ? 12 : 40, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: EdgeInsets.all(isSmall ? 16 : 28),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(isSmall),
                    const SizedBox(height: 20),
                    if (_error != null) _errorBanner(),
                    if (_leases.isEmpty)
                      const Text('You need active leases to create an invoice.',
                          style: TextStyle(color: Colors.red, fontSize: 13))
                    else ...[
                      _leaseField(),
                      const SizedBox(height: 12),
                      _typeAndAmount(isSmall),
                      const SizedBox(height: 12),
                      _field(_dueDate, 'Due Date (YYYY-MM-DD)', required: true),
                      const SizedBox(height: 12),
                      _field(_description, 'Description', maxLines: 2),
                      const SizedBox(height: 24),
                      SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _submitting ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.teal,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            child: _submitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2))
                                : const Text('CREATE INVOICE',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                          )),
                    ],
                  ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(bool isSmall) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Flexible(
          child: Text('Create Invoice',
              style: GoogleFonts.bricolageGrotesque(
                  fontSize: isSmall ? 18 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy))),
      IconButton(
          icon: const Icon(Icons.close),
          onPressed: _submitting ? null : () => Navigator.of(context).pop()),
    ]);
  }

  Widget _errorBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(_error!,
          style: TextStyle(color: Colors.red.shade700, fontSize: 13)),
    );
  }

  Widget _leaseField() {
    return DropdownButtonFormField<int>(
      initialValue: _leaseId,
      decoration: _decoration('Select Active Lease'),
      isExpanded: true,
      items: _leases.map((lease) {
        final unit = lease['unit'] is Map
            ? Map<String, dynamic>.from(lease['unit'] as Map)
            : const <String, dynamic>{};
        final tenant = lease['tenant'] is Map
            ? Map<String, dynamic>.from(lease['tenant'] as Map)
            : const <String, dynamic>{};
        return DropdownMenuItem<int>(
          value: int.tryParse(lease['id'].toString()),
          child: Text('Unit ${unit['unit_number']} - ${tenant['username']}',
              overflow: TextOverflow.ellipsis),
        );
      }).toList(),
      onChanged:
          _submitting ? null : (value) => setState(() => _leaseId = value),
    );
  }

  Widget _typeAndAmount(bool isSmall) {
    final type = DropdownButtonFormField<String>(
      initialValue: _invoiceType,
      decoration: _decoration('Invoice Type'),
      isExpanded: true,
      items: const [
        DropdownMenuItem(value: 'RENT', child: Text('Rent')),
        DropdownMenuItem(value: 'DEPOSIT', child: Text('Deposit')),
        DropdownMenuItem(value: 'MAINTENANCE', child: Text('Maintenance Fee')),
        DropdownMenuItem(value: 'LATE_FEE', child: Text('Late Fee')),
      ],
      onChanged:
          _submitting ? null : (value) => setState(() => _invoiceType = value!),
    );
    final amount =
        _field(_amount, 'Amount (KSh)', required: true, number: true);
    if (isSmall) {
      return Column(children: [type, const SizedBox(height: 12), amount]);
    }
    return Row(children: [
      Expanded(child: type),
      const SizedBox(width: 12),
      Expanded(child: amount),
    ]);
  }

  Widget _field(TextEditingController controller, String label,
      {bool required = false, bool number = false, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: number ? TextInputType.number : null,
      decoration: _decoration(label),
      validator:
          required ? (value) => value!.isEmpty ? 'Required' : null : null,
      enabled: !_submitting,
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppTheme.border)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppTheme.border)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppTheme.teal, width: 2)),
    );
  }
}
