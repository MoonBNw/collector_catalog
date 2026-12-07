class CollectionItem {
  const CollectionItem({
    this.id,
    required this.name,
    required this.condition,
    required this.priceKopecks,
    required this.categoryId,
    this.purchaseDate,
    this.imagePath,
    this.notes = '',
  });

  final int? id;
  final String name;
  final String condition;
  final int priceKopecks;
  final int categoryId;
  final DateTime? purchaseDate;
  final String? imagePath;
  final String notes;

  double get priceRubles => priceKopecks / 100.0;

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'condition': condition,
        'price_kopecks': priceKopecks,
        'category_id': categoryId,
        'purchase_date': purchaseDate?.toIso8601String(),
        'image_path': imagePath,
        'notes': notes,
      };

  factory CollectionItem.fromMap(Map<String, Object?> map) {
    return CollectionItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      condition: map['condition'] as String,
      priceKopecks: map['price_kopecks'] as int,
      categoryId: map['category_id'] as int,
      purchaseDate: map['purchase_date'] == null
          ? null
          : DateTime.tryParse(map['purchase_date'] as String),
      imagePath: map['image_path'] as String?,
      notes: map['notes'] as String? ?? '',
    );
  }

  CollectionItem copyWith({
    int? id,
    String? name,
    String? condition,
    int? priceKopecks,
    int? categoryId,
    DateTime? purchaseDate,
    String? imagePath,
    String? notes,
    bool clearPurchaseDate = false,
    bool clearImagePath = false,
  }) {
    return CollectionItem(
      id: id ?? this.id,
      name: name ?? this.name,
      condition: condition ?? this.condition,
      priceKopecks: priceKopecks ?? this.priceKopecks,
      categoryId: categoryId ?? this.categoryId,
      purchaseDate: clearPurchaseDate ? null : purchaseDate ?? this.purchaseDate,
      imagePath: clearImagePath ? null : imagePath ?? this.imagePath,
      notes: notes ?? this.notes,
    );
  }
}
