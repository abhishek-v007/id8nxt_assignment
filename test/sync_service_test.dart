import 'package:field_visit/services/api_service.dart';
import 'package:field_visit/services/sync_service.dart';
import 'package:field_visit/models/visit_model.dart';
import 'package:field_visit/models/visit_outcome.dart';
import 'package:field_visit/models/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'fixtures.dart';

class CountingApi extends ApiService {
  CountingApi() : super(latency: Duration.zero);
  int calls = 0;
  @override
  Future<void> submit(VisitModel v) {
    calls++;
    return super.submit(v);
  }
}

void main() {
  late MemoryStore db;
  late CountingApi api;
  late SyncService sync;
  late DateTime now;
  VisitModel visit(String shop) => VisitModel(
      id: 'key',
      shopName: shop,
      outcome: VisitOutcome.shopClosed,
      createdAt: DateTime.utc(2020));
  setUp(() {
    db = MemoryStore();
    api = CountingApi();
    now = DateTime.utc(2026);
    sync = SyncService(db, api,
        now: () => now, changed: () {}, onError: () => fail('storage error'));
  });
  tearDown(() => sync.dispose());
  testWidgets('syncs old rows once despite overlapping triggers',
      (tester) async {
    await db.insert(visit('Store'));
    expect(await db.today(now), isEmpty);
    sync.setEnabled(true);
    await sync.run();
    await tester.pump();
    expect(api.calls, 1);
    expect(db.rows['key']!.syncStatus, SyncStatus.synced);
    expect(db.rows['key']!.syncedAt, now);
    await api.submit(visit('Store'));
    expect(api.records.length, 1);
  });
  testWidgets('failed visit survives and retries when due', (tester) async {
    await db.insert(visit('Retry shop'));
    sync.setEnabled(true);
    await tester.pump();
    expect(db.rows['key']!.syncStatus, SyncStatus.failed);
    expect(db.rows['key']!.retryCount, 1);
    await sync.run();
    expect(api.calls, 1);
    now = now.add(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    expect(api.calls, 2);
    expect(db.rows['key']!.syncStatus, SyncStatus.synced);
  });
  testWidgets('manual retry bypasses delay and retains repeated failures',
      (tester) async {
    await db.insert(visit('Fail shop'));
    sync.setEnabled(true);
    await tester.pump();
    await sync.run('key');
    expect(db.rows['key']!.retryCount, 2);
    expect(db.rows['key']!.syncStatus, SyncStatus.failed);
    sync.dispose();
  });
  test('retry delay caps at 30 seconds', () {
    expect([for (int i = 1; i <= 6; i++) backoff(i).inSeconds],
        [2, 4, 8, 16, 30, 30]);
  });
}
