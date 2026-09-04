import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/models/farm_order_game.dart';

void main() {
  final items = [
    const FarmOrderItem(id: 'three', rank: 3),
    const FarmOrderItem(id: 'one', rank: 1),
    const FarmOrderItem(id: 'two', rank: 2),
  ];

  test('orders by rank and does not mutate after a wrong choice', () {
    final game = FarmOrderGame(items: items);

    expect(game.correctOrder.map((item) => item.id), ['one', 'two', 'three']);
    expect(game.place('three'), FarmOrderResult.wrongPosition);
    expect(game.placedCount, 0);
    expect(game.nextExpectedId, 'one');
    expect(game.availableItems, items);
  });

  test('accepts the sequence and completes without a timer', () {
    final game = FarmOrderGame.shuffled(items: items, random: Random(2));

    expect(game.place('one'), FarmOrderResult.placed);
    expect(game.place('two'), FarmOrderResult.placed);
    expect(game.place('three'), FarmOrderResult.completed);
    expect(game.isComplete, isTrue);
    expect(game.placedItems.map((item) => item.id), ['one', 'two', 'three']);
    expect(game.place('one'), FarmOrderResult.ignored);
  });

  test('ignores unknown or repeated items', () {
    final game = FarmOrderGame(items: items);

    expect(game.place('unknown'), FarmOrderResult.ignored);
    expect(game.place('one'), FarmOrderResult.placed);
    expect(game.place('one'), FarmOrderResult.ignored);
  });

  test('rejects duplicate IDs and ranks', () {
    expect(
      () => FarmOrderGame(
        items: const [
          FarmOrderItem(id: 'one', rank: 1),
          FarmOrderItem(id: 'one', rank: 2),
        ],
      ),
      throwsArgumentError,
    );
    expect(
      () => FarmOrderGame(
        items: const [
          FarmOrderItem(id: 'one', rank: 1),
          FarmOrderItem(id: 'two', rank: 1),
        ],
      ),
      throwsArgumentError,
    );
  });
}
