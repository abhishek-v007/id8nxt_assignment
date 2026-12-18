import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(children: [
        const CircleAvatar(
            radius: 36,
            backgroundColor: Color(0xffddf1e8),
            child: Icon(Icons.storefront_outlined, size: 34, color: pine)),
        const SizedBox(height: 16),
        Text('No visits yet', style: Theme.of(context).textTheme.titleLarge),
        const Text('Log your first shop visit below.')
      ]));
}
