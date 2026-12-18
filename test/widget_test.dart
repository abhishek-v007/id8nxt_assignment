import 'package:field_visit/controllers/visit_controller.dart';
import 'package:field_visit/services/api_service.dart';
import 'package:field_visit/views/visits_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'fixtures.dart';

void main() {
  testWidgets(
      'validates required inputs and shows a locally saved offline visit',
      (tester) async {
    final db = MemoryStore();
    final api = ApiService(latency: Duration.zero);
    await tester.pumpWidget(ChangeNotifierProvider(
        create: (_) => VisitController(db, Offline(), api)..start(),
        child: const MaterialApp(home: VisitsScreen())));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log a visit'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save visit'));
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();
    expect(find.text('Select an outcome'), findsOneWidget);
    expect(db.rows, isEmpty);
    await tester.enterText(find.byType(TextFormField).first, '  Oak Market ');
    await tester.tap(find.text('Visit outcome *'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shop closed').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save visit'));
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();
    expect(find.text('Oak Market'), findsOneWidget);
    expect(db.rows.length, 1);
    expect(api.records, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });
}
