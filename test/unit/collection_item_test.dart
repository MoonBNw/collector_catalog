
import 'package:flutter_test/flutter_test.dart';
import 'package:collector_catalog/domain/models/collection_item.dart';

void main() {
  group('CollectionItem', () {
    final item = CollectionItem(
      id: 1,
      name: 'Монета 1997 года',
      condition: 'Хорошее',
      priceKopecks: 15000,
      categoryId: 1,
      purchaseDate: DateTime(2020, 5, 10),
      imagePath: 'images/coin.png',
      notes: 'Тестовая монета',
    );

    test('Создание предмета', () {
      expect(item.id, 1);
      expect(item.name, 'Монета 1997 года');
      expect(item.condition, 'Хорошее');
      expect(item.priceKopecks, 15000);
      expect(item.categoryId, 1);
    });

    test('Перевод копеек в рубли', () {
      expect(item.priceRubles, 150.0);
    });

    test('Преобразование предмета в Map', () {
      final map = item.toMap();

      expect(map['id'], 1);
      expect(map['name'], 'Монета 1997 года');
      expect(map['price_kopecks'], 15000);
      expect(map['category_id'], 1);
      expect(map['notes'], 'Тестовая монета');
    });

    test('Восстановление предмета из Map', () {
      final restored = CollectionItem.fromMap(item.toMap());

      expect(restored.id, item.id);
      expect(restored.name, item.name);
      expect(restored.condition, item.condition);
      expect(restored.priceKopecks, item.priceKopecks);
      expect(restored.categoryId, item.categoryId);
      expect(restored.purchaseDate, item.purchaseDate);
      expect(restored.imagePath, item.imagePath);
      expect(restored.notes, item.notes);
    });

    test('Создание копии с изменением названия', () {
      final copy = item.copyWith(name: 'Новая монета');

      expect(copy.name, 'Новая монета');
      expect(copy.id, item.id);
      expect(copy.priceKopecks, item.priceKopecks);
    });

    test('Удаление даты покупки', () {
      final copy = item.copyWith(clearPurchaseDate: true);

      expect(copy.purchaseDate, isNull);
    });

    test('Удаление изображения', () {
      final copy = item.copyWith(clearImagePath: true);

      expect(copy.imagePath, isNull);
    });

    test('Предмет без необязательных данных', () {
      final simpleItem = CollectionItem(
        name: 'Марка',
        condition: 'Отличное',
        priceKopecks: 5000,
        categoryId: 2,
      );

      expect(simpleItem.id, isNull);
      expect(simpleItem.purchaseDate, isNull);
      expect(simpleItem.imagePath, isNull);
      expect(simpleItem.notes, '');
      expect(simpleItem.priceRubles, 50.0);
    });
  });
}
