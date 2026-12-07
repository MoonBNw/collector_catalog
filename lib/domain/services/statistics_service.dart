import '../models/collection_item.dart';

class CollectionStatistics {
  const CollectionStatistics({
    required this.totalItems,
    required this.totalKopecks,
    required this.byCategory,
  });

  final int totalItems;
  final int totalKopecks;
  final Map<int, int> byCategory;

  double get totalRubles => totalKopecks / 100.0;
}

class StatisticsService {
  static CollectionStatistics calculate(List<CollectionItem> items) {
    var total = 0;
    final Map<int, int> categories = {};
    for (final item in items) {
      total += item.priceKopecks;
      categories[item.categoryId] = (categories[item.categoryId] ?? 0) + 1;
    }
    return CollectionStatistics(
      totalItems: items.length,
      totalKopecks: total,
      byCategory: categories,
    );
  }
}
