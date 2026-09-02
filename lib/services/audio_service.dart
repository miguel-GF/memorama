/// Audio boundary for the celebration panel.
///
/// Implementations own the player/TTS plugin and must stop the previous cue
/// before starting another one. The game and widgets only deal in semantic
/// IDs and words, never asset paths.
abstract interface class CelebrationAudioService {
  bool get isAvailable;

  /// Returns whether an animal clip is bundled for [animalId].
  bool supportsAnimalSound(String animalId);

  /// Number of variants available for the current animal clip set.
  int get animalSoundVariantCount;

  /// Speech remains separate from animal clips so a partial audio rollout can
  /// disable only the controls whose licensed clips are not ready yet.
  bool get supportsSpeech;

  Future<void> playAnimalSound(String animalId);

  Future<void> speakWord({required String languageCode, required String text});

  Future<void> stop();

  Future<void> dispose();
}

/// Explicit prototype fallback until licensed clips and a platform player are
/// supplied. It keeps the visual controls honest instead of pretending that a
/// generic tap sound is an animal or a pronunciation.
class UnavailableCelebrationAudioService implements CelebrationAudioService {
  const UnavailableCelebrationAudioService();

  @override
  bool get isAvailable => false;

  @override
  bool supportsAnimalSound(String animalId) => false;

  @override
  int get animalSoundVariantCount => 0;

  @override
  bool get supportsSpeech => false;

  @override
  Future<void> playAnimalSound(String animalId) async {}

  @override
  Future<void> speakWord({
    required String languageCode,
    required String text,
  }) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}
