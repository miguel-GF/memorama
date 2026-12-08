import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/models/find_missing_game.dart';

void main() {
  test('wrong choices stay available and the missing animal advances', () {
    final game = FindMissingGame.fromAnimalIds(
      animalIds: const ['cow', 'dog', 'cat', 'pig'],
      roundCount: 1,
      visibleCount: 2,
      random: Random(3),
    );
    final round = game.currentRound!;

    expect(game.select(round.visibleIds.first), FindMissingResult.incorrect);
    expect(game.currentRound, same(round));
    expect(game.select(round.missingId), FindMissingResult.completed);
    expect(game.isComplete, isTrue);
    expect(game.select(round.missingId), FindMissingResult.ignored);
  });
}
