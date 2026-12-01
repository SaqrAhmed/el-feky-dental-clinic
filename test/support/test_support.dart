import 'package:el_feky_dental_clinic/data/app_database.dart';
import 'package:el_feky_dental_clinic/data/clinic_services.dart';
import 'package:el_feky_dental_clinic/data/demo_seed.dart';
import 'package:el_feky_dental_clinic/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The fixed "today" used by all tests: Saturday 21 November 2026, 08:00.
final fixedNow = DateTime(2026, 11, 21, 8, 0);

/// Fresh in-memory database wrapped in services, optionally with demo data.
Future<ClinicServices> makeServices({bool seed = true}) async {
  sqfliteFfiInit();
  final services = ClinicServices(
    database: AppDatabase.inMemory(databaseFactoryFfiNoIsolate),
    clock: () => fixedNow,
  );
  if (seed) await DemoSeed.seedIfEmpty(services, fixedNow);
  return services;
}

/// Database calls finish on the real event loop, which the fake clock of
/// `testWidgets` does not run. Alternate real waits with frames so queries
/// complete and the UI rebuilds, then let animations finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}

Future<void> pumpApp(WidgetTester tester, ClinicServices services) async {
  await tester.pumpWidget(ElFekyClinicApp(services: services));
  await settle(tester);
}

/// `testWidgets` with a fresh in-memory database (seeded unless [seed] is
/// false). Created inside the test body so its futures run in the test zone.
void testApp(
  String description,
  Future<void> Function(WidgetTester tester, ClinicServices services) body, {
  bool seed = true,
}) {
  testWidgets(description, (tester) async {
    final services = await makeServices(seed: seed);
    await body(tester, services);
    await tester.runAsync(services.database.close);
  });
}
