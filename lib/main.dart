import 'package:flutter/material.dart';
import 'app.dart';
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    runApp(FieldVisit(await DatabaseService.open()));
  } catch (_) {
    runApp(MaterialApp(
        home: Scaffold(
            body: Center(
                child: FilledButton(
                    onPressed: main,
                    child: const Text('Storage unavailable. Try again'))))));
  }
}
