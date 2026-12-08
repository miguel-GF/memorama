/// Stable, storage-friendly choices that compose a child's avatar.
///
/// The IDs are intentionally independent from colors, routes and asset paths so
/// the catalog can be migrated without rewriting saved profiles.
class AvatarIdentity {
  const AvatarIdentity({
    required this.animalId,
    required this.colorId,
    required this.accessoryId,
  });

  factory AvatarIdentity.defaultValue() => const AvatarIdentity(
        animalId: 'cat',
        colorId: 'leaf',
        accessoryId: 'none',
      );

  factory AvatarIdentity.fromJson(Object? value) {
    if (value is! Map<Object?, Object?> ||
        value['animal_id'] is! String ||
        value['color_id'] is! String ||
        value['accessory_id'] is! String) {
      throw const FormatException('Invalid avatar identity');
    }
    return AvatarIdentity(
      animalId: value['animal_id']! as String,
      colorId: value['color_id']! as String,
      accessoryId: value['accessory_id']! as String,
    );
  }

  final String animalId;
  final String colorId;
  final String accessoryId;

  AvatarIdentity copyWith({
    String? animalId,
    String? colorId,
    String? accessoryId,
  }) {
    return AvatarIdentity(
      animalId: animalId ?? this.animalId,
      colorId: colorId ?? this.colorId,
      accessoryId: accessoryId ?? this.accessoryId,
    );
  }

  Map<String, Object?> toJson() => {
        'animal_id': animalId,
        'color_id': colorId,
        'accessory_id': accessoryId,
      };

  @override
  bool operator ==(Object other) {
    return other is AvatarIdentity &&
        other.animalId == animalId &&
        other.colorId == colorId &&
        other.accessoryId == accessoryId;
  }

  @override
  int get hashCode => Object.hash(animalId, colorId, accessoryId);
}
