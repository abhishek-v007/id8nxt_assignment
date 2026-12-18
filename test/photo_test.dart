import 'package:field_visit/models/visit_model.dart';
import 'package:field_visit/models/visit_outcome.dart';
import 'package:flutter_test/flutter_test.dart';
import 'fixtures.dart';

void main() {
  final visit = VisitModel(
      id: 'abc',
      shopName: 'Oak',
      outcome: VisitOutcome.values.first,
      createdAt: DateTime.now(),
      photoName: 'abc.jpg');
  test('older visit rows load without a photo', () {
    expect(VisitModel.fromMap(visit.toMap()..remove('photoName')).photoName,
        isNull);
  });
  test('photo reference survives retry and sync status updates', () async {
    final db = MemoryStore();
    await db.insert(visit);
    for (final status in ['failed', 'syncing', 'synced']) {
      await db.update(visit.id, {'syncStatus': status});
      expect(db.rows[visit.id]!.photoName, 'abc.jpg');
    }
  });
}
