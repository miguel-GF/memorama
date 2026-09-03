import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:memo_granja/services/animal_sound_catalog.dart';
import 'package:memo_granja/services/audio_service.dart';

/// Plays the candidate-five Freesound animal clips bundled for review.
///
/// The app remains offline because the MP3s are bundled. Speech stays separate
/// until the licensed Spanish and English clips are approved.
class FreesoundCelebrationAudioService implements CelebrationAudioService {
  FreesoundCelebrationAudioService({AudioPlayer? player})
      : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  Future<void> _operation = Future<void>.value();
  bool _disposed = false;

  @override
  bool get isAvailable => !_disposed;

  @override
  bool supportsAnimalSound(String animalId) =>
      !_disposed &&
      AnimalSoundCatalog.candidateFiveAssets.containsKey(animalId);

  @override
  int get animalSoundVariantCount => 1;

  @override
  bool get supportsSpeech => false;

  @override
  Future<void> playAnimalSound(String animalId) async {
    final asset = AnimalSoundCatalog.assetFor(animalId);
    if (!supportsAnimalSound(animalId) || asset == null) return;

    return _enqueue(() async {
      if (_disposed) return;
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.play(AssetSource(asset), mode: PlayerMode.lowLatency);
    });
  }

  @override
  Future<void> speakWord({
    required String languageCode,
    required String text,
  }) async {
    throw UnsupportedError(
      'Las voces ES/EN todavía no están incluidas en esta prueba.',
    );
  }

  @override
  Future<void> stop() async {
    if (_disposed) return;
    await _enqueue(_player.stop);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _enqueue(_player.dispose);
  }

  Future<void> _enqueue(Future<void> Function() operation) async {
    final previous = _operation;
    final completion = Completer<void>();
    _operation = completion.future;
    try {
      await previous;
      await operation();
    } finally {
      completion.complete();
    }
  }
}
