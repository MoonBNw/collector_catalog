import 'package:sqflite/sqflite.dart';
import '../../domain/models/collection_item.dart';
import '../../domain/repositories/item_repository.dart';

class ItemRepositoryImpl implements ItemRepository {
  ItemRepositoryImpl(this.database);
  final Database database;

  @override
  Future<List<CollectionItem>> getAll() async {
    final rows = await database.query('items', orderBy: 'name COLLATE NOCASE ASC');
    return rows.map(CollectionItem.fromMap).toList();
  }

  @override
  Future<int> insert(CollectionItem item) async {
    final map = item.toMap()..remove('id');
    return database.insert('items', map);
  }

  @override
  Future<void> update(CollectionItem item) async {
    if (item.id == null) throw ArgumentError('Для изменения нужен id предмета');
    final map = item.toMap()..remove('id');
    await database.update('items', map, where: 'id = ?', whereArgs: [item.id]);
  }

  @override
  Future<void> delete(int id) async {
    await database.delete('items', where: 'id = ?', whereArgs: [id]);
  }
}
