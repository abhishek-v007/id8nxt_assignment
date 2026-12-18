import 'dart:async';
import '../models/sync_status.dart';
import '../models/visit_model.dart';
import 'api_service.dart';
import 'database_service.dart';

Duration backoff(int failures) =>
    Duration(seconds: failures >= 5 ? 30 : 1 << failures);

class SyncService {
  final DatabaseService db;
  final ApiService api;
  final DateTime Function() now;
  final void Function() changed, onError;
  SyncService(this.db, this.api,
      {required this.changed, required this.onError, this.now = DateTime.now});
  Timer? _timer;
  bool _enabled = false, _busy = false, _again = false;
  final _manual = <String>{};
  void setEnabled(bool value) {
    _enabled = value;
    _timer?.cancel();
    if (value) unawaited(run());
  }

  Future<void> run([String? retryId]) async {
    if (!_enabled) return;
    if (retryId != null) _manual.add(retryId);
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    _timer?.cancel();
    try {
      do {
        _again = false;
        final manual = Set.of(_manual);
        _manual.clear();
        DateTime? next;
        for (final visit in await db.queue()) {
          if (!_enabled) return;
          if (visit.syncStatus == SyncStatus.failed &&
              !manual.contains(visit.id)) {
            final due = visit.lastAttemptAt!.add(backoff(visit.retryCount));
            if (due.isAfter(now())) {
              if (next == null || due.isBefore(next)) next = due;
              continue;
            }
          }
          final due = await _send(visit);
          if (due != null && (next == null || due.isBefore(next))) next = due;
        }
        if (!_again && _enabled && next != null) {
          _timer = Timer(next.difference(now()), run);
        }
      } while (_again && _enabled);
    } catch (_) {
      if (_enabled) {
        onError();
        _timer = Timer(const Duration(seconds: 5), run);
      }
    } finally {
      _busy = false;
    }
  }

  Future<DateTime?> _send(VisitModel v) async {
    await db
        .update(v.id, {'syncStatus': 'syncing', 'lastAttemptAt': stamp(now())});
    changed();
    try {
      await api.submit(v).timeout(const Duration(seconds: 15));
    } catch (_) {
      final count = v.retryCount + 1;
      final failedAt = now();
      await db.update(v.id, {
        'syncStatus': 'failed',
        'retryCount': count,
        'lastAttemptAt': stamp(failedAt)
      });
      changed();
      return failedAt.add(backoff(count));
    }
    await db.update(v.id, {'syncStatus': 'synced', 'syncedAt': stamp(now())});
    changed();
    return null;
  }

  void dispose() => setEnabled(false);
}
