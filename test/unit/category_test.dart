import 'package:flutter_test/flutter_test.dart';
import 'package:collector_catalog/domain/models/category.dart';

void main() {
  group('CollectionCategory', () {
    test('Создание категории', () {
      const category = CollectionCategory(
        id: 1,
        name: 'Монеты',
        isDefault: true,
      );

      expect(category.id, 1);
      expect(category.name, 'Монеты');
      expect(category.isDefault, true);
    });

    test('Создание пользовательской категории', () {
      const category = CollectionCategory(
        name: 'Марки',
      );

      expect(category.id, isNull);
      expect(category.name, 'Марки');
      expect(category.isDefault, false);
    });

    test('Преобразование категории в Map', () {
      const category = CollectionCategory(
        id: 2,
        name: 'Фигурки',
        isDefault: true,
      );

      final map = category.toMap();

      expect(map['id'], 2);
      expect(map['name'], 'Фигурки');
      expect(map['is_default'], 1);
    });

    test('Восстановление категории из Map', () {
      final category = CollectionCategory.fromMap({
        'id': 3,
        'name': 'Карточки',
        'is_default': 0,
      });

      expect(category.id, 3);
      expect(category.name, 'Карточки');
      expect(category.isDefault, false);
    });

    test('Проверка преобразования isDefault в 0 и 1', () {
      const defaultCategory = CollectionCategory(
        name: 'Монеты',
        isDefault: true,
      );

      const customCategory = CollectionCategory(
        name: 'Марки',
        isDefault: false,
      );

      expect(defaultCategory.toMap()['is_default'], 1);
      expect(customCategory.toMap()['is_default'], 0);
    });
  });
}
