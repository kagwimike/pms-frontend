import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

class InspectionFilterChips extends StatelessWidget {
  const InspectionFilterChips(
      {super.key, required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        _chip('ALL', 'All Inspections'),
        const SizedBox(width: 8),
        _chip('MOVE_IN', 'Move-In (Check-In)'),
        const SizedBox(width: 8),
        _chip('MOVE_OUT', 'Move-Out (Settlement)'),
        const SizedBox(width: 8),
        _chip('ROUTINE', 'Routine Periodic'),
      ]),
    );
  }

  Widget _chip(String value, String label) {
    final isSelected = selected == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(value),
      selectedColor: AppTheme.teal.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.teal : Colors.grey.shade800,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
    );
  }
}
