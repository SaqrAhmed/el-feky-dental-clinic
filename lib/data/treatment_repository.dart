import 'package:sqflite/sqflite.dart';

import '../models/models.dart';
import 'app_database.dart';

class TreatmentRepository {
  TreatmentRepository(this._appDb);

  final AppDatabase _appDb;

  Future<List<Treatment>> getAll() async {
    final db = await _appDb.database;
    final rows = await db.query('treatments', orderBy: 'id');
    return rows.map(Treatment.fromMap).toList();
  }

  Future<Treatment?> getById(int id) async {
    final db = await _appDb.database;
    final rows = await db.query('treatments', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Treatment.fromMap(rows.first);
  }

  /// Returns the existing treatment with this name, or creates it.
  Future<Treatment> ensure(String name) async {
    final db = await _appDb.database;
    await db.insert('treatments', {'name': name},
        conflictAlgorithm: ConflictAlgorithm.ignore);
    final rows =
        await db.query('treatments', where: 'name = ?', whereArgs: [name]);
    return Treatment.fromMap(rows.first);
  }
}
