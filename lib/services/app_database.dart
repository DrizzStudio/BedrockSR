import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/run_entry.dart';
import '../models/seed_entry.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    _database = await openDatabase(
      p.join(dbPath, 'bedrocksr.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE seeds (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            seed TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE runs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            duration_ms INTEGER NOT NULL,
            seed TEXT NOT NULL,
            completed_at TEXT NOT NULL,
            splits TEXT NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }

  Future<int> insertSeed(SeedEntry entry) async {
    final db = await database;
    return db.insert('seeds', entry.toMap());
  }

  Future<List<SeedEntry>> getSeeds() async {
    final db = await database;
    final rows = await db.query('seeds', orderBy: 'created_at DESC');
    return rows.map(SeedEntry.fromMap).toList();
  }

  Future<int> deleteSeed(int id) async {
    final db = await database;
    return db.delete('seeds', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertRun(RunEntry entry) async {
    final db = await database;
    return db.insert('runs', entry.toMap());
  }

  Future<List<RunEntry>> getRuns() async {
    final db = await database;
    final rows = await db.query('runs', orderBy: 'duration_ms ASC');
    return rows.map(RunEntry.fromMap).toList();
  }

  Future<RunEntry?> getPersonalBest() async {
    final db = await database;
    final rows = await db.query(
      'runs',
      orderBy: 'duration_ms ASC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return RunEntry.fromMap(rows.first);
  }
}
