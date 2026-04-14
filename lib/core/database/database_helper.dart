import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'subtrack.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // --- جدول التطبيقات ---
    await db.execute('''
      CREATE TABLE apps (
        id                   INTEGER PRIMARY KEY AUTOINCREMENT,
        name                 TEXT    NOT NULL,
        package_name         TEXT    NOT NULL UNIQUE,
        icon_path            TEXT,
        subscription_possible INTEGER DEFAULT 0
      )
    ''');

    // --- جدول الاستخدام ---
    await db.execute('''
      CREATE TABLE usage (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        app_id     INTEGER NOT NULL REFERENCES apps(id),
        last_used  INTEGER NOT NULL,
        total_time INTEGER DEFAULT 0,
        opens      INTEGER DEFAULT 0,
        updated_at INTEGER NOT NULL
      )
    ''');

    // --- جدول الاشتراكات ---
    await db.execute('''
      CREATE TABLE subscriptions (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        name         TEXT    NOT NULL,
        package_name TEXT,
        price        REAL    NOT NULL DEFAULT 0,
        currency     TEXT    NOT NULL DEFAULT 'USD',
        renewal_date INTEGER,
        type         TEXT    CHECK(type IN ('monthly','yearly','weekly')),
        is_manual    INTEGER DEFAULT 0,
        is_active    INTEGER DEFAULT 1,
        created_at   INTEGER NOT NULL
      )
    ''');

    // --- Indexes ---
    await db.execute('CREATE INDEX idx_usage_app ON usage(app_id)');
    await db.execute('CREATE INDEX idx_sub_pkg ON subscriptions(package_name)');
  }
}
