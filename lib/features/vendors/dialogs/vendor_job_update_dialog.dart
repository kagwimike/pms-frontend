import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../models/vendor_job_record.dart';
import '../services/vendor_service.dart';

class VendorJobUpdateDialog extends StatefulWidget {
  const VendorJobUpdateDialog({super.key, required this.job});

  final VendorJobRecord job;

  @override
  State<VendorJobUpdateDialog> createState() => _VendorJobUpdateDialogState();
}

class _VendorJobUpdateDialogState extends State<VendorJobUpdateDialog> {
  late String _status;
  late final TextEditingController _notes;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _status = widget.job.status;
    _notes = TextEditingController(text: widget.job.vendorNotes);
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await VendorService().updateJob(widget.job, {
        'status': _status,
        'vendor_notes': _notes.text,
      });
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Job updated successfully!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'Failed to update job: Please check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _simulateDocument(String type) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Simulated uploading $type document...')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Update Job',
          style: GoogleFonts.bricolageGrotesque(fontWeight: FontWeight.w600)),
      content: SingleChildScrollView(
          child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.red.shade50,
              child:
                  Text(_error!, style: TextStyle(color: Colors.red.shade700)),
            ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue:
                const ['ASSIGNED', 'IN_PROGRESS', 'COMPLETED'].contains(_status)
                    ? _status
                    : 'ASSIGNED',
            decoration: InputDecoration(
              labelText: 'Job Status',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
            items: const [
              DropdownMenuItem(value: 'ASSIGNED', child: Text('Assigned')),
              DropdownMenuItem(
                  value: 'IN_PROGRESS', child: Text('In Progress')),
              DropdownMenuItem(value: 'COMPLETED', child: Text('Completed')),
            ],
            onChanged: _submitting
                ? null
                : (value) => setState(() => _status = value!),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            maxLines: 3,
            enabled: !_submitting,
            decoration: InputDecoration(
              labelText: 'Notes for Manager',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
          ),
          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            OutlinedButton.icon(
              onPressed: () => _simulateDocument('QUOTATION'),
              icon: const Icon(Icons.receipt_long_outlined, size: 18),
              label: const Text('Quote'),
              style: OutlinedButton.styleFrom(foregroundColor: AppTheme.brass),
            ),
            OutlinedButton.icon(
              onPressed: () => _simulateDocument('INVOICE'),
              icon: const Icon(Icons.request_quote_outlined, size: 18),
              label: const Text('Invoice'),
              style: OutlinedButton.styleFrom(foregroundColor: AppTheme.teal),
            ),
          ]),
          const SizedBox(height: 16),
          SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('SAVE UPDATE'),
              )),
        ],
      )),
    );
  }
}
