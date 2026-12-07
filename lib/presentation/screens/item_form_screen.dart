import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/services/image_service.dart';
import '../../domain/models/collection_item.dart';
import '../../domain/services/item_validator.dart';
import '../viewmodels/category_viewmodel.dart';
import '../viewmodels/item_viewmodel.dart';

class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.item});
  final CollectionItem? item;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _notes;
  late String _condition;
  int? _categoryId;
  DateTime? _purchaseDate;
  String? _imagePath;
  bool _saving = false;

  static const conditions = ['Отличное', 'Хорошее', 'Удовлетворительное', 'Плохое'];

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _name = TextEditingController(text: item?.name ?? '');
    _price = TextEditingController(
      text: item == null ? '' : (item.priceKopecks / 100).toStringAsFixed(2),
    );
    _notes = TextEditingController(text: item?.notes ?? '');
    _condition = item?.condition ?? conditions.first;
    _categoryId = item?.categoryId;
    _purchaseDate = item?.purchaseDate;
    _imagePath = item?.imagePath;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked != null) setState(() => _purchaseDate = picked);
  }

  Future<void> _chooseImage() async {
    try {
      final path = await context.read<ImageService>().pickAndSaveImage();
      if (path != null && mounted) setState(() => _imagePath = path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось выбрать изображение: $e')),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final dateError = ItemValidator.validatePurchaseDate(_purchaseDate);
    if (dateError != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(dateError)));
      return;
    }
    final categories = context.read<CategoryViewModel>().categories;
    _categoryId ??= categories.isNotEmpty ? categories.first.id : null;
    if (_categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сначала создайте категорию')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final normalizedPrice = _price.text.trim().replaceAll(',', '.');
      final priceKopecks = (double.parse(normalizedPrice) * 100).round();
      final item = CollectionItem(
        id: widget.item?.id,
        name: _name.text.trim(),
        condition: _condition,
        priceKopecks: priceKopecks,
        categoryId: _categoryId!,
        purchaseDate: _purchaseDate,
        imagePath: _imagePath,
        notes: _notes.text.trim(),
      );
      await context.read<ItemViewModel>().save(item);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не удалось сохранить предмет: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoryViewModel>().categories;
    if (_categoryId == null && categories.isNotEmpty) _categoryId = categories.first.id;

    return Scaffold(
      appBar: AppBar(title: Text(widget.item == null ? 'Новый предмет' : 'Изменить предмет')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Название *'),
              validator: (value) => ItemValidator.validateName(value ?? ''),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              value: _categoryId,
              decoration: const InputDecoration(labelText: 'Категория'),
              items: categories.map((c) => DropdownMenuItem(
                value: c.id, child: Text(c.name),
              )).toList(),
              onChanged: (value) => setState(() => _categoryId = value),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _condition,
              decoration: const InputDecoration(labelText: 'Состояние'),
              items: conditions.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _condition = value);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _price,
              decoration: const InputDecoration(labelText: 'Стоимость, ₽ *'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) => ItemValidator.validatePrice(value ?? ''),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _chooseDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(_purchaseDate == null
                  ? 'Указать дату покупки'
                  : 'Дата: ${DateFormat('dd.MM.yyyy').format(_purchaseDate!)}'),
            ),
            if (_purchaseDate != null)
              TextButton(
                onPressed: () => setState(() => _purchaseDate = null),
                child: const Text('Убрать дату'),
              ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _chooseImage,
              icon: const Icon(Icons.image_outlined),
              label: Text(_imagePath == null ? 'Выбрать изображение' : 'Изображение выбрано'),
            ),
            if (_imagePath != null)
              TextButton(
                onPressed: () => setState(() => _imagePath = null),
                child: const Text('Убрать изображение'),
              ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notes,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Описание и заметки'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}
