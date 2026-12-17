import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

class PaymentStatusFilter extends StatelessWidget {
  const PaymentStatusFilter({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        _chip('ALL', 'All'),
        const SizedBox(width: 8),
        _chip('PENDING', 'Pending'),
        const SizedBox(width: 8),
        _chip('CONFIRMED', 'Confirmed'),
        const SizedBox(width: 8),
        _chip('FAILED', 'Failed'),
        const SizedBox(width: 8),
        _chip('UNMATCHED', 'Unmatched'),
      ]),
    );
  }

  Widget _chip(String status, String label) {
    final isSelected = selected == status;
    return ActionChip(
      label: Text(label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
          )),
      backgroundColor: isSelected ? AppTheme.teal : Colors.grey.shade200,
      onPressed: () => onSelected(status),
    );
  }
}
