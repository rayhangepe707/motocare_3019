import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/bengkel_model.dart';

class DatabaseHelper {
  static const String _databaseName = 'motocare_3019.db';
  static const int _databaseVersion = 1;
  static const String tableFavorit = 'favorit_bengkel';

  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = path.join(dbPath, _databaseName);

    return openDatabase(
      fullPath,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableFavorit (
            id TEXT PRIMARY KEY,
            nama TEXT NOT NULL,
            kategori TEXT NOT NULL,
            alamat TEXT NOT NULL,
            jam_buka TEXT NOT NULL,
            rating REAL NOT NULL,
            estimasi_harga TEXT NOT NULL,
            image_url TEXT NOT NULL,
            layanan TEXT NOT NULL,
            deskripsi TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> insertFavorit(Bengkel bengkel) async {
    final db = await database;
    await db.insert(
      tableFavorit,
      bengkel.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Bengkel>> getAllFavorit() async {
    final db = await database;
    final maps = await db.query(tableFavorit, orderBy: 'nama ASC');
    return maps.map((map) => Bengkel.fromMap(map)).toList();
  }

  Future<void> deleteFavorit(String id) async {
    final db = await database;
    await db.delete(
      tableFavorit,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
