import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/models/adult_challenge.dart';

void main() {
  test('generates three valid options and rotates after a wrong attempt', () {
    final generator = AdultChallengeGenerator(random: Random(7));
    final first = generator.next();
    final next = generator.next(previous: first);

    expect(first.options, hasLength(3));
    expect(first.options, contains(first.answer));
    expect(next.options, contains(next.answer));
    expect(next.expression, isNot(first.expression));
    expect(first.accepts(first.answer), isTrue);
    expect(first.accepts(first.answer + 1), isFalse);
  });
}
