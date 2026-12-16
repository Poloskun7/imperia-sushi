import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/cart.dart';
import '../../domain/models/checkout_draft.dart';
import '../../domain/models/order_summary.dart';
import '../../domain/repositories/order_repository.dart';

class LocalOrderRepository implements OrderRepository {
  LocalOrderRepository(this._preferences);

  final SharedPreferencesAsync _preferences;
  final _changes = StreamController<String>.broadcast();
  Future<void> _pendingWrite = Future.value();

  @override
  Future<void> submit({
    required String phone,
    required Cart cart,
    required CheckoutDraft draft,
  }) async {
    final now = DateTime.now();
    if (cart.isEmpty || draft.validate(now).isNotEmpty) {
      throw StateError('Only a valid order can be saved.');
    }

    final order = OrderSummary.fromCart(
      cart: cart,
      draft: draft,
      placedAt: now,
    );
    final write = _pendingWrite.then((_) async {
      final previous = await _preferences.getStringList(_key(phone)) ?? [];
      await _preferences.setStringList(_key(phone), [
        _encode(order),
        ...previous,
      ]);
      if (!_changes.isClosed) _changes.add(phone);
    });
    _pendingWrite = write.then<void>((_) {}, onError: (Object _) {});
    await write;
  }

  @override
  Stream<List<OrderSummary>> watchOrders(String phone) {
    return Stream<void>.multi((updates) {
      final subscription = _changes.stream
          .where((owner) => owner == phone)
          .listen((_) => updates.add(null), onDone: updates.close);
      updates.onCancel = subscription.cancel;
      updates.add(null);
    }).asyncMap((_) => _load(phone));
  }

  void dispose() => unawaited(_changes.close());

  String _key(String phone) => 'order_history.v1.$phone';

  Future<List<OrderSummary>> _load(String phone) async {
    final entries = await _preferences.getStringList(_key(phone)) ?? [];
    return List.unmodifiable(entries.map(_decode));
  }

  String _encode(OrderSummary order) => jsonEncode({
    'placedAt': order.placedAt.toIso8601String(),
    'fulfillment': order.fulfillment.name,
    'payment': order.payment.name,
    'minimumTotalAmd': order.minimumTotalAmd,
    'readyAt': order.readyAt?.toIso8601String(),
    'cutlery': order.cutlery,
    'items': [
      for (final item in order.items)
        {
          'itemId': item.itemId,
          'name': item.name,
          'quantity': item.quantity,
          'unitPriceAmd': item.unitPriceAmd,
        },
    ],
  });

  OrderSummary _decode(String entry) {
    final data = jsonDecode(entry) as Map<String, dynamic>;
    return OrderSummary(
      placedAt: DateTime.parse(data['placedAt'] as String),
      fulfillment: Fulfillment.values.byName(data['fulfillment'] as String),
      payment: Payment.values.byName(data['payment'] as String),
      minimumTotalAmd: data['minimumTotalAmd'] as int,
      readyAt: DateTime.tryParse(data['readyAt'] as String? ?? ''),
      cutlery: data['cutlery'] as int?,
      items: [
        for (final item
            in (data['items'] as List<dynamic>).cast<Map<String, dynamic>>())
          OrderedItem(
            itemId: item['itemId'] as String?,
            name: item['name'] as String,
            unitPriceAmd: item['unitPriceAmd'] as int?,
            quantity: item['quantity'] as int,
          ),
      ],
    );
  }
}
