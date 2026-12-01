import 'package:sqflite/sqflite.dart';

import '../models/models.dart';
import '../utils/format.dart';
import 'app_database.dart';

class PatientRepository {
  PatientRepository(this._appDb);

  final AppDatabase _appDb;

  Future<Database> get _db => _appDb.database;

  Future<Patient> insert(Patient patient) async {
    final db = await _db;
    final id = await db.insert('patients', patient.toMap()..remove('id'));
    return patient.copyWith(id: id);
  }

  Future<void> update(Patient patient) async {
    final id = patient.id;
    if (id == null) throw ArgumentError('Cannot update a patient without id');
    final db = await _db;
    await db
        .update('patients', patient.toMap(), where: 'id = ?', whereArgs: [id]);
  }

  /// Deletes the patient and, by cascade, their appointments and payments.
  Future<void> delete(int id) async {
    final db = await _db;
    await db.delete('patients', where: 'id = ?', whereArgs: [id]);
  }

  Future<Patient?> getById(int id) async {
    final db = await _db;
    final rows = await db.query('patients', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Patient.fromMap(rows.first);
  }

  Future<List<Patient>> getAll() async {
    final db = await _db;
    final rows =
        await db.query('patients', orderBy: 'created_at DESC, id DESC');
    return rows.map(Patient.fromMap).toList();
  }

  Future<int> count() async {
    final db = await _db;
    return Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM patients')) ??
        0;
  }

  /// Patients created in `[from, to)`.
  Future<int> countCreatedBetween(DateTime from, DateTime to) async {
    final db = await _db;
    return Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM patients WHERE created_at >= ? AND created_at < ?',
          [from.millisecondsSinceEpoch, to.millisecondsSinceEpoch],
        )) ??
        0;
  }

  /// Newest patients first, each with the date of their last completed visit.
  ///
  /// [query] matches on the name (case-insensitive) or on the digits of the
  /// phone number. Arabic-Indic digits are treated like Latin digits.
  Future<List<PatientListItem>> search({String query = ''}) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT p.*, (
        SELECT MAX(a.start_at) FROM appointments a
        WHERE a.patient_id = p.id AND a.status = 'completed'
      ) AS last_visit
      FROM patients p
      ORDER BY p.created_at DESC, p.id DESC''');
    final items = rows.map((row) {
      final last = row['last_visit'] as int?;
      return PatientListItem(
        Patient.fromMap(row),
        last == null ? null : DateTime.fromMillisecondsSinceEpoch(last),
      );
    });

    final q = query.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    if (q.isEmpty) return items.toList();
    final qDigits = latinDigits(q).replaceAll(RegExp(r'\D'), '');
    return items.where((item) {
      final name =
          item.patient.name.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
      if (name.contains(q)) return true;
      final phone =
          latinDigits(item.patient.phone ?? '').replaceAll(RegExp(r'\D'), '');
      return qDigits.isNotEmpty && phone.contains(qDigits);
    }).toList();
  }
}
