import 'package:flutter_test/flutter_test.dart';
import 'package:collector_catalog/domain/models/collection_item.dart';
import 'package:collector_catalog/domain/services/statistics_service.dart';

void main() {
  group('StatisticsService', () {
    test('Статистика пустой коллекции', () {
      final result = StatisticsService.calculate([]);

      expect(result.totalItems, 0);
      expect(result.totalKopecks, 0);
      expect(result.totalRubles, 0);
      expect(result.byCategory, isEmpty);
    });

    test('Подсчёт одного предмета', () {
      final items = [
        CollectionItem(
          name: 'Монета',
          condition: 'Хорошее',
          priceKopecks: 15000,
          categoryId: 1,
        ),
      ];

      final result = StatisticsService.calculate(items);

      expect(result.totalItems, 1);
      expect(result.totalKopecks, 15000);
      expect(result.totalRubles, 150.0);
    });

    test('Подсчёт общей стоимости нескольких предметов', () {
      final items = [
        CollectionItem(
          name: 'Монета',
          condition: 'Хорошее',
          priceKopecks: 15000,
          categoryId: 1,
        ),
        CollectionItem(
          name: 'Марка',
          condition: 'Отличное',
          priceKopecks: 5000,
          categoryId: 2,
        ),
        CollectionItem(
          name: 'Карточка',
          condition: 'Хорошее',
          priceKopecks: 10000,
          categoryId: 3,
        ),
      ];

      final result = StatisticsService.calculate(items);

      expect(result.totalItems, 3);
      expect(result.totalKopecks, 30000);
      expect(result.totalRubles, 300.0);
    });

    test('Подсчёт количества предметов по категориям', () {
      final items = [
        CollectionItem(
          name: 'Монета 1',
          condition: 'Хорошее',
          priceKopecks: 1000,
          categoryId: 1,
        ),
        CollectionItem(
          name: 'Монета 2',
          condition: 'Отличное',
          priceKopecks: 2000,
          categoryId: 1,
        ),
        CollectionItem(
          name: 'Марка',
          condition: 'Хорошее',
          priceKopecks: 3000,
          categoryId: 2,
        ),
      ];

      final result = StatisticsService.calculate(items);

      expect(result.byCategory[1], 2);
      expect(result.byCategory[2], 1);
    });

    test('Перевод общей стоимости в рубли', () {
      final items = [
        CollectionItem(
          name: 'Монета',
          condition: 'Хорошее',
          priceKopecks: 12550,
          categoryId: 1,
        ),
      ];

      final result = StatisticsService.calculate(items);

      expect(result.totalRubles, 125.5);
    });
  });
}
