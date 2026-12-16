import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:imperia_sushi/data/repositories/local_order_repository.dart';
import 'package:imperia_sushi/domain/models/cart.dart';
import 'package:imperia_sushi/domain/models/checkout_draft.dart';
import 'package:imperia_sushi/domain/models/menu_item.dart';
import 'package:imperia_sushi/domain/models/order_summary.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('persists recent orders independently for each phone', () async {
    final preferences = _MemoryPreferences();
    final repository = LocalOrderRepository(preferences);
    addTearDown(repository.dispose);
    const phone = '+37400123456';
    const anotherPhone = '+37400654321';
    final item = MenuItem(
      id: 'tataki',
      name: 'Tataki Syake',
      category: MenuCategory.roll,
      priceAmd: 3500,
      imageAsset: '',
      sourceUrl: Uri(),
    );
    final cart = const Cart.empty().add(item);
    const pickup = CheckoutDraft(
      fulfillment: Fulfillment.pickup,
      payment: Payment.card,
      readyWhen: ReadyWhen.asap,
      cutlery: 1,
      address: '',
      note: '',
    );
    const delivery = CheckoutDraft(
      fulfillment: Fulfillment.delivery,
      payment: Payment.cash,
      readyWhen: ReadyWhen.asap,
      cutlery: 1,
      address: 'Private address',
      note: 'Private comment',
    );

    final updates = StreamIterator<List<OrderSummary>>(
      repository.watchOrders(phone),
    );
    addTearDown(updates.cancel);
    expect(await updates.moveNext(), isTrue);
    expect(updates.current, isEmpty);

    await Future.wait([
      repository.submit(phone: phone, cart: cart, draft: pickup),
      repository.submit(phone: phone, cart: cart.add(item), draft: delivery),
    ]);
    expect(await updates.moveNext(), isTrue);
    expect(updates.current, isNotEmpty);

    final reopened = LocalOrderRepository(preferences);
    addTearDown(reopened.dispose);
    final orders = await reopened.watchOrders(phone).first;
    expect(orders.map((order) => order.payment), [Payment.cash, Payment.card]);
    expect(orders.first.items.single.name, 'Tataki Syake');
    expect(orders.first.items.single.quantity, 2);
    expect(orders.first.items.single.itemId, item.id);
    expect(orders.first.items.single.unitPriceAmd, 3500);
    expect(orders.first.cutlery, 1);
    expect(orders.first.minimumTotalAmd, 7600);
    expect(orders.last.minimumTotalAmd, 3500);
    expect(await reopened.watchOrders(anotherPhone).first, isEmpty);
    expect(
      preferences.entries.values.expand((value) => value).join(),
      isNot(contains('Private')),
    );
  });

  test(
    'reorders older history at current prices without replacing the cart',
    () async {
      const phone = '+37400123456';
      final preferences = _MemoryPreferences()
        ..entries['order_history.v1.$phone'] = [
          jsonEncode({
            'placedAt': '2026-12-15T12:00:00Z',
            'fulfillment': 'pickup',
            'payment': 'card',
            'minimumTotalAmd': 7000,
            'items': [
              {'name': 'Tataki Syake', 'quantity': 2},
              {'name': 'Removed roll', 'quantity': 1},
            ],
          }),
        ];
      final repository = LocalOrderRepository(preferences);
      addTearDown(repository.dispose);
      final order = (await repository.watchOrders(phone).first).single;
      final item = MenuItem(
        id: 'tataki',
        name: 'Tataki Syake',
        category: MenuCategory.roll,
        priceAmd: 3900,
        imageAsset: '',
        sourceUrl: Uri(),
      );
      final available = order.resolveForReorder([item]);
      final cart = const Cart.empty().add(item).addAll(available);
      expect(available, hasLength(1));
      expect(cart.quantityOf(item.id), 3);
      expect(cart.totalAmd, 11700);
      expect(order.minimumTotalAmd, 7000);
    },
  );
}

class _MemoryPreferences implements SharedPreferencesAsync {
  final entries = <String, List<String>>{};

  @override
  Future<List<String>?> getStringList(String key) async => entries[key];

  @override
  Future<void> setStringList(String key, List<String> value) async {
    entries[key] = List.of(value);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
