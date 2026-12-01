import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app.dart';
import 'data/app_database.dart';
import 'data/clinic_services.dart';
import 'data/demo_seed.dart';

export 'app.dart';

/// Inserts sample patients/appointments/payments into an EMPTY database on
/// first launch. Set to false before real clinic use.
const seedDemoData = true;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final dbPath = p.join(await getDatabasesPath(), 'el_feky_clinic.db');
  final services = ClinicServices(
    database: AppDatabase(factory: databaseFactory, path: dbPath),
  );
  if (seedDemoData) await DemoSeed.seedIfEmpty(services, services.now());

  runApp(ElFekyClinicApp(services: services));
}
