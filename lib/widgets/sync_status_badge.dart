import 'package:flutter/material.dart';
import '../models/sync_status.dart';
import '../core/theme/app_theme.dart';

class SyncStatusBadge extends StatelessWidget {
  final SyncStatus status;
  const SyncStatusBadge(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      SyncStatus.synced => ('Synced', pine),
      SyncStatus.pending => ('Pending', const Color(0xff875000)),
      SyncStatus.syncing => ('Syncing', Colors.blue.shade800),
      SyncStatus.failed => ('Failed', Colors.red.shade800)
    };
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: color.withAlpha(22),
            borderRadius: BorderRadius.circular(24)),
        child: Text(label,
            style: TextStyle(
                color: color, fontWeight: FontWeight.w600, fontSize: 13)));
  }
}
