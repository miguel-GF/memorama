import 'package:memo_granja/models/avatar_identity.dart';

class AvatarAnimalDefinition {
  const AvatarAnimalDefinition({
    required this.id,
    required this.spanishName,
    required this.englishName,
    required this.emoji,
  });

  final String id;
  final String spanishName;
  final String englishName;
  final String emoji;
}

class AvatarColorDefinition {
  const AvatarColorDefinition({required this.id, required this.spanishName});

  final String id;
  final String spanishName;
}

class AvatarAccessoryDefinition {
  const AvatarAccessoryDefinition({
    required this.id,
    required this.spanishName,
    required this.symbol,
  });

  final String id;
  final String spanishName;
  final String symbol;
}

/// Local placeholder catalog used until licensed layered art is approved.
/// The identity contract already matches the final layered-avatar design.
abstract final class AvatarCatalog {
  static const animals = <AvatarAnimalDefinition>[
    AvatarAnimalDefinition(
      id: 'cat',
      spanishName: 'Gato',
      englishName: 'Cat',
      emoji: '🐱',
    ),
    AvatarAnimalDefinition(
      id: 'dog',
      spanishName: 'Perro',
      englishName: 'Dog',
      emoji: '🐶',
    ),
    AvatarAnimalDefinition(
      id: 'fish',
      spanishName: 'Pez',
      englishName: 'Fish',
      emoji: '🐟',
    ),
    AvatarAnimalDefinition(
      id: 'rabbit',
      spanishName: 'Conejo',
      englishName: 'Rabbit',
      emoji: '🐰',
    ),
  ];

  static const colors = <AvatarColorDefinition>[
    AvatarColorDefinition(id: 'berry', spanishName: 'Frambuesa'),
    AvatarColorDefinition(id: 'ocean', spanishName: 'Océano'),
    AvatarColorDefinition(id: 'leaf', spanishName: 'Hoja'),
    AvatarColorDefinition(id: 'amber', spanishName: 'Ámbar'),
    AvatarColorDefinition(id: 'violet', spanishName: 'Violeta'),
    AvatarColorDefinition(id: 'coral', spanishName: 'Coral'),
  ];

  static const accessories = <AvatarAccessoryDefinition>[
    AvatarAccessoryDefinition(
      id: 'none',
      spanishName: 'Sin accesorio',
      symbol: '',
    ),
    AvatarAccessoryDefinition(
      id: 'star_pin',
      spanishName: 'Pin de estrella',
      symbol: '★',
    ),
    AvatarAccessoryDefinition(id: 'cap', spanishName: 'Gorra', symbol: '🧢'),
    AvatarAccessoryDefinition(id: 'bow', spanishName: 'Moño', symbol: '🎀'),
    AvatarAccessoryDefinition(
      id: 'glasses',
      spanishName: 'Lentes',
      symbol: '👓',
    ),
  ];

  static AvatarIdentity normalize(AvatarIdentity identity) {
    final animal = animals.any((item) => item.id == identity.animalId)
        ? identity.animalId
        : 'cat';
    final color = colors.any((item) => item.id == identity.colorId)
        ? identity.colorId
        : 'leaf';
    final accessory = accessories.any((item) => item.id == identity.accessoryId)
        ? identity.accessoryId
        : 'none';
    return AvatarIdentity(
      animalId: animal,
      colorId: color,
      accessoryId: accessory,
    );
  }

  static AvatarAnimalDefinition animal(String id) =>
      animals.firstWhere((item) => item.id == id, orElse: () => animals.first);

  static AvatarColorDefinition color(String id) =>
      colors.firstWhere((item) => item.id == id, orElse: () => colors[2]);

  static AvatarAccessoryDefinition accessory(String id) => accessories
      .firstWhere((item) => item.id == id, orElse: () => accessories.first);
}
