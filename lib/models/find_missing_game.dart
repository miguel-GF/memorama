import 'dart:math';

enum FindMissingResult { ignored, incorrect, correct, completed }

class FindMissingRound {
  FindMissingRound({
    required List<String> visibleIds,
    required this.missingId,
    List<String>? options,
  })  : visibleIds = List.unmodifiable(visibleIds),
        options = List.unmodifiable(options ?? [...visibleIds, missingId]) {
    if (missingId.isEmpty || visibleIds.length < 2) {
      throw ArgumentError.value(visibleIds, 'visibleIds', 'invalid round');
    }
    if (visibleIds.contains(missingId) ||
        visibleIds.toSet().length != visibleIds.length ||
        visibleIds.any((id) => id.isEmpty) ||
        this.options.length != visibleIds.length + 1 ||
        !this.options.contains(missingId) ||
        this.options.toSet().length != this.options.length ||
        this.options.any((id) => id.isEmpty) ||
        !this.options.toSet().containsAll(visibleIds)) {
      throw ArgumentError.value(visibleIds, 'visibleIds', 'invalid round IDs');
    }
  }

  final List<String> visibleIds;
  final String missingId;
  final List<String> options;
}

/// A calm visual memory exercise: identify which animal is not in the group.
class FindMissingGame {
  FindMissingGame({required List<FindMissingRound> rounds})
      : _rounds = List.unmodifiable(rounds) {
    if (_rounds.isEmpty) {
      throw ArgumentError.value(rounds, 'rounds', 'must not be empty');
    }
  }

  factory FindMissingGame.fromAnimalIds({
    required List<String> animalIds,
    int roundCount = 5,
    int visibleCount = 3,
    Random? random,
  }) {
    final ids = List<String>.from(animalIds);
    if (ids.length < visibleCount + 1 ||
        ids.toSet().length != ids.length ||
        ids.any((id) => id.isEmpty)) {
      throw ArgumentError.value(
        animalIds,
        'animalIds',
        'must contain enough unique non-empty IDs',
      );
    }
    if (roundCount < 1 || roundCount > ids.length) {
      throw ArgumentError.value(roundCount, 'roundCount', 'out of range');
    }
    if (visibleCount < 2 || visibleCount >= ids.length) {
      throw ArgumentError.value(visibleCount, 'visibleCount', 'out of range');
    }

    final rng = random ?? Random();
    final targets = List<String>.from(ids)..shuffle(rng);
    final rounds = <FindMissingRound>[];
    for (final missingId in targets.take(roundCount)) {
      final visible = List<String>.from(ids)
        ..remove(missingId)
        ..shuffle(rng);
      final visibleIds = visible.take(visibleCount).toList();
      final options = <String>[...visibleIds, missingId]..shuffle(rng);
      rounds.add(
        FindMissingRound(
          visibleIds: visibleIds,
          missingId: missingId,
          options: options,
        ),
      );
    }
    return FindMissingGame(rounds: rounds);
  }

  final List<FindMissingRound> _rounds;
  int _roundIndex = 0;
  int _score = 0;

  FindMissingRound? get currentRound =>
      _roundIndex >= _rounds.length ? null : _rounds[_roundIndex];
  bool get isComplete => currentRound == null;
  int get score => _score;
  int get roundNumber => isComplete ? _rounds.length : _roundIndex + 1;
  int get totalRounds => _rounds.length;

  FindMissingResult select(String animalId) {
    final round = currentRound;
    if (round == null) return FindMissingResult.ignored;
    if (animalId != round.missingId) return FindMissingResult.incorrect;
    _score++;
    _roundIndex++;
    return isComplete ? FindMissingResult.completed : FindMissingResult.correct;
  }
}
