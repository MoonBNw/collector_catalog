
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../lib/domain/models/category.dart';
import '../../lib/domain/models/collection_item.dart';
import '../../lib/domain/repositories/category_repository.dart';
import '../../lib/domain/repositories/item_repository.dart';
import '../../lib/presentation/viewmodels/category_viewmodel.dart';
import '../../lib/presentation/viewmodels/item_viewmodel.dart';
import '../../lib/presentation/screens/item_form_screen.dart';

class FakeItemRepository implements ItemRepository {
  final List<CollectionItem> items = [];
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
  Future<void> update(CollectionItem item) async {}

  @override
  Future<void> delete(int id) async {}
}

class FakeCategoryRepository implements CategoryRepository {
  @override
  Future<List<CollectionCategory>> getAll() async => [
        const CollectionCategory(
          id: 1,
          name: 'Монеты',
          isDefault: true,
        ),
      ];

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

  Future<void> prepare() async {
    itemViewModel = ItemViewModel(FakeItemRepository());
    categoryViewModel = CategoryViewModel(FakeCategoryRepository());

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
        home: ItemFormScreen(),
      ),
    );
  }

  testWidgets('Проверка ошибки при пустом названии', (tester) async {
    await prepare();

    await tester.pumpWidget(createScreen());

    final form = tester.state<FormState>(
      find.byType(Form),
    );

    final isValid = form.validate();

    await tester.pump();

    expect(isValid, false);

    expect(
      find.text('Введите название предмета'),
      findsOneWidget,
    );
  });

  testWidgets('Проверка ошибки при неправильной стоимости', (tester) async {
    await prepare();

    await tester.pumpWidget(createScreen());

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Старинная монета',
    );

    await tester.enterText(
      find.byType(TextFormField).at(1),
      'abc',
    );

    final form = tester.state<FormState>(
      find.byType(Form),
    );

    final isValid = form.validate();

    await tester.pump();

    expect(isValid, false);

    expect(
      find.text('Введите корректное число'),
      findsOneWidget,
    );
  });
}
