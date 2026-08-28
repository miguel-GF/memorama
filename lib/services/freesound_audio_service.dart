import 'package:audioplayers/audioplayers.dart';
import 'package:memo_granja/services/audio_service.dart';

/// Plays the first licensed animal clip while the rest of the audio catalog
/// is being approved. The app remains offline because the MP3 is bundled.
class FreesoundCelebrationAudioService implements CelebrationAudioService {
  FreesoundCelebrationAudioService({AudioPlayer? player})
      : _player = player ?? AudioPlayer();

  static const _cowAsset = 'audio/animals/cow.mp3';

  final AudioPlayer _player;
  bool _disposed = false;

  @override
  bool get isAvailable => !_disposed;

  @override
  bool supportsAnimalSound(String animalId) => !_disposed && animalId == 'cow';

  @override
  bool get supportsSpeech => false;

  @override
  Future<void> playAnimalSound(String animalId) async {
    if (!supportsAnimalSound(animalId)) return;

    await _player.setReleaseMode(ReleaseMode.stop);
    await _player.play(
      AssetSource(_cowAsset),
      mode: PlayerMode.lowLatency,
    );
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
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _player.dispose();
  }
}
