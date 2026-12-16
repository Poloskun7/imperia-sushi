import 'cart.dart';
import 'checkout_draft.dart';
import 'menu_item.dart';

class OrderSummary {
  OrderSummary({
    required this.placedAt,
    required this.fulfillment,
    required this.payment,
    required this.minimumTotalAmd,
    required Iterable<OrderedItem> items,
    this.readyAt,
    this.cutlery,
  }) : items = List.unmodifiable(items);

  factory OrderSummary.fromCart({
    required Cart cart,
    required CheckoutDraft draft,
    required DateTime placedAt,
  }) => OrderSummary(
    placedAt: placedAt.toUtc(),
    fulfillment: draft.fulfillment,
    payment: draft.payment,
    minimumTotalAmd: cart.totalAmd + draft.minimumFeeAmd,
    readyAt: draft.readyAt,
    cutlery: draft.cutlery,
    items: cart.lines.map(
      (line) => OrderedItem(
        itemId: line.item.id,
        name: line.item.name,
        quantity: line.quantity,
        unitPriceAmd: line.item.priceAmd,
      ),
    ),
  );

  final DateTime placedAt;
  final Fulfillment fulfillment;
  final Payment payment;
  final int minimumTotalAmd;
  final List<OrderedItem> items;
  final DateTime? readyAt;
  final int? cutlery;

  List<CartLine> resolveForReorder(List<MenuItem> catalog) {
    final byId = {for (final item in catalog) item.id: item};
    return [
      for (final entry in items)
        if ((entry.itemId == null
                ? _uniqueMatchByName(catalog, entry.name)
                : byId[entry.itemId])
            case final MenuItem item)
          CartLine(item, entry.quantity),
    ];
  }

  MenuItem? _uniqueMatchByName(List<MenuItem> catalog, String name) {
    final matches = catalog.where((item) => item.name == name).take(2).toList();
    return matches.length == 1 ? matches.single : null;
  }
}

class OrderedItem {
  const OrderedItem({
    required this.name,
    required this.quantity,
    this.itemId,
    this.unitPriceAmd,
  });

  final String name;
  final int quantity;
  final String? itemId;
  final int? unitPriceAmd;
}
