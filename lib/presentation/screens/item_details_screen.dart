import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../domain/models/collection_item.dart';
import '../viewmodels/category_viewmodel.dart';
import '../viewmodels/item_viewmodel.dart';
import 'item_form_screen.dart';

class ItemDetailsScreen extends StatelessWidget {
  const ItemDetailsScreen({super.key, required this.item});
  final CollectionItem item;

  @override
  Widget build(BuildContext context) {
    final matchingCategories = context.watch<CategoryViewModel>().categories
        .where((c) => c.id == item.categoryId)
        .toList();
    final category = matchingCategories.isEmpty
        ? 'Без категории'
        : matchingCategories.first.name;
    final money = NumberFormat.currency(locale: 'ru_RU', symbol: '₽', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Карточка предмета'),
        actions: [
          IconButton(
            tooltip: 'Редактировать',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              await Navigator.push(context,
                MaterialPageRoute(builder: (_) => ItemFormScreen(item: item)));
              if (context.mounted) Navigator.pop(context);
            },
          ),
          IconButton(
            tooltip: 'Удалить',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Удалить предмет?'),
                  content: Text('«${item.name}» будет удалён из каталога.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Отмена')),
                    FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Удалить')),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                await context.read<ItemViewModel>().remove(item.id!);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (item.imagePath != null && File(item.imagePath!).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.file(File(item.imagePath!), height: 230, fit: BoxFit.cover),
            )
          else
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.image_outlined, size: 64),
            ),
          const SizedBox(height: 20),
          Text(item.name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          _DetailRow(label: 'Категория', value: category),
          _DetailRow(label: 'Состояние', value: item.condition),
          _DetailRow(label: 'Стоимость', value: money.format(item.priceRubles)),
          _DetailRow(
            label: 'Дата покупки',
            value: item.purchaseDate == null
                ? 'Не указана'
                : DateFormat('dd.MM.yyyy').format(item.purchaseDate!),
          ),
          const SizedBox(height: 12),
          Text('Описание', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(item.notes.isEmpty ? 'Заметки отсутствуют' : item.notes),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 130, child: Text(label, style: TextStyle(color: Theme.of(context).colorScheme.primary))),
        Expanded(child: Text(value)),
      ],
    ),
  );
}
