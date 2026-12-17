import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';

class AddLeaseDialog extends StatefulWidget {
  const AddLeaseDialog({super.key});

  @override
  State<AddLeaseDialog> createState() => _AddLeaseDialogState();
}

class _AddLeaseDialogState extends State<AddLeaseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _startDate = TextEditingController();
  final _endDate = TextEditingController();
  final _rent = TextEditingController();
  final _deposit = TextEditingController();
  final _notes = TextEditingController();
  final _api = ApiService();

  List<Map<String, dynamic>> _units = [];
  List<Map<String, dynamic>> _tenants = [];
  int? _unitId;
  int? _tenantId;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  @override
  void dispose() {
    _startDate.dispose();
    _endDate.dispose();
    _rent.dispose();
    _deposit.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    try {
      final unitResponse = await _api.getUnits(limit: 100, status: 'VACANT');
      final tenantResponse = await _api.getUsers(limit: 100);
      final units = ApiService.extractList(unitResponse)
          .whereType<Map<String, dynamic>>()
          .toList();
      final tenants = ApiService.extractList(tenantResponse)
          .whereType<Map<String, dynamic>>()
          .where((tenant) => tenant['role'] == 'TENANT')
          .toList();
      if (!mounted) return;
      setState(() {
        _units = units;
        _tenants = tenants;
        _unitId = units.isNotEmpty
            ? int.tryParse(units.first['id'].toString())
            : null;
        _tenantId = tenants.isNotEmpty
            ? int.tryParse(tenants.first['id'].toString())
            : null;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = "Failed to load units/tenants. Can't create lease.";
        _isLoading = false;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_unitId == null || _tenantId == null) {
      setState(() => _error = 'Please select a unit and a tenant');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      await _api.createLease({
        'unit_id': _unitId,
        'tenant_id': _tenantId,
        'start_date': _startDate.text,
        'end_date': _endDate.text,
        'rent_amount': double.parse(_rent.text),
        'deposit_amount': double.parse(_deposit.text),
        'status': 'PENDING',
        'notes': _notes.text,
      });
      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Lease created successfully!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'Failed to create lease: Please check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 400;
    if (_isLoading) {
      return const SizedBox(
        width: 100,
        height: 100,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: isSmall
            ? const BorderRadius.vertical(top: Radius.circular(20))
            : BorderRadius.circular(16),
      ),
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
                if (_error != null)
                  Text(_error!,
                      style:
                          TextStyle(color: Colors.red.shade700, fontSize: 13)),
                if (_error != null) const SizedBox(height: 12),
                if (_units.isEmpty || _tenants.isEmpty)
                  const Text(
                    "You need vacant units and registered tenants to create a lease.",
                    style: TextStyle(color: Colors.red, fontSize: 13),
                  )
                else ...[
                  _unitTenantRow(isSmall),
                  const SizedBox(height: 12),
                  _dateRow(isSmall),
                  const SizedBox(height: 12),
                  _moneyRow(isSmall),
                  const SizedBox(height: 12),
                  _field(_notes, 'Notes (Optional)', maxLines: 3),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Text('CREATE LEASE',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(bool isSmall) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Flexible(
          child: Text('Create Lease',
              style: GoogleFonts.bricolageGrotesque(
                  fontSize: isSmall ? 18 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy))),
      IconButton(
        icon: const Icon(Icons.close),
        onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
      ),
    ]);
  }

  Widget _unitTenantRow(bool isSmall) {
    final unitField = DropdownButtonFormField<int>(
      initialValue: _unitId,
      decoration: _decoration('Select Unit (Vacant)'),
      isExpanded: true,
      items: _units
          .map((unit) => DropdownMenuItem<int>(
                value: int.tryParse(unit['id'].toString()),
                child: Text('Unit ${unit['unit_number']}',
                    overflow: TextOverflow.ellipsis),
              ))
          .toList(),
      onChanged:
          _isSubmitting ? null : (value) => setState(() => _unitId = value),
    );
    final tenantField = DropdownButtonFormField<int>(
      initialValue: _tenantId,
      decoration: _decoration('Select Tenant'),
      isExpanded: true,
      items: _tenants
          .map((tenant) => DropdownMenuItem<int>(
                value: int.tryParse(tenant['id'].toString()),
                child: Text(
                  tenant['username']?.toString() ??
                      tenant['email']?.toString() ??
                      'Unknown',
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged:
          _isSubmitting ? null : (value) => setState(() => _tenantId = value),
    );
    if (isSmall) {
      return Column(
          children: [unitField, const SizedBox(height: 12), tenantField]);
    }
    return Row(children: [
      Expanded(child: unitField),
      const SizedBox(width: 12),
      Expanded(child: tenantField),
    ]);
  }

  Widget _dateRow(bool isSmall) {
    final start = _field(_startDate, 'Start Date (YYYY-MM-DD)', required: true);
    final end = _field(_endDate, 'End Date (YYYY-MM-DD)', required: true);
    if (isSmall) {
      return Column(children: [start, const SizedBox(height: 12), end]);
    }
    return Row(children: [
      Expanded(child: start),
      const SizedBox(width: 12),
      Expanded(child: end)
    ]);
  }

  Widget _moneyRow(bool isSmall) {
    final rent =
        _field(_rent, 'Monthly Rent (KSh)', required: true, number: true);
    final deposit = _field(_deposit, 'Security Deposit (KSh)',
        required: true, number: true);
    if (isSmall) {
      return Column(children: [rent, const SizedBox(height: 12), deposit]);
    }
    return Row(children: [
      Expanded(child: rent),
      const SizedBox(width: 12),
      Expanded(child: deposit)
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
      enabled: !_isSubmitting,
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
