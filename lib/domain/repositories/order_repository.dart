import '../models/cart.dart';
import '../models/checkout_draft.dart';

abstract interface class OrderRepository {
  Future<void> submit({required Cart cart, required CheckoutDraft draft});
}
