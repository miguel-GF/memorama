/// Cycles through a finite set of local audio variants.
///
/// The index advances synchronously so the UI can identify the candidate being
/// auditioned even though playback itself is asynchronous.
class AudioVariantCycle {
  AudioVariantCycle(Iterable<String> variants)
      : _variants = List.unmodifiable(variants) {
    if (_variants.isEmpty) {
      throw ArgumentError.value(variants, 'variants', 'must not be empty');
    }
  }

  final List<String> _variants;
  int _index = -1;

  int get length => _variants.length;

  int get currentIndex => _index;

  String next() {
    _index = (_index + 1) % _variants.length;
    return _variants[_index];
  }

  void reset() {
    _index = -1;
  }
}
