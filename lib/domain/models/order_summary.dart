import 'cart.dart';
import 'checkout_draft.dart';

class OrderSummary {
  OrderSummary({
    required this.placedAt,
    required this.fulfillment,
    required this.payment,
    required this.minimumTotalAmd,
    required Iterable<OrderedItem> items,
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
    items: cart.lines.map(
      (line) => OrderedItem(name: line.item.name, quantity: line.quantity),
    ),
  );

  final DateTime placedAt;
  final Fulfillment fulfillment;
  final Payment payment;
  final int minimumTotalAmd;
  final List<OrderedItem> items;
}

class OrderedItem {
  const OrderedItem({required this.name, required this.quantity});

  final String name;
  final int quantity;
}
