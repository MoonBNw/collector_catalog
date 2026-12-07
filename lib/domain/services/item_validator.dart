class ItemValidator {
  static String? validateName(String value) {
    if (value.trim().isEmpty) return 'Введите название предмета';
    if (value.trim().length > 100) return 'Название не должно быть длиннее 100 символов';
    return null;
  }

  static String? validatePrice(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    final price = double.tryParse(normalized);
    if (normalized.isEmpty) return 'Введите стоимость';
    if (price == null) return 'Введите корректное число';
    if (price < 0) return 'Стоимость не может быть отрицательной';
    if (price > 999999999) return 'Слишком большая стоимость';
    return null;
  }

  static String? validatePurchaseDate(DateTime? date) {
    if (date == null) return null;
    final today = DateTime.now();
    final selected = DateTime(date.year, date.month, date.day);
    final current = DateTime(today.year, today.month, today.day);
    if (selected.isAfter(current)) return 'Дата покупки не может быть в будущем';
    return null;
  }
}
