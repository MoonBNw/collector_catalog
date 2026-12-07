import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final databasesPath = await getDatabasesPath();
    final path = p.join(databasesPath, 'collector_catalog.db');
    _database = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL COLLATE NOCASE UNIQUE,
            is_default INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            condition TEXT NOT NULL,
            price_kopecks INTEGER NOT NULL CHECK(price_kopecks >= 0),
            category_id INTEGER NOT NULL,
            purchase_date TEXT,
            image_path TEXT,
            notes TEXT NOT NULL DEFAULT '',
            FOREIGN KEY(category_id) REFERENCES categories(id) ON DELETE RESTRICT
          )
        ''');
        final batch = db.batch();
        for (final name in ['Монеты', 'Марки', 'Карточки', 'Фигурки', 'Модели', 'Другое']) {
          batch.insert('categories', {'name': name, 'is_default': 1});
        }
        await batch.commit(noResult: true);
      },
    );
    return _database!;
  }
}
