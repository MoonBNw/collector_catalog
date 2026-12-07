
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../lib/domain/models/category.dart';
import '../../lib/domain/models/collection_item.dart';
import '../../lib/domain/repositories/category_repository.dart';
import '../../lib/domain/repositories/item_repository.dart';
import '../../lib/presentation/viewmodels/category_viewmodel.dart';
import '../../lib/presentation/viewmodels/item_viewmodel.dart';
import '../../lib/presentation/screens/catalog_screen.dart';

class FakeItemRepository implements ItemRepository {
  FakeItemRepository([List<CollectionItem>? initialItems])
      : items = initialItems ?? [];

  final List<CollectionItem> items;
  int nextId = 1;

  @override
  Future<List<CollectionItem>> getAll() async => List.of(items);

  @override
  Future<int> insert(CollectionItem item) async {
    final id = nextId++;
    items.add(item.copyWith(id: id));
    return id;
  }

  @override
  Future<void> update(CollectionItem item) async {
    final index = items.indexWhere((e) => e.id == item.id);
    if (index != -1) items[index] = item;
  }

  @override
  Future<void> delete(int id) async {
    items.removeWhere((e) => e.id == id);
  }
}

class FakeCategoryRepository implements CategoryRepository {
  FakeCategoryRepository(this.categories);

  final List<CollectionCategory> categories;

  @override
  Future<List<CollectionCategory>> getAll() async => categories;

  @override
  Future<int> insert(CollectionCategory category) async => 2;

  @override
  Future<void> delete(int id) async {}

  @override
  Future<int> itemCount(int categoryId) async => 0;
}

void main() {
  late ItemViewModel itemViewModel;
  late CategoryViewModel categoryViewModel;

  Future<void> prepare({
    List<CollectionItem> items = const [],
  }) async {
    final itemRepository = FakeItemRepository(items);
    final categoryRepository = FakeCategoryRepository([
      const CollectionCategory(
        id: 1,
        name: 'Монеты',
        isDefault: true,
      ),
    ]);

    itemViewModel = ItemViewModel(itemRepository);
    categoryViewModel = CategoryViewModel(categoryRepository);

    await itemViewModel.load();
    await categoryViewModel.load();
  }

  Widget createScreen() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ItemViewModel>.value(
          value: itemViewModel,
        ),
        ChangeNotifierProvider<CategoryViewModel>.value(
          value: categoryViewModel,
        ),
      ],
      child: const MaterialApp(
        home: CatalogScreen(),
      ),
    );
  }

  testWidgets('Отображение заголовка каталога', (tester) async {
    await prepare();

    await tester.pumpWidget(createScreen());

    expect(find.text('Моя коллекция'), findsOneWidget);
    expect(find.text('Добавить'), findsOneWidget);
  });

  testWidgets('Отображение пустого каталога', (tester) async {
    await prepare();

    await tester.pumpWidget(createScreen());

    expect(find.text('Коллекция пока пуста'), findsOneWidget);
  });

  testWidgets('Поиск предмета по названию', (tester) async {
    await prepare(
      items: [
        const CollectionItem(
          id: 1,
          name: 'Старинная монета',
          condition: 'Отличное',
          priceKopecks: 15000,
          categoryId: 1,
        ),
        const CollectionItem(
          id: 2,
          name: 'Редкая марка',
          condition: 'Хорошее',
          priceKopecks: 20000,
          categoryId: 1,
        ),
      ],
    );

    await tester.pumpWidget(createScreen());

    await tester.enterText(
      find.byType(TextField),
      'монета',
    );

    await tester.pumpAndSettle();

    expect(find.text('Старинная монета'), findsOneWidget);
    expect(find.text('Редкая марка'), findsNothing);
  });

  testWidgets('Открытие формы добавления предмета', (tester) async {
    await prepare();

    await tester.pumpWidget(createScreen());

    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();

    expect(find.text('Новый предмет'), findsOneWidget);
  });
}
