import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/visit_controller.dart';
import 'services/database_service.dart';
import 'services/api_service.dart';
import 'services/connectivity_service.dart';
import 'core/theme/app_theme.dart';
import 'views/visits_screen.dart';

class FieldVisit extends StatelessWidget {
  final DatabaseService db;
  const FieldVisit(this.db, {super.key});
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
      create: (_) =>
          VisitController(db, ConnectivityService(), ApiService())..start(),
      child: MaterialApp(
          title: 'FieldVisit',
          debugShowCheckedModeBanner: false,
          theme: appTheme,
          home: const VisitsScreen()));
}
