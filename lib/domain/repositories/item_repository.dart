import '../models/collection_item.dart';

abstract class ItemRepository {
  Future<List<CollectionItem>> getAll();
  Future<int> insert(CollectionItem item);
  Future<void> update(CollectionItem item);
  Future<void> delete(int id);
}
