import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../domain/services/statistics_service.dart';
import '../viewmodels/category_viewmodel.dart';
import '../viewmodels/item_viewmodel.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ItemViewModel>().allItems;
    final categories = context.watch<CategoryViewModel>().categories;
    final stats = StatisticsService.calculate(items);
    final money = NumberFormat.currency(locale: 'ru_RU', symbol: '₽', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(title: const Text('Статистика коллекции')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatCard(title: 'Всего предметов', value: '${stats.totalItems}', icon: Icons.inventory_2_outlined),
          const SizedBox(height: 12),
          _StatCard(title: 'Общая стоимость', value: money.format(stats.totalRubles), icon: Icons.account_balance_wallet_outlined),
          const SizedBox(height: 20),
          Text('Предметы по категориям', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (stats.totalItems == 0)
            const Card(child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('Добавьте предметы, чтобы увидеть статистику.'),
            ))
          else
            ...categories.map((category) {
              final count = stats.byCategory[category.id] ?? 0;
              return Card(
                child: ListTile(
                  title: Text(category.name),
                  trailing: Text('$count'),
                  subtitle: LinearProgressIndicator(
                    value: stats.totalItems == 0 ? 0 : count / stats.totalItems,
                    minHeight: 5,
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value, required this.icon});
  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Icon(icon, size: 34, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
            ],
          )),
        ],
      ),
    ),
  );
}
