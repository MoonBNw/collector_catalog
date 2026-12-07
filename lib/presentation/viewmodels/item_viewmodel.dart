import 'package:flutter/foundation.dart';
import '../../domain/models/collection_item.dart';
import '../../domain/repositories/item_repository.dart';

class ItemViewModel extends ChangeNotifier {
  ItemViewModel(this.repository);
  final ItemRepository repository;

  List<CollectionItem> _items = [];
  bool isLoading = false;
  String? error;
  String search = '';
  int? categoryFilter;
  String? conditionFilter;
  String sortMode = 'Название';

  List<CollectionItem> get items {
    var result = _items.where((item) {
      final matchesText = item.name.toLowerCase().contains(search.toLowerCase());
      final matchesCategory = categoryFilter == null || item.categoryId == categoryFilter;
      final matchesCondition = conditionFilter == null || item.condition == conditionFilter;
      return matchesText && matchesCategory && matchesCondition;
    }).toList();

    switch (sortMode) {
      case 'Цена: сначала дороже':
        result.sort((a, b) => b.priceKopecks.compareTo(a.priceKopecks));
        break;
      case 'Цена: сначала дешевле':
        result.sort((a, b) => a.priceKopecks.compareTo(b.priceKopecks));
        break;
      case 'Сначала новые':
        result.sort((a, b) => (b.purchaseDate ?? DateTime(1900))
            .compareTo(a.purchaseDate ?? DateTime(1900)));
        break;
      default:
        result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
    }
    return result;
  }

  List<CollectionItem> get allItems => List.unmodifiable(_items);

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      _items = await repository.getAll();
    } catch (e) {
      error = 'Не удалось загрузить каталог: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setSearch(String value) {
    search = value;
    notifyListeners();
  }

  void setCategoryFilter(int? value) {
    categoryFilter = value;
    notifyListeners();
  }

  void setConditionFilter(String? value) {
    conditionFilter = value;
    notifyListeners();
  }

  void setSortMode(String value) {
    sortMode = value;
    notifyListeners();
  }

  Future<void> save(CollectionItem item) async {
    if (item.id == null) {
      final id = await repository.insert(item);
      _items.add(item.copyWith(id: id));
    } else {
      await repository.update(item);
      final index = _items.indexWhere((element) => element.id == item.id);
      if (index != -1) _items[index] = item;
    }
    notifyListeners();
  }

  Future<void> remove(int id) async {
    await repository.delete(id);
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}
