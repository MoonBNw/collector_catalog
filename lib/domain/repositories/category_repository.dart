import '../models/category.dart';

abstract class CategoryRepository {
  Future<List<CollectionCategory>> getAll();
  Future<int> insert(CollectionCategory category);
  Future<void> delete(int id);
  Future<int> itemCount(int categoryId);
}
