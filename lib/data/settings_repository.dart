import 'package:sqflite/sqflite.dart';

import 'app_database.dart';

/// Small key/value store for clinic settings.
class SettingsRepository {
  SettingsRepository(this._appDb);

  final AppDatabase _appDb;

  static const clinicAddressKey = 'clinic_address';

  Future<String?> get(String key) async {
    final db = await _appDb.database;
    final rows = await db.query('settings', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  /// Saves [value]; an empty value removes the key.
  Future<void> set(String key, String value) async {
    final db = await _appDb.database;
    if (value.trim().isEmpty) {
      await db.delete('settings', where: 'key = ?', whereArgs: [key]);
      return;
    }
    await db.insert('settings', {'key': key, 'value': value.trim()},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
