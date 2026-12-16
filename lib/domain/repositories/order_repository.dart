import '../models/cart.dart';
import '../models/checkout_draft.dart';
import '../models/order_summary.dart';

abstract interface class OrderRepository {
  Future<void> submit({
    required String phone,
    required Cart cart,
    required CheckoutDraft draft,
  });

  Stream<List<OrderSummary>> watchOrders(String phone);
}
