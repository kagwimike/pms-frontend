import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/plan_upgrade_modal.dart';

class AddUnitDialog extends StatefulWidget {
  const AddUnitDialog({super.key});

  @override
  State<AddUnitDialog> createState() => _AddUnitDialogState();
}

class _AddUnitDialogState extends State<AddUnitDialog> {
  final _formKey = GlobalKey<FormState>();
  final _unitNumber = TextEditingController();
  final _floor = TextEditingController(text: '1');
  final _bedrooms = TextEditingController(text: '1');
  final _rent = TextEditingController();
  final _api = ApiService();
  List<Map<String, dynamic>> _properties = [];
  int? _propertyId;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProperties();
  }

  @override
  void dispose() {
    _unitNumber.dispose();
    _floor.dispose();
    _bedrooms.dispose();
    _rent.dispose();
    super.dispose();
  }

  Future<void> _loadProperties() async {
    try {
      final response = await _api.getProperties(limit: 50);
      final properties = ApiService.extractList(response)
          .whereType<Map<String, dynamic>>()
          .toList();
      if (!mounted) return;
      setState(() {
        _properties = properties;
        _propertyId = properties.isNotEmpty
            ? int.tryParse(properties.first['id'].toString())
            : null;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = "Failed to load properties. Can't add unit.";
          _loading = false;
        });
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_propertyId == null) {
      setState(() => _error = 'Please select a property');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await _api.createUnit({
        'property_id': _propertyId,
        'unit_number': _unitNumber.text,
        'floor': int.parse(_floor.text),
        'bedrooms': int.parse(_bedrooms.text),
        'rent_price': double.parse(_rent.text),
        'status': 'VACANT',
      });
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Unit added successfully!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (error) {
      final message = error is ApiException ? error.message : error.toString();
      final requiresUpgrade = error is ApiException && error.requiresUpgrade;
      final text = message.toLowerCase();
      final quota = requiresUpgrade ||
          text.contains('quota') ||
          text.contains('plan limit') ||
          text.contains('expired') ||
          text.contains('upgrade');
      if (quota && mounted) {
        Navigator.pop(context);
        PlanUpgradeModal.show(context, message: message);
        return;
      }
      if (mounted) {
        setState(() => _error = message.isNotEmpty
            ? message
            : 'Failed to create unit. Please try again.');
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
            child: Center(child: CircularProgressIndicator())),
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
                  if (_error != null) _errorBanner(),
                  if (_properties.isEmpty)
                    const Text(
                        'You must create a property first before adding units.',
                        style: TextStyle(color: Colors.red))
                  else ...[
                    DropdownButtonFormField<int>(
                      initialValue: _propertyId,
                      decoration: _decoration('Select Property'),
                      isExpanded: true,
                      items: _properties
                          .map((property) => DropdownMenuItem<int>(
                                value: int.tryParse(property['id'].toString()),
                                child: Text(property['name'] ?? 'Unknown',
                                    overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: _submitting
                          ? null
                          : (value) => setState(() => _propertyId = value),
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
                          onPressed: _submitting || _properties.isEmpty
                              ? null
                              : _submit,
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
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                        )),
                  ],
                ]),
          ),
        ),
      ),
    );
  }

  Widget _header(bool isSmall) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Flexible(
          child: Text('Add New Unit',
              style: GoogleFonts.bricolageGrotesque(
                  fontSize: isSmall ? 18 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy))),
      IconButton(
          icon: const Icon(Icons.close),
          onPressed: _submitting ? null : () => Navigator.pop(context)),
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
      enabledBorder:
          OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppTheme.teal, width: 2),
      ),
    );
  }
}
