import 'package:sqflite/sqflite.dart';

import '../models/models.dart';
import '../utils/format.dart';
import 'app_database.dart';

/// Appointment counts for one day. Cancelled appointments are excluded from
/// [total].
class DayCounts {
  const DayCounts({this.total = 0, this.waiting = 0, this.completed = 0});

  final int total;
  final int waiting;
  final int completed;
}

class AppointmentRepository {
  AppointmentRepository(this._appDb);

  final AppDatabase _appDb;

  Future<Database> get _db => _appDb.database;

  static const _detailsSelect = '''
    SELECT a.*, p.name AS patient_name, p.color AS patient_color,
           t.name AS treatment_name
    FROM appointments a
    JOIN patients p ON p.id = a.patient_id
    JOIN treatments t ON t.id = a.treatment_id''';

  Future<Appointment> insert(Appointment appointment) async {
    final db = await _db;
    final id =
        await db.insert('appointments', appointment.toMap()..remove('id'));
    return appointment.copyWith(id: id);
  }

  Future<void> update(Appointment appointment) async {
    final id = appointment.id;
    if (id == null) {
      throw ArgumentError('Cannot update an appointment without id');
    }
    final db = await _db;
    await db.update('appointments', appointment.toMap(),
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateStatus(int id, AppointmentStatus status) async {
    final db = await _db;
    await db.update('appointments', {'status': status.name},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> delete(int id) async {
    final db = await _db;
    await db.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }

  Future<Appointment?> getById(int id) async {
    final db = await _db;
    final rows =
        await db.query('appointments', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Appointment.fromMap(rows.first);
  }

  /// All appointments on the local calendar day of [day], earliest first.
  Future<List<AppointmentDetails>> forDay(DateTime day) async {
    final db = await _db;
    final rows = await db.rawQuery(
      '$_detailsSelect WHERE a.start_at >= ? AND a.start_at < ? '
      'ORDER BY a.start_at, a.id',
      [
        dayStart(day).millisecondsSinceEpoch,
        nextDay(day).millisecondsSinceEpoch,
      ],
    );
    return rows.map(AppointmentDetails.fromMap).toList();
  }

  Future<DayCounts> countsForDay(DateTime day) async {
    final db = await _db;
    final rows = await db.rawQuery(
      'SELECT status, COUNT(*) AS n FROM appointments '
      'WHERE start_at >= ? AND start_at < ? GROUP BY status',
      [
        dayStart(day).millisecondsSinceEpoch,
        nextDay(day).millisecondsSinceEpoch,
      ],
    );
    var total = 0, waiting = 0, completed = 0;
    for (final row in rows) {
      final status = AppointmentStatus.parse(row['status'] as String?);
      final n = row['n'] as int;
      if (status != AppointmentStatus.cancelled) total += n;
      if (status == AppointmentStatus.waiting) waiting = n;
      if (status == AppointmentStatus.completed) completed = n;
    }
    return DayCounts(total: total, waiting: waiting, completed: completed);
  }
}
