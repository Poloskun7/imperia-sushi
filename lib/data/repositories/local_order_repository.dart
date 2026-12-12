import '../../domain/models/cart.dart';
import '../../domain/models/checkout_draft.dart';
import '../../domain/repositories/order_repository.dart';

class LocalOrderRepository implements OrderRepository {
  const LocalOrderRepository();

  @override
  Future<void> submit({
    required Cart cart,
    required CheckoutDraft draft,
  }) async {
    if (cart.isEmpty || draft.validate(DateTime.now()).isNotEmpty) {
      throw StateError('Only a valid demo order can be confirmed.');
    }
  }
}
