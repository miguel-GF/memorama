import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/models/sound_match_game.dart';

void main() {
  test('wrong answers do not change the round or score', () {
    final game = SoundMatchGame(
      rounds: [
        SoundMatchRound(targetId: 'cow', options: ['dog', 'cow', 'cat']),
      ],
    );

    expect(game.select('dog'), SoundMatchResult.incorrect);
    expect(game.currentRound?.targetId, 'cow');
    expect(game.score, 0);
    expect(game.roundNumber, 1);
  });

  test('correct answers advance and complete the game', () {
    final game = SoundMatchGame(
      rounds: [
        SoundMatchRound(targetId: 'cow', options: ['cow', 'dog']),
        SoundMatchRound(targetId: 'cat', options: ['cat', 'pig']),
      ],
    );

    expect(game.select('cow'), SoundMatchResult.correct);
    expect(game.roundNumber, 2);
    expect(game.select('cat'), SoundMatchResult.completed);
    expect(game.isComplete, isTrue);
    expect(game.score, 2);
    expect(game.currentRound, isNull);
    expect(game.select('cat'), SoundMatchResult.ignored);
  });

  test('generated rounds are deterministic and contain unique options', () {
    final game = SoundMatchGame.fromAnimalIds(
      animalIds: ['cow', 'dog', 'cat', 'pig'],
      roundCount: 3,
      optionsPerRound: 3,
      random: Random(7),
    );

    expect(game.totalRounds, 3);
    for (var i = 0; i < game.totalRounds; i++) {
      final round = game.currentRound!;
      expect(round.options, contains(round.targetId));
      expect(round.options.toSet(), hasLength(3));
      game.select(round.targetId);
    }
    expect(game.isComplete, isTrue);
  });

  test('rejects malformed rounds', () {
    expect(
      () => SoundMatchRound(targetId: 'cow', options: ['cow', 'cow']),
      throwsArgumentError,
    );
    expect(
      () => SoundMatchRound(targetId: 'cow', options: ['dog', 'cat']),
      throwsArgumentError,
    );
    expect(
      () => SoundMatchRound(targetId: 'cow', options: ['cow', '']),
      throwsArgumentError,
    );
  });
}
