import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../../../widgets/plan_upgrade_modal.dart';

class UnitQuotaBanner extends StatelessWidget {
  const UnitQuotaBanner({
    super.key,
    required this.subscription,
    required this.currentUnits,
  });

  final Map<String, dynamic>? subscription;
  final int currentUnits;

  @override
  Widget build(BuildContext context) {
    if (subscription == null) return const SizedBox.shrink();

    final sub = subscription!['subscription'];
    final plan = sub is Map ? sub['plan'] : null;
    final planName = plan is Map ? plan['name'] ?? 'Starter' : 'Starter';
    final maxUnits =
        plan is Map ? ((plan['max_units'] as num?)?.toInt() ?? 25) : 25;
    final progress = (currentUnits / maxUnits).clamp(0.0, 1.0);
    final limitReached = currentUnits >= maxUnits;
    final nearLimit = currentUnits >= maxUnits * 0.8;
    final barColor = limitReached
        ? const Color(0xFFEF4444)
        : nearLimit
            ? const Color(0xFFF59E0B)
            : AppTheme.teal;

    return Container(
      margin: const EdgeInsets.only(top: 14, bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: barColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: barColor.withValues(alpha: 0.25)),
      ),
      child: Row(children: [
        Icon(
            limitReached
                ? Icons.warning_amber_rounded
                : Icons.pie_chart_outline_rounded,
            color: barColor,
            size: 20),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('$planName Plan: $currentUnits of $maxUnits units used',
                style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.navy)),
            Text('${(progress * 100).toInt()}%',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: barColor)),
          ]),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: barColor.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ])),
        const SizedBox(width: 12),
        TextButton(
          onPressed: () => PlanUpgradeModal.show(context),
          style: TextButton.styleFrom(foregroundColor: barColor),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Text('Upgrade',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
            SizedBox(width: 4),
            Icon(Icons.arrow_forward_rounded, size: 13),
          ]),
        ),
      ]),
    );
  }
}
