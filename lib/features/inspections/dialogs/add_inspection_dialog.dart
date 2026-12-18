import 'package:flutter/material.dart';

import '../../../services/api_service.dart';

class AddInspectionDialog extends StatefulWidget {
  const AddInspectionDialog({super.key});

  @override
  State<AddInspectionDialog> createState() => _AddInspectionDialogState();
}

class _AddInspectionDialogState extends State<AddInspectionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _api = ApiService();
  String _type = 'ROUTINE';
  DateTime? _date;
  String? _leaseId;
  List<dynamic> _leases = [];
  bool _loadingLeases = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadLeases();
  }

  Future<void> _loadLeases() async {
    try {
      final response = await _api.getLeases(status: 'ACTIVE');
      if (!mounted) return;
      setState(() {
        _leases = ApiService.extractList(response);
        _loadingLeases = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingLeases = false);
    }
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _date = date);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() ||
        _date == null ||
        _leaseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please fill all fields.'),
      ));
      return;
    }

    setState(() => _submitting = true);
    try {
      await _api.createInspection({
        'lease_id': int.parse(_leaseId!),
        'inspection_type': _type,
        'date': _date!.toIso8601String().split('T').first,
        'status': 'SCHEDULED',
      });
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Inspection scheduled successfully!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Failed to schedule inspection. Please check your connection.'),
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
      title: const Text('Schedule Inspection'),
      content: SizedBox(
          width: 400,
          child: Form(
            key: _formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (_loadingLeases)
                const CircularProgressIndicator()
              else
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Select Lease (Unit)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  items: _leases
                      .map((lease) => DropdownMenuItem<String>(
                            value: lease['id'].toString(),
                            child: Text(
                                'Lease #${lease['id']} - Unit ${lease['unit']?['unit_number'] ?? ''}'),
                          ))
                      .toList(),
                  onChanged: _submitting
                      ? null
                      : (value) => setState(() => _leaseId = value),
                ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: InputDecoration(
                  labelText: 'Inspection Type',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'ROUTINE', child: Text('Routine Inspection')),
                  DropdownMenuItem(
                      value: 'CHECKIN', child: Text('Move-In / Check-In')),
                  DropdownMenuItem(
                      value: 'CHECKOUT', child: Text('Move-Out / Settlement')),
                ],
                onChanged: _submitting
                    ? null
                    : (value) => setState(() => _type = value!),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _submitting ? null : _selectDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(_date == null
                    ? 'Select Date'
                    : '${_date!.year}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')}'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('SCHEDULE'),
                  )),
            ]),
          )),
    );
  }
}
