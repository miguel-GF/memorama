import 'dart:math';

enum SoundMatchResult { ignored, incorrect, correct, completed }

/// One sound question and the animal IDs that may be chosen for it.
class SoundMatchRound {
  SoundMatchRound({required this.targetId, required List<String> options})
      : options = List.unmodifiable(options) {
    if (targetId.isEmpty) {
      throw ArgumentError.value(targetId, 'targetId', 'must not be empty');
    }
    if (this.options.length < 2) {
      throw ArgumentError.value(
        options,
        'options',
        'must contain at least two animals',
      );
    }
    if (this.options.toSet().length != this.options.length) {
      throw ArgumentError.value(
        options,
        'options',
        'must contain unique animal IDs',
      );
    }
    if (this.options.any((option) => option.isEmpty)) {
      throw ArgumentError.value(
        options,
        'options',
        'must contain non-empty animal IDs',
      );
    }
    if (!this.options.contains(targetId)) {
      throw ArgumentError.value(
        targetId,
        'targetId',
        'must be included in options',
      );
    }
  }

  final String targetId;
  final List<String> options;
}

/// Pure rules for a short auditory identification game.
///
/// A wrong answer does not remove an option or reduce the score. The next
/// round is opened only after the target animal is selected.
class SoundMatchGame {
  SoundMatchGame({required List<SoundMatchRound> rounds})
      : _rounds = List.unmodifiable(rounds) {
    if (_rounds.isEmpty) {
      throw ArgumentError.value(rounds, 'rounds', 'must not be empty');
    }
  }

  /// Creates deterministic rounds from a catalog of animal IDs.
  factory SoundMatchGame.fromAnimalIds({
    required List<String> animalIds,
    required int roundCount,
    int optionsPerRound = 3,
    Random? random,
  }) {
    final ids = List<String>.from(animalIds);
    if (ids.any((id) => id.isEmpty) ||
        ids.length < 2 ||
        ids.toSet().length != ids.length) {
      throw ArgumentError.value(
        animalIds,
        'animalIds',
        'must contain at least two unique IDs',
      );
    }
    if (roundCount < 1 || roundCount > ids.length) {
      throw ArgumentError.value(
        roundCount,
        'roundCount',
        'must be between one and the number of animal IDs',
      );
    }
    if (optionsPerRound < 2 || optionsPerRound > ids.length) {
      throw ArgumentError.value(
        optionsPerRound,
        'optionsPerRound',
        'must be between two and the number of animal IDs',
      );
    }

    final rng = random ?? Random();
    final targets = List<String>.from(ids)..shuffle(rng);
    final generatedRounds = <SoundMatchRound>[];
    for (final target in targets.take(roundCount)) {
      final distractors = List<String>.from(ids)
        ..remove(target)
        ..shuffle(rng);
      final options = <String>[target, ...distractors.take(optionsPerRound - 1)]
        ..shuffle(rng);
      generatedRounds.add(
        SoundMatchRound(targetId: target, options: options),
      );
    }
    return SoundMatchGame(rounds: generatedRounds);
  }

  final List<SoundMatchRound> _rounds;
  int _roundIndex = 0;
  int _score = 0;

  bool get isComplete => _roundIndex >= _rounds.length;
  int get score => _score;
  int get totalRounds => _rounds.length;
  int get roundNumber => isComplete ? totalRounds : _roundIndex + 1;
  SoundMatchRound? get currentRound => isComplete ? null : _rounds[_roundIndex];

  SoundMatchResult select(String animalId) {
    final round = currentRound;
    if (round == null || !round.options.contains(animalId)) {
      return SoundMatchResult.ignored;
    }
    if (animalId != round.targetId) return SoundMatchResult.incorrect;

    _score++;
    _roundIndex++;
    return isComplete ? SoundMatchResult.completed : SoundMatchResult.correct;
  }
}
