import 'package:flutter_test/flutter_test.dart';
import 'package:collector_catalog/domain/services/item_validator.dart';

void main() {
  group('Проверка названия', () {
    test('Правильное название', () {
      expect(ItemValidator.validateName('Монета 1997 года'), isNull);
    });

    test('Пустое название', () {
      expect(
        ItemValidator.validateName(''),
        'Введите название предмета',
      );
    });

    test('Название только из пробелов', () {
      expect(
        ItemValidator.validateName('   '),
        'Введите название предмета',
      );
    });

    test('Название длиннее 100 символов', () {
      final name = 'А' * 101;

      expect(
        ItemValidator.validateName(name),
        'Название не должно быть длиннее 100 символов',
      );
    });

    test('Название длиной ровно 100 символов', () {
      final name = 'А' * 100;

      expect(ItemValidator.validateName(name), isNull);
    });
  });

  group('Проверка стоимости', () {
    test('Правильная стоимость', () {
      expect(ItemValidator.validatePrice('150'), isNull);
    });

    test('Стоимость с запятой', () {
      expect(ItemValidator.validatePrice('150,50'), isNull);
    });

    test('Пустая стоимость', () {
      expect(
        ItemValidator.validatePrice(''),
        'Введите стоимость',
      );
    });

    test('Отрицательная стоимость', () {
      expect(
        ItemValidator.validatePrice('-100'),
        'Стоимость не может быть отрицательной',
      );
    });

    test('Некорректное число', () {
      expect(
        ItemValidator.validatePrice('abc'),
        'Введите корректное число',
      );
    });

    test('Стоимость больше допустимого лимита', () {
      expect(
        ItemValidator.validatePrice('1000000000'),
        'Слишком большая стоимость',
      );
    });

    test('Нулевая стоимость допустима', () {
      expect(ItemValidator.validatePrice('0'), isNull);
    });

    test('Максимальная допустимая стоимость', () {
      expect(ItemValidator.validatePrice('999999999'), isNull);
    });
  });

  group('Проверка даты покупки', () {
    test('Пустая дата допустима', () {
      expect(ItemValidator.validatePurchaseDate(null), isNull);
    });

    test('Сегодняшняя дата допустима', () {
      expect(
        ItemValidator.validatePurchaseDate(DateTime.now()),
        isNull,
      );
    });

    test('Вчерашняя дата допустима', () {
      final yesterday = DateTime.now().subtract(
        const Duration(days: 1),
      );

      expect(
        ItemValidator.validatePurchaseDate(yesterday),
        isNull,
      );
    });

    test('Будущая дата запрещена', () {
      final tomorrow = DateTime.now().add(
        const Duration(days: 1),
      );

      expect(
        ItemValidator.validatePurchaseDate(tomorrow),
        'Дата покупки не может быть в будущем',
      );
    });
  });
}
