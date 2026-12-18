import 'package:flutter/material.dart';

class AddDamageDialog extends StatefulWidget {
  const AddDamageDialog(
      {super.key, required this.catalog, required this.onSave});

  final List<dynamic> catalog;
  final Future<void> Function(Map<String, dynamic> data) onSave;

  @override
  State<AddDamageDialog> createState() => _AddDamageDialogState();
}

class _AddDamageDialogState extends State<AddDamageDialog> {
  Map<String, dynamic>? _item;
  final _name = TextEditingController();
  final _price = TextEditingController(text: '0');
  final _quantity = TextEditingController(text: '1');
  final _description = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _quantity.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Record Damage / Deduction'),
      content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<Map<String, dynamic>>(
              decoration: const InputDecoration(labelText: 'Catalog Item'),
              items: widget.catalog.map((entry) {
                final item = Map<String, dynamic>.from(entry as Map);
                return DropdownMenuItem(
                    value: item,
                    child: Text(item['name']?.toString() ?? 'Item'));
              }).toList(),
              onChanged: (item) {
                if (item == null) return;
                setState(() {
                  _item = item;
                  _name.text = item['name']?.toString() ?? '';
                  _price.text = item['default_price']?.toString() ?? '0';
                  _description.text = item['description']?.toString() ?? '';
                });
              },
            ),
            const SizedBox(height: 12),
            TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Item Name')),
            const SizedBox(height: 12),
            TextField(
                controller: _price,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Unit Price (KSh)')),
            const SizedBox(height: 12),
            TextField(
                controller: _quantity,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantity')),
            const SizedBox(height: 12),
            TextField(
                controller: _description,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Description')),
          ]))),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        ElevatedButton(
            onPressed: _submitting
                ? null
                : () async {
                    setState(() => _submitting = true);
                    await widget.onSave({
                      'item_name': _name.text,
                      'condition': 'BROKEN',
                      'unit_price': double.tryParse(_price.text) ?? 0,
                      'quantity': int.tryParse(_quantity.text) ?? 1,
                      'charge_target': 'TENANT_DEPOSIT',
                      'description': _description.text,
                      if (_item?['item_key'] != null)
                        'item_key': _item!['item_key'],
                    });
                    if (context.mounted) Navigator.pop(context);
                  },
            child: const Text('Save Damage')),
      ],
    );
  }
}
