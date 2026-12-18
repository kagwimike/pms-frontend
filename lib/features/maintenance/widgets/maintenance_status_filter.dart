import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';

class MaintenanceStatusFilter extends StatelessWidget {
  const MaintenanceStatusFilter({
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
      child: Row(children: [
        _chip('ALL', 'All'),
        const SizedBox(width: 8),
        _chip('PENDING', 'Pending'),
        const SizedBox(width: 8),
        _chip('ASSIGNED', 'Assigned'),
        const SizedBox(width: 8),
        _chip('IN_PROGRESS', 'In Progress'),
        const SizedBox(width: 8),
        _chip('COMPLETED', 'Completed'),
        const SizedBox(width: 8),
        _chip('VERIFIED', 'Verified'),
        const SizedBox(width: 8),
        _chip('CANCELLED', 'Cancelled'),
      ]),
    );
  }

  Widget _chip(String value, String label) {
    final isSelected = selected == value;
    return FilterChip(
      selected: isSelected,
      label: Text(label),
      labelStyle: GoogleFonts.dmSans(
        color: isSelected ? Colors.white : AppTheme.navy,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
      ),
      backgroundColor: Colors.white,
      selectedColor: AppTheme.navy,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isSelected ? AppTheme.navy : AppTheme.border),
      ),
      onSelected: (_) => onSelected(value),
    );
  }
}
