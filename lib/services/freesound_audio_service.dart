import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:memo_granja/services/audio_service.dart';
import 'package:memo_granja/services/audio_variant_cycle.dart';

/// Plays the bundled Freesound animal clips sequentially while the rest of the
/// audio catalog is being approved. The app remains offline because the MP3s
/// are bundled.
class FreesoundCelebrationAudioService implements CelebrationAudioService {
  FreesoundCelebrationAudioService({AudioPlayer? player})
      : _player = player ?? AudioPlayer(),
        _cowCycle = AudioVariantCycle(_cowAssets);

  static const _cowAssets = <String>[
    'audio/animals/cow.mp3',
    'audio/animals/cow_take3.mp3',
    'audio/animals/cow_synthesized.mp3',
    'audio/animals/cow_moan_jarred.mp3',
    'audio/animals/cow_moo_manofham.mp3',
    'audio/animals/cow_moo_invertedturtle.mp3',
  ];

  final AudioPlayer _player;
  final AudioVariantCycle _cowCycle;
  Future<void> _operation = Future<void>.value();
  bool _disposed = false;

  @override
  bool get isAvailable => !_disposed;

  @override
  bool supportsAnimalSound(String animalId) => !_disposed && animalId == 'cow';

  @override
  int get animalSoundVariantCount => _cowCycle.length;

  @override
  bool get supportsSpeech => false;

  @override
  Future<void> playAnimalSound(String animalId) async {
    if (!supportsAnimalSound(animalId)) return;

    final asset = _cowCycle.next();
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
    _cowCycle.reset();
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
