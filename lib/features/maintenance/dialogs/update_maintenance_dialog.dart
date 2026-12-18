import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../models/maintenance_request.dart';

class UpdateMaintenanceDialog extends StatefulWidget {
  const UpdateMaintenanceDialog({super.key, required this.request});

  final MaintenanceRequestRecord request;

  @override
  State<UpdateMaintenanceDialog> createState() =>
      _UpdateMaintenanceDialogState();
}

class _UpdateMaintenanceDialogState extends State<UpdateMaintenanceDialog> {
  late String _status;
  late String _priority;
  late final TextEditingController _notes;
  String? _vendorId;
  List<dynamic> _vendors = [];
  bool _loadingVendors = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _status = widget.request.status;
    _priority = widget.request.priority;
    _notes = TextEditingController(text: widget.request.vendorNotes);
    _vendorId = widget.request.assignedVendorId?.toString();
    _loadVendors();
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _loadVendors() async {
    try {
      final response = await ApiService().getVendors(limit: 100);
      if (!mounted) return;
      setState(() {
        _vendors = ApiService.extractList(response);
        _loadingVendors = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingVendors = false);
    }
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ApiService().updateMaintenanceRequest(widget.request.id, {
        'status': _status,
        'priority': _priority,
        'vendor_notes': _notes.text,
        'assigned_vendor_id':
            _vendorId != null ? int.tryParse(_vendorId!) : null,
      });
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Status updated successfully!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (_) {
      if (mounted) {
        setState(() =>
            _error = 'Failed to update status. Please check your connection.');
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
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                          child: Text('Update Status',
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
                const SizedBox(height: 8),
                Text(widget.request.title,
                    style: GoogleFonts.dmSans(
                        fontSize: 14, color: AppTheme.mutedText)),
                const SizedBox(height: 24),
                if (_error != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(_error!,
                        style: TextStyle(color: Colors.red.shade700)),
                  ),
                _dropdown(
                    'Priority',
                    _priority,
                    const ['LOW', 'MEDIUM', 'HIGH', 'URGENT'],
                    (value) => setState(() => _priority = value)),
                const SizedBox(height: 16),
                _dropdown(
                    'Status',
                    _status,
                    const [
                      'PENDING',
                      'ASSIGNED',
                      'IN_PROGRESS',
                      'COMPLETED',
                      'VERIFIED',
                      'CANCELLED'
                    ],
                    (value) => setState(() => _status = value)),
                const SizedBox(height: 16),
                if (!_loadingVendors)
                  DropdownButtonFormField<String>(
                    initialValue: _vendorId,
                    decoration: _decoration('Assign Vendor'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('None')),
                      ..._vendors.map((vendor) => DropdownMenuItem<String>(
                            value: vendor['id'].toString(),
                            child: Text(vendor['name']?.toString() ?? 'Vendor'),
                          )),
                    ],
                    onChanged: _submitting
                        ? null
                        : (value) => setState(() => _vendorId = value),
                  ),
                if (!_loadingVendors) const SizedBox(height: 16),
                TextField(
                  controller: _notes,
                  maxLines: 3,
                  enabled: !_submitting,
                  decoration: _decoration('Vendor Notes'),
                ),
                const SizedBox(height: 24),
                SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Text('SAVE CHANGES'),
                    )),
              ]),
        ),
      ),
    );
  }

  Widget _dropdown(String label, String value, List<String> values,
      ValueChanged<String> onChanged) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: _decoration(label),
      items: values
          .map((item) => DropdownMenuItem(
                value: item,
                child: Text(item.replaceAll('_', ' ')),
              ))
          .toList(),
      onChanged: _submitting
          ? null
          : (selected) {
              if (selected != null) onChanged(selected);
            },
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      filled: true,
      fillColor: Colors.grey.shade50,
    );
  }
}
