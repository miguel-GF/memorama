/// Local animal clips selected as candidate five for the audio review.
///
/// This catalog contains only stable asset paths and semantic animal IDs. It
/// has no dependency on Flutter, playback plugins, or storage.
abstract final class AnimalSoundCatalog {
  static const candidateFiveAssets = <String, String>{
    'cow': 'audio/animals/cow.mp3',
    'chicken': 'audio/animals/chicken_candidate5.mp3',
    'dog': 'audio/animals/dog_candidate5.mp3',
    'cat': 'audio/animals/cat_candidate5.mp3',
    'pig': 'audio/animals/pig_candidate5.mp3',
    'horse': 'audio/animals/horse_candidate5.mp3',
    'sheep': 'audio/animals/sheep_candidate5.mp3',
    'duck': 'audio/animals/duck_candidate5.mp3',
    'rabbit': 'audio/animals/rabbit_candidate5.mp3',
    'donkey': 'audio/animals/donkey_candidate5.mp3',
    'rooster': 'audio/animals/rooster_candidate5.mp3',
    'mouse': 'audio/animals/mouse_candidate5.mp3',
  };

  const AnimalSoundCatalog._();

  static String? assetFor(String animalId) => candidateFiveAssets[animalId];
}
