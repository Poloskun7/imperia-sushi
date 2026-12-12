import 'menu_item.dart';

class CartLine {
  const CartLine(this.item, this.quantity);

  final MenuItem item;
  final int quantity;

  int get totalAmd => item.priceAmd * quantity;
}

class Cart {
  const Cart.empty() : _items = const {};
  Cart._(Map<String, CartLine> items) : _items = Map.unmodifiable(items);

  final Map<String, CartLine> _items;

  Iterable<CartLine> get lines => _items.values;
  bool get isEmpty => _items.isEmpty;
  int get count => lines.fold(0, (sum, line) => sum + line.quantity);
  int get totalAmd => lines.fold(0, (sum, line) => sum + line.totalAmd);

  Cart add(MenuItem item) => Cart._({
    ..._items,
    item.id: CartLine(item, (_items[item.id]?.quantity ?? 0) + 1),
  });

  Cart removeOne(String id) {
    final line = _items[id];
    if (line == null) return this;
    final items = {..._items};
    if (line.quantity == 1) {
      items.remove(id);
    } else {
      items[id] = CartLine(line.item, line.quantity - 1);
    }
    return Cart._(items);
  }

  Cart afterSubmitting(Cart submitted) {
    final remaining = {..._items};
    for (final entry in submitted._items.entries) {
      final current = remaining[entry.key];
      if (current == null) continue;
      final quantity = current.quantity - entry.value.quantity;
      if (quantity <= 0) {
        remaining.remove(entry.key);
      } else {
        remaining[entry.key] = CartLine(current.item, quantity);
      }
    }
    return Cart._(remaining);
  }
}
