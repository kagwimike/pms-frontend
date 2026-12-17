import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../models/property_record.dart';

class EditPropertyDialog extends StatefulWidget {
  const EditPropertyDialog({super.key, required this.property});

  final PropertyRecord property;

  @override
  State<EditPropertyDialog> createState() => _EditPropertyDialogState();
}

class _EditPropertyDialogState extends State<EditPropertyDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _city;
  late final TextEditingController _country;
  late final TextEditingController _units;
  late final TextEditingController _description;
  late final TextEditingController _amenities;
  late String _propertyType;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.property;
    _name = TextEditingController(text: p.name);
    _address = TextEditingController(text: p.address);
    _city = TextEditingController(text: p.city);
    _country = TextEditingController(text: p.country);
    _units =
        TextEditingController(text: p.totalUnits == '0' ? '' : p.totalUnits);
    _description = TextEditingController(text: p.description);
    _amenities = TextEditingController(
      text: p.amenities
          .map((item) {
            if (item is Map) return item['name']?.toString() ?? '';
            return item.toString();
          })
          .where((item) => item.isNotEmpty)
          .join(', '),
    );
    final type = p.propertyType.toUpperCase();
    _propertyType = const ['APARTMENT', 'HOTEL', 'AIRBNB'].contains(type)
        ? type
        : 'APARTMENT';
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _city.dispose();
    _country.dispose();
    _units.dispose();
    _description.dispose();
    _amenities.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await ApiService().updateProperty(widget.property.id, {
        'name': _name.text,
        'property_type': _propertyType,
        'address': _address.text,
        'city': _city.text,
        'country': _country.text,
        'description': _description.text,
        if (_units.text.isNotEmpty) 'total_units': _units.text,
        if (_amenities.text.isNotEmpty)
          'new_amenities': _amenities.text
              .split(',')
              .map((item) => item.trim())
              .where((item) => item.isNotEmpty)
              .toList(),
      });
      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Property updated successfully!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'Failed to update property: Please check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
                _header(isSmall),
                const SizedBox(height: 20),
                if (_error != null) _errorBanner(),
                _field(_name, 'Property Name', required: true),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _propertyType,
                  decoration: _decoration('Property Type'),
                  items: const [
                    DropdownMenuItem(
                        value: 'APARTMENT', child: Text('Apartment')),
                    DropdownMenuItem(value: 'HOTEL', child: Text('Hotel')),
                    DropdownMenuItem(value: 'AIRBNB', child: Text('Airbnb')),
                  ],
                  onChanged: _isLoading
                      ? null
                      : (value) => setState(() => _propertyType = value!),
                ),
                const SizedBox(height: 12),
                _field(_address, 'Address', required: true),
                const SizedBox(height: 12),
                _locationRow(isSmall),
                const SizedBox(height: 12),
                _field(_units, 'Total Units (Optional)', number: true),
                const SizedBox(height: 12),
                _field(_amenities, 'Amenities (comma separated)'),
                const SizedBox(height: 12),
                _field(_description, 'Description (Optional)', maxLines: 2),
                const SizedBox(height: 24),
                _submitButton(),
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
          child: Text('Edit Property',
              style: GoogleFonts.bricolageGrotesque(
                  fontSize: isSmall ? 18 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy))),
      IconButton(
        icon: const Icon(Icons.close),
        onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
      ),
    ]);
  }

  Widget _errorBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(_error!,
          style: TextStyle(color: Colors.red.shade700, fontSize: 13)),
    );
  }

  Widget _locationRow(bool isSmall) {
    final city = _field(_city, 'City', required: true);
    final country = _field(_country, 'Country', required: true);
    if (isSmall) {
      return Column(children: [city, const SizedBox(height: 12), country]);
    }
    return Row(children: [
      Expanded(child: city),
      const SizedBox(width: 12),
      Expanded(child: country),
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
      enabled: !_isLoading,
    );
  }

  Widget _submitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.teal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
            : const Text('SAVE PROPERTY',
                style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      isDense: true,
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
