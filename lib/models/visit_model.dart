import 'sync_status.dart';
import 'visit_outcome.dart';

class VisitModel {
  final String id, shopName, note;
  final String? photoName;
  final VisitOutcome outcome;
  final DateTime createdAt;
  final SyncStatus syncStatus;
  final int retryCount;
  final DateTime? lastAttemptAt, syncedAt;
  const VisitModel(
      {required this.id,
      required this.shopName,
      required this.outcome,
      required this.createdAt,
      this.photoName,
      this.note = '',
      this.syncStatus = SyncStatus.pending,
      this.retryCount = 0,
      this.lastAttemptAt,
      this.syncedAt});
  Map<String, Object?> toMap() => {
        'id': id,
        'shopName': shopName,
        'note': note,
        'photoName': photoName,
        'outcome': outcome.name,
        'createdAt': stamp(createdAt),
        'syncStatus': syncStatus.name,
        'retryCount': retryCount,
        'lastAttemptAt': lastAttemptAt?.toUtc().toIso8601String(),
        'syncedAt': syncedAt?.toUtc().toIso8601String()
      };
  factory VisitModel.fromMap(Map<String, Object?> row) => VisitModel(
      id: row['id'] as String,
      shopName: row['shopName'] as String,
      photoName: row['photoName'] as String?,
      note: row['note'] as String,
      outcome: VisitOutcome.values.byName(row['outcome'] as String),
      createdAt: DateTime.parse(row['createdAt'] as String),
      syncStatus: SyncStatus.values.byName(row['syncStatus'] as String),
      retryCount: row['retryCount'] as int,
      lastAttemptAt: DateTime.tryParse(row['lastAttemptAt'] as String? ?? ''),
      syncedAt: DateTime.tryParse(row['syncedAt'] as String? ?? ''));
}

// Fixed precision keeps SQLite text comparisons chronological.
String stamp(DateTime date) =>
    DateTime.fromMillisecondsSinceEpoch(date.millisecondsSinceEpoch,
            isUtc: true)
        .toIso8601String();
