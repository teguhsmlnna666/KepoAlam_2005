import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/journal_entry.dart';

/// Kontrak penyimpanan jurnal; JournalProvider hanya mengenal kontrak ini.
abstract interface class JournalStore {
  Future<List<JournalEntry>> getAll(String uid);
  Future<void> insert(JournalEntry entry);
  Future<void> updateNote(int id, String note);
  Future<void> delete(int id);
}

/// Penyimpanan jurnal ke database SQLite.
class JournalDatabase implements JournalStore {
  JournalDatabase({DatabaseFactory? factory, this.path})
      : _factory = factory ?? databaseFactorySqflitePlugin;

  static const _table = 'journal';

  static const _version = 1;

  final DatabaseFactory _factory;
  final String? path; // null = file kepoalam.db di folder database aplikasi
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  /// Membuka database.
  Future<Database> _open() async {
    final dbPath =
        path ?? p.join(await _factory.getDatabasesPath(), 'kepoalam.db');
    return _factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(version: _version, onCreate: _onCreate),
    );
  }

  /// Membuat tabel jurnal saat pertama kali.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uid TEXT NOT NULL,
        taxon_id INTEGER NOT NULL,
        common_name TEXT NOT NULL,
        scientific_name TEXT NOT NULL,
        category TEXT NOT NULL,
        photo_url TEXT,
        note TEXT NOT NULL DEFAULT '',
        seen_at INTEGER NOT NULL,
        UNIQUE (uid, taxon_id)
      )
    ''');
  }

  /// Mengambil semua jurnal milik satu pengguna.
  @override
  Future<List<JournalEntry>> getAll(String uid) async {
    final db = await _database;
    final rows = await db.query(
      _table,
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'seen_at DESC',
    );
    return rows.map(JournalEntry.fromMap).toList();
  }

  /// Menyimpan jurnal baru.
  @override
  Future<void> insert(JournalEntry entry) async {
    final db = await _database;
    await db.insert(
      _table,
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  /// Mengubah catatan jurnal.
  @override
  Future<void> updateNote(int id, String note) async {
    final db = await _database;
    await db.update(_table, {'note': note}, where: 'id = ?', whereArgs: [id]);
  }

  /// Menghapus jurnal.
  @override
  Future<void> delete(int id) async {
    final db = await _database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  /// Menutup database.
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}