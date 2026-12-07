import 'package:sqflite/sqflite.dart';
import '../../domain/models/category.dart';
import '../../domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this.database);
  final Database database;

  @override
  Future<List<CollectionCategory>> getAll() async {
    final rows = await database.query('categories', orderBy: 'name COLLATE NOCASE ASC');
    return rows.map(CollectionCategory.fromMap).toList();
  }

  @override
  Future<int> insert(CollectionCategory category) async {
    return database.insert('categories', {
      'name': category.name.trim(),
      'is_default': 0,
    });
  }

  @override
  Future<int> itemCount(int categoryId) async {
    final result = await database.rawQuery(
      'SELECT COUNT(*) AS amount FROM items WHERE category_id = ?',
      [categoryId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  @override
  Future<void> delete(int id) async {
    final rows = await database.query(
      'categories',
      columns: ['is_default'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return;
    if ((rows.first['is_default'] as int) == 1) {
      throw StateError('Стандартную категорию нельзя удалить');
    }
    if (await itemCount(id) > 0) {
      throw StateError('Сначала переместите предметы из этой категории');
    }
    await database.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}
