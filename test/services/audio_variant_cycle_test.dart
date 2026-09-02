import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/services/audio_variant_cycle.dart';

void main() {
  test('cycles variants in order and starts over after the last one', () {
    final cycle = AudioVariantCycle(['first', 'second', 'third']);

    expect(cycle.currentIndex, -1);
    expect(cycle.next(), 'first');
    expect(cycle.next(), 'second');
    expect(cycle.next(), 'third');
    expect(cycle.next(), 'first');
  });

  test('reset makes the next variant the first one again', () {
    final cycle = AudioVariantCycle(['first', 'second']);

    cycle.next();
    cycle.next();
    cycle.reset();

    expect(cycle.currentIndex, -1);
    expect(cycle.next(), 'first');
  });

  test('rejects an empty variant list', () {
    expect(() => AudioVariantCycle(const []), throwsArgumentError);
  });
}
