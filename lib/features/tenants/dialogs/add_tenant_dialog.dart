import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';

class AddTenantDialog extends StatefulWidget {
  const AddTenantDialog({super.key});

  @override
  State<AddTenantDialog> createState() => _AddTenantDialogState();
}

class _AddTenantDialogState extends State<AddTenantDialog> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _idPassportController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _citizenshipController = TextEditingController();
  String _gender = 'PREFER_NOT_TO_SAY';
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _idPassportController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _citizenshipController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      final username = 'tenant_${DateTime.now().microsecondsSinceEpoch}';
      await ApiService().createTenant({
        'first_name': _firstNameController.text.trim(),
        'last_name': _lastNameController.text.trim(),
        'email': _emailController.text.trim(),
        'username': username,
        'tenant_id_passport': _idPassportController.text.trim(),
        'phone': _phoneController.text.trim(),
        'citizenship': _citizenshipController.text.trim(),
        'gender': _gender,
      });
      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Invitation email sent to tenant.'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Failed to send tenant invitation: $error');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 400;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: isSmall
            ? const BorderRadius.vertical(top: Radius.circular(20))
            : BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(),
                const SizedBox(height: 20),
                if (_error != null) _errorBanner(),
                _nameRow(),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _idPassportController,
                  decoration: _inputDecoration('Tenant ID or Passport'),
                  validator: (value) => value!.isEmpty ? 'Required' : null,
                  enabled: !_isSubmitting,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  decoration: _inputDecoration('Email Address'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) =>
                      !value!.contains('@') ? 'Invalid email' : null,
                  enabled: !_isSubmitting,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  decoration: _inputDecoration('Phone Number'),
                  keyboardType: TextInputType.phone,
                  validator: (value) => value!.isEmpty ? 'Required' : null,
                  enabled: !_isSubmitting,
                ),
                const SizedBox(height: 12),
                _detailsRow(),
                const SizedBox(height: 24),
                _submitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Add Tenant',
            style: GoogleFonts.bricolageGrotesque(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.navy)),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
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

  Widget _nameRow() {
    return Row(children: [
      Expanded(
          child: TextFormField(
              controller: _firstNameController,
              decoration: _inputDecoration('First Name'),
              validator: (value) => value!.isEmpty ? 'Required' : null,
              enabled: !_isSubmitting)),
      const SizedBox(width: 12),
      Expanded(
          child: TextFormField(
              controller: _lastNameController,
              decoration: _inputDecoration('Last Name'),
              validator: (value) => value!.isEmpty ? 'Required' : null,
              enabled: !_isSubmitting)),
    ]);
  }

  Widget _detailsRow() {
    return Row(children: [
      Expanded(
          child: TextFormField(
              controller: _citizenshipController,
              decoration: _inputDecoration('Citizenship'),
              validator: (value) => value!.isEmpty ? 'Required' : null,
              enabled: !_isSubmitting)),
      const SizedBox(width: 12),
      Expanded(
          child: DropdownButtonFormField<String>(
        initialValue: _gender,
        decoration: _inputDecoration('Gender'),
        items: const [
          DropdownMenuItem(value: 'MALE', child: Text('Male')),
          DropdownMenuItem(value: 'FEMALE', child: Text('Female')),
          DropdownMenuItem(value: 'OTHER', child: Text('Other')),
          DropdownMenuItem(
              value: 'PREFER_NOT_TO_SAY', child: Text('Prefer not to say')),
        ],
        onChanged:
            _isSubmitting ? null : (value) => setState(() => _gender = value!),
      )),
    ]);
  }

  Widget _submitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.teal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
            : const Text('ADD TENANT',
                style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppTheme.teal, width: 2),
      ),
    );
  }
}
