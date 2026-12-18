import 'dart:async';
import 'dart:io';
import '../services/shop_photos.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/visit_model.dart';
import '../models/visit_outcome.dart';
import '../models/sync_status.dart';
import '../services/api_service.dart';
import '../services/connectivity_service.dart';
import '../services/database_service.dart';
import '../services/sync_service.dart';

class VisitController extends ChangeNotifier with WidgetsBindingObserver {
  final DatabaseService db;
  final ConnectivityService network;
  late final SyncService sync;
  VisitController(this.db, this.network, ApiService api) {
    sync = SyncService(db, api, changed: refresh, onError: _error);
  }
  List<VisitModel> visits = [];
  int get synced =>
      visits.where((v) => v.syncStatus == SyncStatus.synced).length;
  bool? online;
  bool loading = true, storageError = false;
  bool _active = true, _disposed = false;
  int _reads = 0, _checks = 0;
  StreamSubscription<bool>? _subscription;
  Timer? _midnight;
  void start() {
    WidgetsBinding.instance.addObserver(this);
    _subscription =
        network.changes.listen(_connection, onError: (_) => _connection(null));
    _resume();
  }

  void _connection(bool? value) {
    if (_disposed) return;
    _checks++;
    online = value;
    notifyListeners();
    sync.setEnabled(_active && value != false);
  }

  Future<void> _resume() async {
    _active = true;
    _rollover();
    final ticket = ++_checks;
    bool? value;
    try {
      value = await network.check();
    } catch (_) {
      value = null;
    }
    if (ticket == _checks) _connection(value);
  }

  void _rollover() {
    _midnight?.cancel();
    final now = DateTime.now();
    _midnight = Timer(
        DateTime(now.year, now.month, now.day + 1).difference(now), _rollover);
    refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _resume();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _active = false;
      _midnight?.cancel();
      sync.setEnabled(false);
    }
  }

  void _error() {
    if (_disposed) return;
    storageError = true;
    loading = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_disposed) return;
    final ticket = ++_reads;
    try {
      final rows = await db.today(DateTime.now());
      if (_disposed || ticket != _reads) return;
      visits = rows;
      loading = false;
      storageError = false;
      notifyListeners();
    } catch (_) {
      if (ticket == _reads) _error();
    }
  }

  Future<void> save(String name, VisitOutcome outcome, String note,
      {File? photo}) async {
    if (name.trim().isEmpty) throw ArgumentError('Shop name required');
    final id = const Uuid().v4();
    final photoName = photo == null ? null : '$id.jpg';
    final destination =
        photoName == null ? null : await ShopPhotos.file(photoName);
    try {
      if (destination != null) await photo!.copy(destination.path);
      await db.insert(VisitModel(
          id: id,
          photoName: photoName,
          shopName: name.trim(),
          outcome: outcome,
          note: note.trim(),
          createdAt: DateTime.now()));
    } catch (_) {
      if (destination != null && await destination.exists()) {
        await destination.delete();
      }
      rethrow;
    }
    unawaited(refresh());
    unawaited(sync.run());
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    _midnight?.cancel();
    sync.dispose();
    super.dispose();
  }
}
