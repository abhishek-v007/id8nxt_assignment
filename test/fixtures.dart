import 'package:field_visit/services/database_service.dart';
import 'package:field_visit/services/connectivity_service.dart';
import 'package:field_visit/models/visit_model.dart';
import 'package:field_visit/models/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStore extends Fake implements DatabaseService {
  final rows = <String, VisitModel>{};
  @override
  Future<void> insert(VisitModel v) async {
    rows[v.id] = v;
  }

  @override
  Future<void> update(String id, Map<String, Object?> fields) async {
    rows[id] = VisitModel.fromMap({...rows[id]!.toMap(), ...fields});
  }

  @override
  Future<List<VisitModel>> queue() async =>
      rows.values.where((v) => v.syncStatus != SyncStatus.synced).toList();
  @override
  Future<List<VisitModel>> today(DateTime now) async => rows.values.where((v) {
        final d = v.createdAt.toLocal();
        return d.year == now.year && d.month == now.month && d.day == now.day;
      }).toList();
}

class Offline extends Fake implements ConnectivityService {
  @override
  Future<bool> check() async => false;
  @override
  Stream<bool> get changes => const Stream.empty();
}
