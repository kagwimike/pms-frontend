import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../models/lease_record.dart';

class ChangeLeaseStatusDialog {
  static Future<String?> show(BuildContext context, LeaseRecord lease) {
    const statuses = ['PENDING', 'ACTIVE', 'TERMINATED', 'RENEWED'];
    return showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Change Lease Status'),
        children: statuses
            .map((status) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, status),
                  child: Row(children: [
                    Icon(
                      lease.status == status
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color:
                          lease.status == status ? AppTheme.teal : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(status,
                        style: TextStyle(
                          fontWeight: lease.status == status
                              ? FontWeight.bold
                              : FontWeight.normal,
                        )),
                  ]),
                ))
            .toList(),
      ),
    );
  }
}
