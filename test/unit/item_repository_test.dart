
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../lib/data/repositories/item_repository_impl.dart';
import '../../lib/domain/models/collection_item.dart';

void main() {
  late Database database;
  late ItemRepositoryImpl repository;
  late int categoryId;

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

    categoryId = await database.insert('categories', {
      'name': 'Монеты',
      'is_default': 1,
    });

    repository = ItemRepositoryImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  CollectionItem createItem({
    String name = 'Старинная монета',
    int price = 15000,
  }) {
    return CollectionItem(
      name: name,
      condition: 'Отличное',
      priceKopecks: price,
      categoryId: categoryId,
      notes: 'Тестовый предмет',
    );
  }

  test('Добавление предмета в базу данных', () async {
    final id = await repository.insert(createItem());

    expect(id, greaterThan(0));

    final items = await repository.getAll();

    expect(items.length, 1);
    expect(items.first.name, 'Старинная монета');
    expect(items.first.priceKopecks, 15000);
  });

  test('Получение списка предметов по алфавиту', () async {
    await repository.insert(createItem(name: 'Фигурка'));
    await repository.insert(createItem(name: 'Монета'));
    await repository.insert(createItem(name: 'Марка'));

    final items = await repository.getAll();

    expect(items.length, 3);
    expect(items[0].name, 'Марка');
    expect(items[1].name, 'Монета');
    expect(items[2].name, 'Фигурка');
  });

  test('Изменение информации о предмете', () async {
    final id = await repository.insert(createItem());

    final updatedItem = createItem(
      name: 'Обновлённая монета',
      price: 25000,
    ).copyWith(id: id);

    await repository.update(updatedItem);

    final items = await repository.getAll();

    expect(items.length, 1);
    expect(items.first.name, 'Обновлённая монета');
    expect(items.first.priceKopecks, 25000);
  });

  test('Удаление предмета из базы данных', () async {
    final id = await repository.insert(createItem());

    await repository.delete(id);

    final items = await repository.getAll();

    expect(items, isEmpty);
  });

  test('Изменение предмета без ID вызывает ошибку', () async {
    final item = createItem();

    expect(
      () => repository.update(item),
      throwsA(isA<ArgumentError>()),
    );
  });
}
