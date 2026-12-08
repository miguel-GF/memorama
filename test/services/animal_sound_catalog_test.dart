import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/services/animal_sound_catalog.dart';

void main() {
  test('has one candidate-five asset for every farm animal', () {
    const expectedIds = {
      'cow',
      'chicken',
      'dog',
      'cat',
      'pig',
      'horse',
      'sheep',
      'duck',
      'rabbit',
      'donkey',
      'rooster',
      'mouse',
    };

    expect(
      AnimalSoundCatalog.candidateFiveAssets.keys,
      containsAll(expectedIds),
    );
    expect(
      AnimalSoundCatalog.candidateFiveAssets,
      hasLength(expectedIds.length),
    );
    expect(
      AnimalSoundCatalog.candidateFiveAssets.values,
      everyElement(startsWith('audio/animals/')),
    );
    expect(
      AnimalSoundCatalog.candidateFiveAssets.values,
      everyElement(endsWith('.mp3')),
    );
  });

  test('returns null for an unknown animal ID', () {
    expect(AnimalSoundCatalog.assetFor('unicorn'), isNull);
  });
}
