import 'dart:async';

import 'package:field_visit/controllers/visit_controller.dart';
import 'package:field_visit/models/sync_status.dart';
import 'package:field_visit/models/visit_outcome.dart';
import 'package:field_visit/services/api_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

class TestNetwork extends Offline {
  final events = StreamController<bool>.broadcast();
  bool connected = false;

  @override
  Stream<bool> get changes => events.stream;

  @override
  Future<bool> check() async => connected;

  void reconnect() {
    connected = true;
    events.add(true);
  }
}

void main() {
  testWidgets('reconnect drains saved visits and resume drains paused work',
      (tester) async {
    final db = MemoryStore();
    final network = TestNetwork();
    final api = ApiService(latency: Duration.zero);
    final controller = VisitController(db, network, api)..start();
    await tester.pump();
    await controller.save(' Shop ', VisitOutcome.successful, ' note ');
    await tester.pump();
    final saved = controller.visits.single;
    expect(saved.syncStatus, SyncStatus.pending);
    expect(saved.note, 'note');
    expect(api.records, isEmpty);

    network.reconnect();
    await tester.pump();
    expect(api.records.keys, [saved.id]);
    expect(controller.synced, 1);

    controller.didChangeAppLifecycleState(AppLifecycleState.paused);
    await controller.save('Second shop', VisitOutcome.shopClosed, '');
    await tester.pump();
    expect(api.records.length, 1);
    controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    expect(controller.synced, 2);
    expect(api.records.length, 2);
    controller.dispose();
    expect(network.events.hasListener, isFalse);
    unawaited(network.events.close());
  });
}
