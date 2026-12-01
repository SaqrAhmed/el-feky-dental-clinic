import 'package:sqflite/sqflite.dart';

/// Opens the SQLite database and owns the schema and its migrations.
///
/// To change the schema: bump nothing by hand, just append a function to
/// [_migrations]. `schemaVersion` is the list length, and `onUpgrade` runs
/// every migration newer than the user's current version.
class AppDatabase {
  AppDatabase({required DatabaseFactory factory, required String path})
      : _factory = factory,
        _path = path;

  /// A throw-away database that lives only in memory (used by tests).
  AppDatabase.inMemory(DatabaseFactory factory)
      : this(factory: factory, path: inMemoryDatabasePath);

  final DatabaseFactory _factory;
  final String _path;
  Future<Database>? _db;

  static const defaultTreatments = [
    'كشف ومتابعة',
    'تنظيف أسنان',
    'حشو عصب',
    'استشارة تقويم',
    'خلع أسنان',
  ];

  static final List<Future<void> Function(Database db)> _migrations = [
    _createV1,
  ];

  static int get schemaVersion => _migrations.length;

  Future<Database> get database => _db ??= _open();

  Future<Database> _open() {
    return _factory.openDatabase(
      _path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        singleInstance: false,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) => _runMigrations(db, 0, version),
        onUpgrade: _runMigrations,
      ),
    );
  }

  static Future<void> _runMigrations(
      Database db, int oldVersion, int newVersion) async {
    for (var v = oldVersion; v < newVersion; v++) {
      await _migrations[v](db);
    }
  }

  static Future<void> _createV1(Database db) async {
    await db.execute('''
      CREATE TABLE patients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        color INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE treatments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )''');
    await db.execute('''
      CREATE TABLE appointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patient_id INTEGER NOT NULL
          REFERENCES patients(id) ON DELETE CASCADE,
        treatment_id INTEGER NOT NULL
          REFERENCES treatments(id) ON DELETE RESTRICT,
        start_at INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'scheduled',
        notes TEXT
      )''');
    await db.execute(
        'CREATE INDEX idx_appointments_start ON appointments(start_at)');
    await db.execute(
        'CREATE INDEX idx_appointments_patient ON appointments(patient_id)');
    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patient_id INTEGER NOT NULL
          REFERENCES patients(id) ON DELETE CASCADE,
        amount INTEGER NOT NULL CHECK (amount > 0),
        is_full INTEGER NOT NULL DEFAULT 0,
        paid_at INTEGER NOT NULL,
        note TEXT
      )''');
    await db.execute('CREATE INDEX idx_payments_paid ON payments(paid_at)');
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )''');
    for (final name in defaultTreatments) {
      await db.insert('treatments', {'name': name});
    }
  }

  Future<void> close() async {
    final db = _db;
    _db = null;
    if (db != null) await (await db).close();
  }
}
