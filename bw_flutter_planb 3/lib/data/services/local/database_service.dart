// ─────────────────────────────────────────────────────────────────
// DatabaseService — SQLite via sqflite
// Per Flutter guide: "Persist data with SQLite"
// Handles all local storage. Called ONLY by repositories.
// UI never touches this directly.
// ─────────────────────────────────────────────────────────────────
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:logger/logger.dart';

class DatabaseService {
  static const _dbName = 'business_world.db';
  static const _dbVersion = 1;
  static final _log = Logger();

  Database? _db;

  Future<Database> get db async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    _log.i('Opening DB at $path');
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute("""
      CREATE TABLE businesses (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type_key TEXT NOT NULL,
        level INTEGER DEFAULT 1,
        cash REAL DEFAULT 0,
        reputation INTEGER DEFAULT 40,
        customers_today INTEGER DEFAULT 0,
        revenue_today REAL DEFAULT 0,
        earned_total REAL DEFAULT 0,
        week_revenue TEXT DEFAULT '0,0,0,0,0,0,0',
        xp INTEGER DEFAULT 0,
        day_number INTEGER DEFAULT 1,
        current_block TEXT DEFAULT 'morning',
        created_at TEXT NOT NULL
      )
    """);

    await db.execute("""
      CREATE TABLE event_queue (
        id TEXT PRIMARY KEY,
        business_id TEXT NOT NULL,
        title TEXT NOT NULL,
        situation TEXT NOT NULL,
        detail TEXT NOT NULL,
        urgency TEXT NOT NULL,
        category TEXT NOT NULL,
        choices TEXT NOT NULL,
        outcomes TEXT NOT NULL,
        blocks_ignored INTEGER DEFAULT 0,
        queued_at TEXT NOT NULL,
        FOREIGN KEY (business_id) REFERENCES businesses(id)
      )
    """);

    await db.execute("""
      CREATE TABLE journal_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        business_id TEXT NOT NULL,
        day_number INTEGER NOT NULL,
        title TEXT NOT NULL,
        choice_made TEXT NOT NULL,
        cash_impact REAL NOT NULL,
        rep_impact INTEGER NOT NULL,
        xp_earned INTEGER NOT NULL,
        lesson TEXT NOT NULL,
        why TEXT,
        alternative TEXT,
        category TEXT NOT NULL,
        event_category TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (business_id) REFERENCES businesses(id)
      )
    """);

    await db.execute("""
      CREATE TABLE inventory_items (
        id TEXT PRIMARY KEY,
        business_id TEXT NOT NULL,
        name TEXT NOT NULL,
        stock INTEGER NOT NULL,
        capacity INTEGER NOT NULL,
        daily_usage INTEGER NOT NULL,
        color_hex TEXT NOT NULL,
        supplier_id TEXT NOT NULL,
        FOREIGN KEY (business_id) REFERENCES businesses(id)
      )
    """);

    await db.execute("""
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        business_id TEXT NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (business_id) REFERENCES businesses(id)
      )
    """);

    _log.i('Database schema created');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    _log.w('DB upgrade from v$oldVersion to v$newVersion');
    // Future migrations go here
  }

  // Generic helpers used by repositories
  Future<int> insert(String table, Map<String, dynamic> row) async =>
      (await db).insert(table, row, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<int> update(String table, Map<String, dynamic> row, String where, List args) async =>
      (await db).update(table, row, where: where, whereArgs: args);

  Future<int> delete(String table, String where, List args) async =>
      (await db).delete(table, where: where, whereArgs: args);

  Future<List<Map<String, dynamic>>> query(String table, {
    String? where, List? whereArgs, String? orderBy, int? limit,
  }) async => (await db).query(table, where: where, whereArgs: whereArgs,
    orderBy: orderBy, limit: limit);

  Future<List<Map<String, dynamic>>> rawQuery(String sql, [List? args]) async =>
      (await db).rawQuery(sql, args);

  Future<void> close() async => (await db).close();
}