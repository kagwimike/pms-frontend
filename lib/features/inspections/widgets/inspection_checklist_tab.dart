import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/inspection_detail_provider.dart';

class InspectionChecklistTab extends StatelessWidget {
  const InspectionChecklistTab(
      {super.key, required this.provider, required this.isOwner});

  final InspectionDetailProvider provider;
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final checklist = provider.checklist;
    if (checklist.isEmpty) {
      return const Center(child: Text('No checklist sections available.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: checklist.length,
      itemBuilder: (_, sectionIndex) {
        final section =
            Map<String, dynamic>.from(checklist[sectionIndex] as Map);
        final items = List<dynamic>.from(section['items'] as List? ?? const []);
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(section['category']?.toString() ?? 'Section',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    ...List.generate(items.length, (itemIndex) {
                      final item =
                          Map<String, dynamic>.from(items[itemIndex] as Map);
                      final condition =
                          item['condition']?.toString().toUpperCase() ?? 'GOOD';
                      return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(children: [
                            Expanded(
                                child: Text(item['name']?.toString() ?? 'Item',
                                    style: GoogleFonts.dmSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600))),
                            const SizedBox(width: 8),
                            Wrap(
                                spacing: 4,
                                children: [
                                  'GOOD',
                                  'FAIR',
                                  'POOR',
                                  'BROKEN',
                                  'MISSING'
                                ]
                                    .map((value) => ChoiceChip(
                                          label: Text(value,
                                              style: const TextStyle(
                                                  fontSize: 10)),
                                          selected: condition == value,
                                          onSelected: isOwner
                                              ? (_) => _update(sectionIndex,
                                                  itemIndex, value)
                                              : null,
                                        ))
                                    .toList()),
                          ]));
                    }),
                  ])),
        );
      },
    );
  }

  Future<void> _update(
      int sectionIndex, int itemIndex, String condition) async {
    final checklist = List<dynamic>.from(provider.checklist);
    final section = Map<String, dynamic>.from(checklist[sectionIndex] as Map);
    final items = List<dynamic>.from(section['items'] as List? ?? const []);
    final item = Map<String, dynamic>.from(items[itemIndex] as Map);
    item['condition'] = condition;
    items[itemIndex] = item;
    section['items'] = items;
    checklist[sectionIndex] = section;
    await provider.updateChecklist(checklist);
  }
}
