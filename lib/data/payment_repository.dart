import 'package:sqflite/sqflite.dart';

import '../models/models.dart';
import '../utils/format.dart';
import 'app_database.dart';

class PaymentRepository {
  PaymentRepository(this._appDb);

  final AppDatabase _appDb;

  Future<Database> get _db => _appDb.database;

  Future<Payment> insert(Payment payment) async {
    if (payment.amount <= 0) {
      throw ArgumentError.value(payment.amount, 'amount', 'must be positive');
    }
    final db = await _db;
    final id = await db.insert('payments', payment.toMap()..remove('id'));
    return payment.copyWith(id: id);
  }

  Future<void> update(Payment payment) async {
    final id = payment.id;
    if (id == null) throw ArgumentError('Cannot update a payment without id');
    if (payment.amount <= 0) {
      throw ArgumentError.value(payment.amount, 'amount', 'must be positive');
    }
    final db = await _db;
    await db
        .update('payments', payment.toMap(), where: 'id = ?', whereArgs: [id]);
  }

  Future<void> delete(int id) async {
    final db = await _db;
    await db.delete('payments', where: 'id = ?', whereArgs: [id]);
  }

  Future<Payment?> getById(int id) async {
    final db = await _db;
    final rows = await db.query('payments', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Payment.fromMap(rows.first);
  }

  /// Payments on the local calendar day of [day], newest first.
  Future<List<PaymentDetails>> forDay(DateTime day) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT pay.*, p.name AS patient_name
      FROM payments pay JOIN patients p ON p.id = pay.patient_id
      WHERE pay.paid_at >= ? AND pay.paid_at < ?
      ORDER BY pay.paid_at DESC, pay.id DESC''', [
      dayStart(day).millisecondsSinceEpoch,
      nextDay(day).millisecondsSinceEpoch,
    ]);
    return rows.map(PaymentDetails.fromMap).toList();
  }

  Future<List<PaymentDetails>> forPatient(int patientId) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT pay.*, p.name AS patient_name
      FROM payments pay JOIN patients p ON p.id = pay.patient_id
      WHERE pay.patient_id = ?
      ORDER BY pay.paid_at DESC, pay.id DESC''', [patientId]);
    return rows.map(PaymentDetails.fromMap).toList();
  }

  /// Sum of payments in `[from, to)`.
  Future<int> totalBetween(DateTime from, DateTime to) async {
    final db = await _db;
    return Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COALESCE(SUM(amount), 0) FROM payments '
          'WHERE paid_at >= ? AND paid_at < ?',
          [from.millisecondsSinceEpoch, to.millisecondsSinceEpoch],
        )) ??
        0;
  }

  Future<int> totalForDay(DateTime day) =>
      totalBetween(dayStart(day), nextDay(day));

  Future<int> totalForMonth(DateTime day) =>
      totalBetween(monthStart(day), nextMonth(day));

  /// Totals for the [count] months ending with the month of [endMonth],
  /// oldest first.
  Future<List<MonthTotal>> monthlyTotals(DateTime endMonth,
      {int count = 3}) async {
    final result = <MonthTotal>[];
    for (var i = count - 1; i >= 0; i--) {
      final month = DateTime(endMonth.year, endMonth.month - i);
      result
          .add(MonthTotal(month, await totalBetween(month, nextMonth(month))));
    }
    return result;
  }
}
