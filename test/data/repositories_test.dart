import 'package:el_feky_dental_clinic/data/app_database.dart';
import 'package:el_feky_dental_clinic/data/clinic_services.dart';
import 'package:el_feky_dental_clinic/data/demo_seed.dart';
import 'package:el_feky_dental_clinic/data/settings_repository.dart';
import 'package:el_feky_dental_clinic/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late ClinicServices s;
  final now = DateTime(2026, 11, 21, 8);

  setUp(() {
    s = ClinicServices(
      database: AppDatabase.inMemory(databaseFactoryFfi),
      clock: () => now,
    );
  });

  tearDown(() => s.database.close());

  Future<Patient> addPatient(String name, {String? phone, DateTime? created}) =>
      s.patients.insert(Patient(
        name: name,
        phone: phone,
        colorValue: 0xFF0F5C63,
        createdAt: created ?? now,
      ));

  Future<Treatment> firstTreatment() async =>
      (await s.treatments.getAll()).first;

  group('schema', () {
    test('creates default treatments on first open', () async {
      final names = (await s.treatments.getAll()).map((t) => t.name);
      expect(names, AppDatabase.defaultTreatments);
    });

    test('schemaVersion matches the number of migrations', () {
      expect(AppDatabase.schemaVersion, 1);
    });
  });

  group('PatientRepository', () {
    test('insert assigns an id and getById reads it back', () async {
      final p = await addPatient('سارة علي', phone: '011');
      expect(p.id, isNotNull);
      expect(await s.patients.getById(p.id!), p);
      expect(await s.patients.getById(9999), isNull);
    });

    test('update changes the stored row', () async {
      final p = await addPatient('سارة');
      await s.patients.update(p.copyWith(name: 'سارة علي'));
      expect((await s.patients.getById(p.id!))!.name, 'سارة علي');
    });

    test('update without id throws', () {
      expect(
          () => s.patients
              .update(Patient(name: 'x', colorValue: 1, createdAt: now)),
          throwsArgumentError);
    });

    test('getAll returns newest first and count matches', () async {
      await addPatient('قديم', created: DateTime(2026, 1, 1));
      await addPatient('جديد', created: DateTime(2026, 11, 1));
      expect((await s.patients.getAll()).map((p) => p.name), ['جديد', 'قديم']);
      expect(await s.patients.count(), 2);
    });

    test('search matches name and phone digits, Arabic or Latin', () async {
      await addPatient('سارة علي', phone: '٠١١٢٣٤٥٦٧٨٩');
      await addPatient('أحمد محمود', phone: '01012345678');
      expect((await s.patients.search(query: 'سارة')).single.patient.name,
          'سارة علي');
      expect((await s.patients.search(query: '0112345')).single.patient.name,
          'سارة علي');
      expect((await s.patients.search(query: '٠١٠١٢٣')).single.patient.name,
          'أحمد محمود');
      expect(await s.patients.search(query: 'لا أحد'), isEmpty);
      expect(await s.patients.search(), hasLength(2));
    });

    test('lastVisit is the latest completed appointment only', () async {
      final p = await addPatient('سارة');
      final t = await firstTreatment();
      Future<void> appt(DateTime d, AppointmentStatus st) =>
          s.appointments.insert(Appointment(
              patientId: p.id!, treatmentId: t.id!, startAt: d, status: st));
      await appt(DateTime(2026, 11, 10, 9), AppointmentStatus.completed);
      await appt(DateTime(2026, 11, 18, 9), AppointmentStatus.completed);
      await appt(DateTime(2026, 11, 25, 9), AppointmentStatus.scheduled);
      await appt(DateTime(2026, 11, 19, 9), AppointmentStatus.cancelled);
      final item = (await s.patients.search()).single;
      expect(item.lastVisit, DateTime(2026, 11, 18, 9));
    });

    test('countCreatedBetween uses a half-open range', () async {
      await addPatient('a', created: DateTime(2026, 11, 1));
      await addPatient('b', created: DateTime(2026, 11, 30, 23));
      await addPatient('c', created: DateTime(2026, 12, 1));
      expect(
          await s.patients
              .countCreatedBetween(DateTime(2026, 11), DateTime(2026, 12)),
          2);
    });

    test('deleting a patient removes their appointments and payments',
        () async {
      final p = await addPatient('سارة');
      final t = await firstTreatment();
      await s.appointments.insert(
          Appointment(patientId: p.id!, treatmentId: t.id!, startAt: now));
      await s.payments
          .insert(Payment(patientId: p.id!, amount: 100, paidAt: now));
      await s.patients.delete(p.id!);
      expect(await s.appointments.forDay(now), isEmpty);
      expect(await s.payments.forDay(now), isEmpty);
    });
  });

  group('AppointmentRepository', () {
    test('stores the date and forDay filters by it, sorted by time', () async {
      final p = await addPatient('سارة');
      final t = await firstTreatment();
      Future<void> at(DateTime d) => s.appointments.insert(
          Appointment(patientId: p.id!, treatmentId: t.id!, startAt: d));
      await at(DateTime(2026, 11, 21, 14));
      await at(DateTime(2026, 11, 21, 9));
      await at(DateTime(2026, 11, 22, 9));
      await at(DateTime(2026, 11, 20, 23, 59));
      await at(DateTime(2026, 11, 22, 0, 0));

      final day = await s.appointments.forDay(DateTime(2026, 11, 21, 18));
      expect(day.map((a) => a.appointment.startAt),
          [DateTime(2026, 11, 21, 9), DateTime(2026, 11, 21, 14)]);
      expect(day.first.patientName, 'سارة');
      expect(day.first.treatmentName, t.name);
      expect(await s.appointments.forDay(DateTime(2026, 11, 22)), hasLength(2));
      expect(await s.appointments.forDay(DateTime(2026, 11, 23)), isEmpty);
    });

    test('update, updateStatus and delete', () async {
      final p = await addPatient('سارة');
      final t = await firstTreatment();
      final a = await s.appointments.insert(
          Appointment(patientId: p.id!, treatmentId: t.id!, startAt: now));
      await s.appointments
          .update(a.copyWith(startAt: DateTime(2026, 11, 22, 10)));
      expect((await s.appointments.getById(a.id!))!.startAt,
          DateTime(2026, 11, 22, 10));
      await s.appointments.updateStatus(a.id!, AppointmentStatus.completed);
      expect((await s.appointments.getById(a.id!))!.status,
          AppointmentStatus.completed);
      await s.appointments.delete(a.id!);
      expect(await s.appointments.getById(a.id!), isNull);
    });

    test('countsForDay excludes cancelled and splits by status', () async {
      final p = await addPatient('سارة');
      final t = await firstTreatment();
      Future<void> add(AppointmentStatus st, [DateTime? d]) =>
          s.appointments.insert(Appointment(
              patientId: p.id!,
              treatmentId: t.id!,
              startAt: d ?? now.add(const Duration(hours: 2)),
              status: st));
      await add(AppointmentStatus.scheduled);
      await add(AppointmentStatus.waiting);
      await add(AppointmentStatus.waiting);
      await add(AppointmentStatus.completed);
      await add(AppointmentStatus.cancelled);
      await add(AppointmentStatus.waiting, DateTime(2026, 11, 22, 9));
      final c = await s.appointments.countsForDay(now);
      expect(c.total, 4);
      expect(c.waiting, 2);
      expect(c.completed, 1);
      final none = await s.appointments.countsForDay(DateTime(2027, 1, 1));
      expect(none.total, 0);
    });
  });

  group('PaymentRepository', () {
    test('insert, update, delete', () async {
      final p = await addPatient('سارة');
      final pay = await s.payments
          .insert(Payment(patientId: p.id!, amount: 500, paidAt: now));
      await s.payments.update(pay.copyWith(amount: 700, isFullPayment: true));
      final back = (await s.payments.getById(pay.id!))!;
      expect(back.amount, 700);
      expect(back.isFullPayment, isTrue);
      await s.payments.delete(pay.id!);
      expect(await s.payments.getById(pay.id!), isNull);
    });

    test('rejects zero or negative amounts', () async {
      final p = await addPatient('سارة');
      expect(
          () => s.payments
              .insert(Payment(patientId: p.id!, amount: 0, paidAt: now)),
          throwsArgumentError);
      expect(
          () => s.payments
              .insert(Payment(patientId: p.id!, amount: -5, paidAt: now)),
          throwsArgumentError);
    });

    test('totals for day, month and the last three months', () async {
      final p = await addPatient('سارة');
      Future<void> pay(int amount, DateTime d) => s.payments
          .insert(Payment(patientId: p.id!, amount: amount, paidAt: d));
      await pay(850, DateTime(2026, 11, 21, 9));
      await pay(1000, DateTime(2026, 11, 21, 23, 59));
      await pay(500, DateTime(2026, 11, 20, 23, 59));
      await pay(300, DateTime(2026, 11, 1, 0, 0));
      await pay(18300, DateTime(2026, 10, 15));
      await pay(15950, DateTime(2026, 9, 2));
      await pay(999, DateTime(2026, 8, 31)); // outside the 3-month window

      expect(await s.payments.totalForDay(now), 1850);
      expect(await s.payments.totalForMonth(now), 2650);
      final monthly = await s.payments.monthlyTotals(now);
      expect(monthly.map((m) => m.month),
          [DateTime(2026, 9), DateTime(2026, 10), DateTime(2026, 11)]);
      expect(monthly.map((m) => m.total), [15950, 18300, 2650]);
      expect((await s.payments.forDay(now)).first.patientName, 'سارة');
      expect(await s.payments.forPatient(p.id!), hasLength(7));
    });

    test('monthlyTotals crosses a year boundary', () async {
      final p = await addPatient('سارة');
      await s.payments.insert(Payment(
          patientId: p.id!, amount: 70, paidAt: DateTime(2026, 12, 20)));
      final m = await s.payments.monthlyTotals(DateTime(2027, 1, 5));
      expect(m.map((x) => x.month),
          [DateTime(2026, 11), DateTime(2026, 12), DateTime(2027, 1)]);
      expect(m.map((x) => x.total), [0, 70, 0]);
    });
  });

  group('SettingsRepository', () {
    test('set, get, overwrite and clear', () async {
      const key = SettingsRepository.clinicAddressKey;
      expect(await s.settings.get(key), isNull);
      await s.settings.set(key, ' الجيزة ');
      expect(await s.settings.get(key), 'الجيزة');
      await s.settings.set(key, 'القاهرة');
      expect(await s.settings.get(key), 'القاهرة');
      await s.settings.set(key, '  ');
      expect(await s.settings.get(key), isNull);
    });
  });

  group('ClinicServices', () {
    test('run notifies listeners after the write', () async {
      var notified = 0;
      s.changes.addListener(() => notified++);
      await s.run(() => addPatient('سارة'));
      expect(notified, 1);
    });

    test('loadSummary computes every number from the database', () async {
      await DemoSeed.seedIfEmpty(s, now);
      final summary = await s.loadSummary();
      expect(summary.todayCount, 4);
      expect(summary.waiting, 2);
      expect(summary.completed, 1);
      expect(summary.todayTotal, 1850);
      expect(summary.monthTotal, 12400);
      expect(summary.monthly.map((m) => m.total), [15950, 18300, 12400]);
      expect(summary.newPatientsThisMonth, 4);
    });

    test('demo seed only fills an empty database', () async {
      expect(await DemoSeed.seedIfEmpty(s, now), isTrue);
      expect(await DemoSeed.seedIfEmpty(s, now), isFalse);
      expect(await s.patients.count(), 4);
    });

    test('an empty database gives zeros', () async {
      final summary = await s.loadSummary();
      expect(summary.todayCount, 0);
      expect(summary.todayTotal, 0);
      expect(summary.monthTotal, 0);
    });
  });
}
