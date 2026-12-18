import '../models/visit_model.dart';

class ApiService {
  final Duration latency;
  ApiService({this.latency = const Duration(milliseconds: 800)});
  final records = <String, VisitModel>{};
  Future<void> submit(VisitModel visit) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (records.containsKey(visit.id)) return;
    final name = visit.shopName.toLowerCase();
    if (name.startsWith('fail') ||
        (name.startsWith('retry') && visit.retryCount == 0)) {
      throw Exception('Simulated outage');
    }
    records[visit.id] = visit;
  }
}
