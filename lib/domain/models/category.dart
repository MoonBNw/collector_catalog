class CollectionCategory {
  const CollectionCategory({
    this.id,
    required this.name,
    this.isDefault = false,
  });

  final int? id;
  final String name;
  final bool isDefault;

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'is_default': isDefault ? 1 : 0,
      };

  factory CollectionCategory.fromMap(Map<String, Object?> map) {
    return CollectionCategory(
      id: map['id'] as int?,
      name: map['name'] as String,
      isDefault: (map['is_default'] as int? ?? 0) == 1,
    );
  }
}
