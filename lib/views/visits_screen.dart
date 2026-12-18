import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../controllers/visit_controller.dart';
import '../widgets/connectivity_banner.dart';
import '../widgets/visit_card.dart';
import '../widgets/empty_state.dart';
import '../core/theme/app_theme.dart';
import 'add_visit_screen.dart';

class VisitsScreen extends StatelessWidget {
  const VisitsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.watch<VisitController>();
    final total = c.visits.length, synced = c.synced;
    final type = Theme.of(context).textTheme;
    return Scaffold(
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                              child: ListView.builder(
                                  padding: const EdgeInsets.all(20),
                                  itemCount: 1 + c.visits.length,
                                  itemBuilder: (context, i) {
                                    if (i > 0) {
                                      final v = c.visits[i - 1];
                                      return VisitCard(v,
                                          retry: c.online == false
                                              ? null
                                              : () => c.sync.run(v.id));
                                    }
                                    return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                              DateFormat('EEEE, d MMMM')
                                                  .format(DateTime.now()),
                                              style: type.titleSmall
                                                  ?.copyWith(color: pine)),
                                          Text("Today's visits",
                                              style: type.headlineLarge
                                                  ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold)),
                                          const SizedBox(height: 16),
                                          ConnectivityBanner(c.online),
                                          Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 22),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 22),
                                              decoration: BoxDecoration(
                                                  color: pine,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          22)),
                                              child: Row(children: [
                                                for (final (value, label) in [
                                                  (total, 'Visits'),
                                                  (synced, 'Synced'),
                                                  (total - synced, 'Pending')
                                                ])
                                                  Expanded(
                                                      child: Column(children: [
                                                    Text(
                                                        c.loading
                                                            ? '–'
                                                            : '$value',
                                                        style: type
                                                            .headlineMedium
                                                            ?.copyWith(
                                                                color: Colors
                                                                    .white,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold)),
                                                    Text(label,
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: const TextStyle(
                                                            color: Color(
                                                                0xffceebe2)))
                                                  ]))
                                              ])),
                                          if (c.storageError)
                                            TextButton(
                                                onPressed: c.refresh,
                                                child: const Text(
                                                    'Storage error · Reload visits'))
                                          else if (c.loading)
                                            const LinearProgressIndicator()
                                          else if (total == 0)
                                            const Center(child: EmptyState())
                                          else
                                            Padding(
                                                padding: const EdgeInsets.only(
                                                    bottom: 12),
                                                child: Text('Visit history',
                                                    style: type.titleMedium))
                                        ]);
                                  })),
                          Padding(
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                              child: FilledButton.icon(
                                  onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const AddVisitScreen())),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Log a visit')))
                        ])))));
  }
}
