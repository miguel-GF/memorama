import 'dart:math';

class AdultChallenge {
  const AdultChallenge({
    required this.left,
    required this.operator,
    required this.right,
    required this.options,
  });

  final int left;
  final String operator;
  final int right;
  final List<int> options;

  int get answer => operator == '+' ? left + right : left - right;
  String get expression => '$left $operator $right';

  bool accepts(int value) => value == answer;
}

/// Generates small, non-negative addition/subtraction challenges for adults.
/// It is pure apart from the injected random source, making gate rotation easy
/// to verify without relying on widget timing.
class AdultChallengeGenerator {
  AdultChallengeGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  AdultChallenge next({AdultChallenge? previous}) {
    for (var attempt = 0; attempt < 20; attempt++) {
      final challenge = _build();
      if (previous == null ||
          (challenge.expression != previous.expression &&
              challenge.answer != previous.answer)) {
        return challenge;
      }
    }
    final prior = previous!;
    final operator = prior.operator == '+' ? '-' : '+';
    final left = operator == '+' ? prior.left : max(prior.left, prior.right);
    final right = operator == '+' ? prior.right : min(prior.left, prior.right);
    return _buildWith(left: left, right: right, operator: operator);
  }

  AdultChallenge _build() {
    final operator = _random.nextBool() ? '+' : '-';
    final first = _random.nextInt(9) + 2;
    final second = _random.nextInt(9) + 1;
    final left = operator == '+' ? first : max(first, second);
    final right = operator == '+' ? second : min(first, second);
    return _buildWith(left: left, right: right, operator: operator);
  }

  AdultChallenge _buildWith({
    required int left,
    required int right,
    required String operator,
  }) {
    final answer = operator == '+' ? left + right : left - right;
    final choices = <int>{answer};
    for (var offset = 1; choices.length < 3; offset++) {
      final direction = _random.nextBool() ? 1 : -1;
      final candidate = answer + (offset * direction);
      if (candidate >= 0) choices.add(candidate);
    }
    final options = choices.toList()..shuffle(_random);
    return AdultChallenge(
      left: left,
      operator: operator,
      right: right,
      options: List.unmodifiable(options),
    );
  }
}
