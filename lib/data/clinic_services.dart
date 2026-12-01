import 'package:flutter/foundation.dart';

import '../models/models.dart';
import 'app_database.dart';
import 'appointment_repository.dart';
import 'patient_repository.dart';
import 'payment_repository.dart';
import 'settings_repository.dart';
import 'treatment_repository.dart';
import '../utils/format.dart';

/// Numbers shown on the dashboard and reports, all read from the database.
class ClinicSummary {
  const ClinicSummary({
    required this.todayCount,
    required this.waiting,
    required this.completed,
    required this.todayTotal,
    required this.monthTotal,
    required this.newPatientsThisMonth,
    required this.monthly,
  });

  final int todayCount;
  final int waiting;
  final int completed;
  final int todayTotal;
  final int monthTotal;
  final int newPatientsThisMonth;

  /// Last three months of collections, oldest first (current month last).
  final List<MonthTotal> monthly;
}

/// Everything the UI needs: repositories, a clock, and a change signal.
///
/// Screens call [run] for every write. It waits for the write and then
/// notifies [changes], so every visible list and total reloads from the
/// database.
class ClinicServices {
  ClinicServices({
    required this.database,
    DateTime Function()? clock,
  })  : now = clock ?? DateTime.now,
        patients = PatientRepository(database),
        appointments = AppointmentRepository(database),
        payments = PaymentRepository(database),
        treatments = TreatmentRepository(database),
        settings = SettingsRepository(database);

  final AppDatabase database;
  final DateTime Function() now;
  final PatientRepository patients;
  final AppointmentRepository appointments;
  final PaymentRepository payments;
  final TreatmentRepository treatments;
  final SettingsRepository settings;

  final _Signal _changes = _Signal();

  /// Fires after every write made through [run].
  Listenable get changes => _changes;

  Future<T> run<T>(Future<T> Function() write) async {
    final result = await write();
    _changes.fire();
    return result;
  }

  Future<ClinicSummary> loadSummary() async {
    final today = now();
    final counts = await appointments.countsForDay(today);
    return ClinicSummary(
      todayCount: counts.total,
      waiting: counts.waiting,
      completed: counts.completed,
      todayTotal: await payments.totalForDay(today),
      monthTotal: await payments.totalForMonth(today),
      newPatientsThisMonth: await patients.countCreatedBetween(
          monthStart(today), nextMonth(today)),
      monthly: await payments.monthlyTotals(today),
    );
  }

  void dispose() => _changes.dispose();
}

class _Signal extends ChangeNotifier {
  void fire() => notifyListeners();
}
