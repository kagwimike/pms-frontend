import 'package:flutter/material.dart';

import '../providers/inspection_detail_provider.dart';
import '../dialogs/add_damage_dialog.dart';

class InspectionDamagesTab extends StatelessWidget {
  const InspectionDamagesTab(
      {super.key, required this.provider, required this.isOwner});

  final InspectionDetailProvider provider;
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final damages = provider.inspection?['damages'] is List
        ? List<dynamic>.from(provider.inspection!['damages'] as List)
        : const <dynamic>[];

    return Column(children: [
      if (isOwner)
        Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => AddDamageDialog(
                      catalog: provider.catalog,
                      onSave: provider.addDamage,
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Damage'),
                ))),
      Expanded(
          child: damages.isEmpty
              ? const Center(child: Text('No damage items recorded.'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: damages.length,
                  itemBuilder: (_, index) {
                    final damage =
                        Map<String, dynamic>.from(damages[index] as Map);
                    return Card(
                        child: ListTile(
                      title: Text(damage['item_name']?.toString() ?? 'Damage'),
                      subtitle: Text(damage['description']?.toString() ?? ''),
                      trailing: isOwner
                          ? IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () => provider.deleteDamage(
                                int.tryParse(damage['id'].toString()) ?? 0,
                              ),
                            )
                          : null,
                    ));
                  },
                )),
    ]);
  }
}
