import 'package:sqflite/sqflite.dart';
import '../models/visit_model.dart';

class DatabaseService {
  final Database db;
  DatabaseService(this.db);
  static Future<DatabaseService> open() async {
    final db = await openDatabase('field_visit.db',
        version: 2,
        onUpgrade: (db, oldVersion, _) async {
          if (oldVersion < 2) {
            await db.execute('ALTER TABLE visits ADD COLUMN photoName TEXT');
          }
        },
        onCreate: (db, _) => db.execute('''
CREATE TABLE visits (
 id TEXT PRIMARY KEY NOT NULL, shopName TEXT NOT NULL, outcome TEXT NOT NULL,
 note TEXT NOT NULL, createdAt TEXT NOT NULL, syncStatus TEXT NOT NULL,
 retryCount INTEGER NOT NULL, lastAttemptAt TEXT, syncedAt TEXT, photoName TEXT
)'''));
    await db.update('visits', {'syncStatus': 'pending'},
        where: "syncStatus = 'syncing'");
    return DatabaseService(db);
  }

  Future<void> insert(VisitModel v) async {
    await db.insert('visits', v.toMap());
  }

  Future<void> update(String id, Map<String, Object?> fields) async {
    if (await db.update('visits', fields, where: 'id = ?', whereArgs: [id]) !=
        1) {
      throw StateError('Missing visit');
    }
  }

  Future<List<VisitModel>> today(DateTime now) async {
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + 1);
    return (await db.query('visits',
            where: 'createdAt >= ? AND createdAt < ?',
            whereArgs: [stamp(start), stamp(end)],
            orderBy: 'createdAt DESC, rowid DESC'))
        .map(VisitModel.fromMap)
        .toList();
  }

  Future<List<VisitModel>> queue() async => (await db.query('visits',
          where: "syncStatus != 'synced'", orderBy: 'createdAt'))
      .map(VisitModel.fromMap)
      .toList();
}
