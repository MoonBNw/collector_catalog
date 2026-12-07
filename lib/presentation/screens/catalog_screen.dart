import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/category.dart';
import '../viewmodels/category_viewmodel.dart';
import '../viewmodels/item_viewmodel.dart';
import '../widgets/empty_state.dart';
import '../widgets/item_card.dart';
import 'item_form_screen.dart';
import 'item_details_screen.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final categories = context.watch<CategoryViewModel>().categories;
    final categoryNames = {
      for (final c in categories)
        if (c.id != null) c.id!: c.name,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Моя коллекция'),
        actions: [
          IconButton(
            tooltip: 'Обновить',
            onPressed: vm.load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ItemFormScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Поиск по названию',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: vm.setSearch,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                DropdownButton<int?>(
                  value: vm.categoryFilter,
                  hint: const Text('Все категории'),
                  items: [
                    const DropdownMenuItem<int?>(value: null, child: Text('Все категории')),
                    ...categories.map((c) => DropdownMenuItem<int?>(
                        value: c.id, child: Text(c.name))),
                  ],
                  onChanged: vm.setCategoryFilter,
                ),
                DropdownButton<String?>(
                  value: vm.conditionFilter,
                  hint: const Text('Любое состояние'),
                  items: const [
                    DropdownMenuItem<String?>(value: null, child: Text('Любое состояние')),
                    DropdownMenuItem<String?>(value: 'Отличное', child: Text('Отличное')),
                    DropdownMenuItem<String?>(value: 'Хорошее', child: Text('Хорошее')),
                    DropdownMenuItem<String?>(value: 'Удовлетворительное', child: Text('Удовлетворительное')),
                    DropdownMenuItem<String?>(value: 'Плохое', child: Text('Плохое')),
                  ],
                  onChanged: vm.setConditionFilter,
                ),
                DropdownButton<String>(
                  value: vm.sortMode,
                  items: const [
                    DropdownMenuItem(value: 'Название', child: Text('По названию')),
                    DropdownMenuItem(value: 'Цена: сначала дороже', child: Text('Сначала дороже')),
                    DropdownMenuItem(value: 'Цена: сначала дешевле', child: Text('Сначала дешевле')),
                    DropdownMenuItem(value: 'Сначала новые', child: Text('Сначала новые')),
                  ],
                  onChanged: (value) {
                    if (value != null) vm.setSortMode(value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : vm.error != null
                    ? EmptyState(title: 'Ошибка', message: vm.error!, icon: Icons.error_outline)
                    : vm.items.isEmpty
                        ? EmptyState(
                            title: vm.allItems.isEmpty ? 'Коллекция пока пуста' : 'Ничего не найдено',
                            message: vm.allItems.isEmpty
                                ? 'Добавьте первый предмет с помощью кнопки ниже.'
                                : 'Измените поисковый запрос или фильтры.',
                          )
                        : RefreshIndicator(
                            onRefresh: vm.load,
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
                              itemCount: vm.items.length,
                              itemBuilder: (context, index) {
                                final item = vm.items[index];
                                return ItemCard(
                                  item: item,
                                  categoryName: categoryNames[item.categoryId] ?? 'Без категории',
                                  onTap: () => Navigator.push(context,
                                    MaterialPageRoute(builder: (_) => ItemDetailsScreen(item: item))),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
