import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/visit_model.dart';
import '../models/sync_status.dart';
import 'sync_status_badge.dart';
import 'shop_photo.dart';
import '../services/shop_photos.dart';

class VisitCard extends StatelessWidget {
  final VisitModel visit;
  final VoidCallback? retry;
  const VisitCard(this.visit, {super.key, this.retry});
  @override
  Widget build(BuildContext context) => Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text(visit.shopName,
                      style: Theme.of(context).textTheme.titleMedium)),
              const SizedBox(width: 6),
              SyncStatusBadge(visit.syncStatus)
            ]),
            const SizedBox(height: 6),
            Text(
                '${visit.outcome.label}  ·  ${DateFormat.jm().format(visit.createdAt.toLocal())}',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.blueGrey.shade700)),
            if (visit.photoName case final String name)
              FutureBuilder(
                  future: ShopPhotos.file(name),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Text('Photo unavailable');
                    }
                    return snapshot.hasData
                        ? ShopPhoto(snapshot.requireData)
                        : const SizedBox.shrink();
                  }),
            if (visit.note.isNotEmpty)
              Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(visit.note)),
            if (visit.syncStatus == SyncStatus.failed)
              TextButton.icon(
                  onPressed: retry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'))
          ])));
}
