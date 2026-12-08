import 'dart:math';

enum FarmOrderResult { ignored, wrongPosition, placed, completed }

/// An item in an ordering challenge. Lower ranks are placed first.
class FarmOrderItem {
  const FarmOrderItem({required this.id, required this.rank});

  final String id;
  final int rank;
}

/// Pure rules for “Ordena la granja”.
///
/// The child places the item with the next expected rank. A wrong choice is
/// reported without changing the board, so the UI can give gentle feedback
/// without a life counter, timer, or punishment.
class FarmOrderGame {
  FarmOrderGame({required List<FarmOrderItem> items})
      : _items = List.unmodifiable(items),
        _correctOrder = _sorted(items) {
    _validate(items);
  }

  factory FarmOrderGame.shuffled({
    required List<FarmOrderItem> items,
    Random? random,
  }) {
    final shuffled = List<FarmOrderItem>.from(items)
      ..shuffle(random ?? Random());
    return FarmOrderGame(items: shuffled);
  }

  final List<FarmOrderItem> _items;
  final List<FarmOrderItem> _correctOrder;
  final Set<String> _placedIds = <String>{};

  List<FarmOrderItem> get items => _items;
  List<FarmOrderItem> get correctOrder => _correctOrder;
  List<FarmOrderItem> get placedItems => List.unmodifiable(
        _correctOrder.where((item) => _placedIds.contains(item.id)),
      );
  List<FarmOrderItem> get availableItems =>
      List.unmodifiable(_items.where((item) => !_placedIds.contains(item.id)));
  bool get isComplete => _placedIds.length == _items.length;
  int get placedCount => _placedIds.length;
  String? get nextExpectedId =>
      isComplete ? null : _correctOrder[placedCount].id;

  FarmOrderResult place(String itemId) {
    if (isComplete || !availableItems.any((item) => item.id == itemId)) {
      return FarmOrderResult.ignored;
    }
    if (itemId != nextExpectedId) return FarmOrderResult.wrongPosition;

    _placedIds.add(itemId);
    return isComplete ? FarmOrderResult.completed : FarmOrderResult.placed;
  }

  static List<FarmOrderItem> _sorted(List<FarmOrderItem> items) {
    final sorted = List<FarmOrderItem>.from(items)
      ..sort((a, b) => a.rank.compareTo(b.rank));
    return List.unmodifiable(sorted);
  }

  static void _validate(List<FarmOrderItem> items) {
    if (items.length < 2) {
      throw ArgumentError.value(items, 'items', 'must contain at least two');
    }
    final ids = items.map((item) => item.id).toSet();
    if (ids.length != items.length || items.any((item) => item.id.isEmpty)) {
      throw ArgumentError.value(
        items,
        'items',
        'must have unique non-empty IDs',
      );
    }
    final ranks = items.map((item) => item.rank).toSet();
    if (ranks.length != items.length) {
      throw ArgumentError.value(items, 'items', 'must have unique ranks');
    }
  }
}
