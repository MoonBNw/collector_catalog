import 'package:flutter/foundation.dart';
import '../../domain/models/category.dart';
import '../../domain/repositories/category_repository.dart';

class CategoryViewModel extends ChangeNotifier {
  CategoryViewModel(this.repository);
  final CategoryRepository repository;

  List<CollectionCategory> categories = [];
  bool isLoading = false;
  String? error;

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    try {
      categories = await repository.getAll();
      error = null;
    } catch (e) {
      error = 'Не удалось загрузить категории: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> add(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('Введите название категории');
    if (categories.any((c) => c.name.toLowerCase() == trimmed.toLowerCase())) {
      throw StateError('Такая категория уже существует');
    }
    await repository.insert(CollectionCategory(name: trimmed));
    await load();
  }

  Future<void> delete(CollectionCategory category) async {
    if (category.id == null) return;
    await repository.delete(category.id!);
    await load();
  }
}
