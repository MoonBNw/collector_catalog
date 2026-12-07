
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../lib/data/repositories/category_repository_impl.dart';
import '../../lib/domain/models/category.dart';

void main() {
  late Database database;
  late CategoryRepositoryImpl repository;
  late int defaultCategoryId;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    database = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        singleInstance: false,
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
              FOREIGN KEY(category_id)
                REFERENCES categories(id) ON DELETE RESTRICT
            )
          ''');
        },
      ),
    );

    defaultCategoryId = await database.insert('categories', {
      'name': 'Монеты',
      'is_default': 1,
    });

    repository = CategoryRepositoryImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('Получение списка категорий', () async {
    await repository.insert(
      const CollectionCategory(name: 'Марки'),
    );

    final categories = await repository.getAll();

    expect(categories.length, 2);
    expect(categories.first.name, 'Марки');
    expect(categories.last.name, 'Монеты');
  });

  test('Добавление пользовательской категории', () async {
    final id = await repository.insert(
      const CollectionCategory(name: '  Фигурки  '),
    );

    final categories = await repository.getAll();

    expect(id, greaterThan(0));
    expect(categories.length, 2);
    expect(categories.last.name, 'Фигурки');
    expect(categories.last.isDefault, false);
  });

  test('Подсчёт предметов в категории', () async {
    await database.insert('items', {
      'name': 'Монета 1',
      'condition': 'Отличное',
      'price_kopecks': 10000,
      'category_id': defaultCategoryId,
      'notes': '',
    });

    await database.insert('items', {
      'name': 'Монета 2',
      'condition': 'Хорошее',
      'price_kopecks': 20000,
      'category_id': defaultCategoryId,
      'notes': '',
    });

    final count = await repository.itemCount(defaultCategoryId);

    expect(count, 2);
  });

  test('Запрет удаления стандартной категории', () async {
    expect(
      () => repository.delete(defaultCategoryId),
      throwsA(isA<StateError>()),
    );
  });

  test('Запрет удаления категории с предметами', () async {
    final categoryId = await repository.insert(
      const CollectionCategory(name: 'Фигурки'),
    );

    await database.insert('items', {
      'name': 'Коллекционная фигурка',
      'condition': 'Отличное',
      'price_kopecks': 50000,
      'category_id': categoryId,
      'notes': '',
    });

    expect(
      () => repository.delete(categoryId),
      throwsA(isA<StateError>()),
    );
  });
}
