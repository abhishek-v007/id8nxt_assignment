import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class ConnectivityBanner extends StatelessWidget {
  final bool? online;
  const ConnectivityBanner(this.online, {super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(online == false ? Icons.cloud_off_outlined : Icons.cloud_outlined,
            size: 19, color: online == false ? Colors.brown : pine),
        const SizedBox(width: 8),
        Expanded(
            child: Text(switch (online) {
          true => 'Online · Auto-sync on',
          false => 'Offline · Visits saved locally',
          null => 'Network unknown · Visits saved locally'
        }))
      ]);
}
