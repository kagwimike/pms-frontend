import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../models/unit_record.dart';

class EditUnitDialog extends StatefulWidget {
  const EditUnitDialog({super.key, required this.unit});

  final UnitRecord unit;

  @override
  State<EditUnitDialog> createState() => _EditUnitDialogState();
}

class _EditUnitDialogState extends State<EditUnitDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _unitNumber;
  late final TextEditingController _floor;
  late final TextEditingController _bedrooms;
  late final TextEditingController _rent;
  late String _status;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _unitNumber = TextEditingController(text: widget.unit.unitNumber);
    _floor = TextEditingController(
        text: widget.unit.floor == 'N/A' ? '' : widget.unit.floor);
    _bedrooms = TextEditingController(
        text: widget.unit.bedrooms == 'N/A' ? '' : widget.unit.bedrooms);
    _rent = TextEditingController(text: widget.unit.rentPrice);
    _status = widget.unit.status;
  }

  @override
  void dispose() {
    _unitNumber.dispose();
    _floor.dispose();
    _bedrooms.dispose();
    _rent.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ApiService().updateUnit(widget.unit.id, {
        'unit_number': _unitNumber.text,
        'floor': int.tryParse(_floor.text) ?? 1,
        'bedrooms': int.tryParse(_bedrooms.text) ?? 1,
        'rent_price': double.tryParse(_rent.text) ?? 0,
        'status': _status,
      });
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Unit updated successfully!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'Failed to update unit: Please check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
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
        padding: EdgeInsets.all(isSmall ? 16 : 28),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                            child: Text('Edit Unit',
                                style: GoogleFonts.bricolageGrotesque(
                                    fontSize: isSmall ? 18 : 22,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.navy))),
                        IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: _submitting
                                ? null
                                : () => Navigator.pop(context)),
                      ]),
                  const SizedBox(height: 20),
                  if (_error != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(_error!,
                          style: TextStyle(
                              color: Colors.red.shade700, fontSize: 13)),
                    ),
                  DropdownButtonFormField<String>(
                    initialValue: const ['VACANT', 'OCCUPIED', 'MAINTENANCE']
                            .contains(_status)
                        ? _status
                        : 'VACANT',
                    decoration: _decoration('Status'),
                    items: const [
                      DropdownMenuItem(value: 'VACANT', child: Text('Vacant')),
                      DropdownMenuItem(
                          value: 'OCCUPIED', child: Text('Occupied')),
                      DropdownMenuItem(
                          value: 'MAINTENANCE', child: Text('Maintenance')),
                    ],
                    onChanged: _submitting
                        ? null
                        : (value) => setState(() => _status = value!),
                  ),
                  const SizedBox(height: 12),
                  _field(_unitNumber, 'Unit Number (e.g. A-101)',
                      required: true),
                  const SizedBox(height: 12),
                  _numberRow(isSmall),
                  const SizedBox(height: 12),
                  _field(_rent, 'Monthly Rent (KSh)',
                      required: true, number: true, decimal: true),
                  const SizedBox(height: 24),
                  SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.teal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: _submitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Text('SAVE UNIT',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                      )),
                ]),
          ),
        ),
      ),
    );
  }

  Widget _numberRow(bool isSmall) {
    final floor = _field(_floor, 'Floor', required: true, number: true);
    final bedrooms =
        _field(_bedrooms, 'Bedrooms', required: true, number: true);
    if (isSmall) {
      return Column(children: [floor, const SizedBox(height: 12), bedrooms]);
    }
    return Row(children: [
      Expanded(child: floor),
      const SizedBox(width: 12),
      Expanded(child: bedrooms),
    ]);
  }

  Widget _field(TextEditingController controller, String label,
      {bool required = false, bool number = false, bool decimal = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: decimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : number
              ? TextInputType.number
              : null,
      decoration: _decoration(label),
      validator:
          required ? (value) => value!.isEmpty ? 'Required' : null : null,
      enabled: !_submitting,
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      isDense: true,
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
