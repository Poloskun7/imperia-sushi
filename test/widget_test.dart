import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imperia_sushi/data/repositories/asset_menu_repository.dart';
import 'package:imperia_sushi/domain/models/cart.dart';
import 'package:imperia_sushi/domain/models/checkout_draft.dart';
import 'package:imperia_sushi/domain/models/menu_item.dart';
import 'package:imperia_sushi/domain/models/order_summary.dart';
import 'package:imperia_sushi/domain/repositories/menu_repository.dart';
import 'package:imperia_sushi/domain/repositories/order_repository.dart';
import 'package:imperia_sushi/main.dart';
import 'package:imperia_sushi/ui/account/legal_document.dart';
import 'package:imperia_sushi/ui/core/ui/night_bar_panel.dart';
import 'package:imperia_sushi/ui/menu/widgets/menu_item_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Finder tab(String label) => find.widgetWithText(NavigationDestination, label);
  Finder languageButton(String label) => find.byWidgetPredicate(
    (widget) => widget is Tooltip && widget.message == label,
  );

  testWidgets('opens the three tabs and returns to the showcase', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('Tataki Syake'), findsOneWidget);
    await tester.tap(find.text('Смотреть меню'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, 'Все'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Стритфуд'));
    await tester.pumpAndSettle();
    expect(find.text('Kani Burger'), findsOneWidget);
    expect(find.text('Tataki Syake'), findsNothing);

    await tester.tap(tab('Корзина'));
    await tester.pumpAndSettle();
    expect(find.text('Корзина пока пуста'), findsOneWidget);

    await tester.tap(tab('Главная'));
    await tester.pumpAndSettle();
    expect(find.text('Tataki Syake'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('aggregates quantities and clears the badge when cart is empty', (
    tester,
  ) async {
    await pumpApp(tester);
    final add = find.byTooltip('Добавить · Tataki Syake');
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(Badge), matching: find.text('2')),
      findsOneWidget,
    );

    await tester.tap(tab('Корзина'));
    await tester.pumpAndSettle();
    final remove = find.byTooltip('Убрать порцию · Tataki Syake');
    expect(remove, findsOneWidget);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(find.text('Корзина пока пуста'), findsOneWidget);
    expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);
  });

  for (final fulfillment in Fulfillment.values) {
    testWidgets('saves a ${fulfillment.name} order in account history', (
      tester,
    ) async {
      final repository = _RecordingOrders();
      await pumpCheckout(tester, repository);

      final cardToCourier = find.widgetWithText(ChoiceChip, 'Картой курьеру');
      final card = find.widgetWithText(ChoiceChip, 'Картой');
      final cash = find.widgetWithText(ChoiceChip, 'Наличными');
      final isPickup = fulfillment == Fulfillment.pickup;

      expect(tester.widget<ChoiceChip>(cardToCourier).selected, isTrue);
      if (isPickup) {
        final pickup = find.widgetWithText(ChoiceChip, 'Самовывоз');
        await tester.ensureVisible(pickup);
        await tester.pumpAndSettle();
        await tester.tap(pickup);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('delivery-address')), findsNothing);
        expect(tester.widget<ChoiceChip>(card).selected, isTrue);
        expect(cardToCourier, findsNothing);
      } else {
        expect(card, findsNothing);
        await tester.enterText(
          find.byKey(const ValueKey('delivery-address')),
          'Тестовый адрес, 1',
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
      }

      await tester.ensureVisible(cash);
      await tester.pumpAndSettle();
      await tester.tap(cash);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(cash).selected, isTrue);

      await submitOrder(tester);
      expect(find.text('Заказ оформлен'), findsOneWidget);
      expect(repository.draft!.fulfillment, fulfillment);
      expect(repository.draft!.payment, Payment.cash);
      expect(repository.cart!.count, 1);
      expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);

      await tester.tap(find.widgetWithText(FilledButton, 'История заказов'));
      await tester.pumpAndSettle();
      expect(find.text('История заказов'), findsOneWidget);
      expect(find.text('Tataki Syake'), findsOneWidget);
      expect(find.text('×1'), findsOneWidget);
      expect(
        find.text(isPickup ? 'Самовывоз · Наличными' : 'Доставка · Наличными'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(TextButton, 'Детали заказа'));
      await tester.pumpAndSettle();
      expect(find.text('Состав заказа'), findsOneWidget);
      expect(find.textContaining('×1 ·'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Повторить заказ'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Убрать порцию · Tataki Syake'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(Badge), matching: find.text('1')),
        findsOneWidget,
      );
    });
  }

  testWidgets('uses equal gaps between the checkout sections', (tester) async {
    await pumpCheckout(tester, _RecordingOrders());
    final panels = [
      for (final title in [
        'Способ получения',
        'Оплата',
        'Приборы на сколько персон?',
        'Когда приготовить?',
      ])
        tester.getRect(
          find
              .ancestor(
                of: find.text(title),
                matching: find.byType(NightBarPanel),
              )
              .first,
        ),
    ];
    for (var index = 1; index < panels.length; index++) {
      expect(panels[index].top - panels[index - 1].bottom, 10);
    }
  });

  testWidgets('opens the Cupertino wheel and confirms a scheduled time', (
    tester,
  ) async {
    await pumpCheckout(tester, _RecordingOrders());
    final scheduled = find.widgetWithText(ChoiceChip, 'Ко времени');
    await tester.ensureVisible(scheduled);
    await tester.pumpAndSettle();
    await tester.tap(scheduled);
    await tester.pumpAndSettle();
    final pickerButton = find.widgetWithText(
      OutlinedButton,
      'Выбрать дату и время',
    );
    await tester.ensureVisible(pickerButton);
    await tester.pumpAndSettle();
    await tester.tap(pickerButton);
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Готово'));
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoDatePicker), findsNothing);
    expect(pickerButton, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('retains the cart and address when demo submission fails', (
    tester,
  ) async {
    final repository = _RecordingOrders(fail: true);
    await pumpCheckout(tester, repository);
    final address = find.byKey(const ValueKey('delivery-address'));
    await tester.enterText(address, 'Тестовый адрес, 1');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await submitOrder(tester);

    expect(
      find.text('Не удалось оформить заказ. Попробуйте ещё раз.'),
      findsOneWidget,
    );
    expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isTrue);
    await tester.scrollUntilVisible(
      address,
      -140,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester.widget<TextField>(address).controller!.text,
      'Тестовый адрес, 1',
    );
  });

  testWidgets('keeps a two-column menu and readable checkout at 320 px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpApp(tester);
    await tester.tap(tab('Меню'));
    await tester.pumpAndSettle();
    final tataki = tester.getTopLeft(find.text('Tataki Syake'));
    final burger = tester.getTopLeft(find.text('Kani Burger'));
    expect(burger.dx, greaterThan(tataki.dx));

    await tester.tap(find.byTooltip('Добавить · Tataki Syake'));
    await tester.pumpAndSettle();
    await tester.tap(tab('Корзина'));
    await tester.pumpAndSettle();
    await openCheckoutAndSignIn(tester);
    await tester.tap(languageButton('Հայերեն'));
    await tester.pumpAndSettle();
    expect(find.text('Ստացման եղանակ'), findsOneWidget);
    expect(find.text('Քանի՞ անձի համար սպասք դնել'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses the prototype palette and layout in the cart', (
    tester,
  ) async {
    await pumpCheckout(tester, _RecordingOrders());
    final delivery = find.widgetWithText(ChoiceChip, 'Доставка');
    final address = find.byKey(const ValueKey('delivery-address'));
    expect(find.text('Оформление заказа'), findsOneWidget);
    expect(tester.widget<ChoiceChip>(delivery).selected, isTrue);
    final theme = Theme.of(tester.element(delivery));
    expect(theme.chipTheme.selectedColor, const Color(0xFFFCF4E5));
    final textColor = theme.chipTheme.labelStyle!.color! as WidgetStateColor;
    expect(textColor.resolve({WidgetState.selected}), const Color(0xFF171815));
    expect(theme.inputDecorationTheme.fillColor, const Color(0xFF121310));
    expect(theme.colorScheme.primary, const Color(0xFFFFB58C));

    await tester.enterText(address, 'Тестовый адрес, 1');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(languageButton('English'));
    await tester.pumpAndSettle();
    expect(find.text('Delivery address'), findsOneWidget);
    expect(
      tester.widget<TextField>(address).controller!.text,
      'Тестовый адрес, 1',
    );
  });

  testWidgets(
    'uses device locale preferences and displays languages in order',
    (tester) async {
      final dispatcher = tester.binding.platformDispatcher;
      await pumpApp(
        tester,
        systemLocales: const [Locale('hy', 'AM'), Locale('ru', 'RU')],
      );

      final armenian = languageButton('Հայերեն');
      final english = languageButton('English');
      final russian = languageButton('Русский');
      expect(
        tester.getCenter(armenian).dx,
        lessThan(tester.getCenter(english).dx),
      );
      expect(
        tester.getCenter(english).dx,
        lessThan(tester.getCenter(russian).dx),
      );
      expect(find.text('Գլխավոր'), findsOneWidget);
      expect(
        find.ancestor(
          of: armenian,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && widget.properties.selected == true,
          ),
        ),
        findsOneWidget,
      );

      dispatcher.localesTestValue = const [
        Locale('de', 'DE'),
        Locale('en', 'GB'),
      ];
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);

      dispatcher.localesTestValue = const [Locale('de', 'DE')];
      await tester.pumpAndSettle();
      expect(find.text('Главная'), findsOneWidget);

      await tester.tap(armenian);
      await tester.pumpAndSettle();
      dispatcher.localesTestValue = const [Locale('en', 'US')];
      await tester.pumpAndSettle();
      expect(find.text('Գլխավոր'), findsOneWidget);
    },
  );

  testWidgets(
    'requires both documents before registration and allows opening each',
    (tester) async {
      await pumpApp(tester, orders: _RecordingOrders());
      await tester.tap(tab('Ещё'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Личный кабинет'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Регистрация'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('account-phone')),
        '+374 00 123456',
      );
      await tester.enterText(
        find.byKey(const ValueKey('account-name')),
        'Тест',
      );
      final submit = find.byKey(const ValueKey('submit-auth'));
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      for (final title in [
        'Политика конфиденциальности',
        'Согласие на обработку данных',
      ]) {
        await tester.tap(find.widgetWithText(TextButton, title));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        await tester.tap(find.widgetWithText(TextButton, 'Закрыть'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byKey(const ValueKey(LegalDocument.privacy)));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.tap(find.byKey(const ValueKey(LegalDocument.consent)));
      await tester.pumpAndSettle();
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Тест'), findsOneWidget);
      expect(find.text('+37400123456'), findsOneWidget);
      expect(find.text('У вас пока нет заказов.'), findsOneWidget);
    },
  );

  testWidgets('caps grid titles at two lines and opens the full product', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.localesTestValue = const [Locale('ru', 'RU')];
    addTearDown(dispatcher.clearLocalesTestValue);
    final loaded = await tester.runAsync(
      () => AssetMenuRepository(bundle: rootBundle).loadMenu(),
    );
    final item = loaded!.first;
    const longName =
        'Очень длинное название суши с дополнительными ингредиентами и соусом';
    await tester.pumpWidget(
      ImperiaSushiApp(
        menuRepository: _LoadedMenu([
          MenuItem(
            id: item.id,
            name: longName,
            category: item.category,
            priceAmd: item.priceAmd,
            imageAsset: item.imageAsset,
            sourceUrl: item.sourceUrl,
            weightGrams: 245,
            nutrition: const ProductNutrition(kcal: 480, protein: 17),
          ),
          ...loaded.skip(1),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(tab('Меню'));
    await tester.pumpAndSettle();
    final gridTitle = find.descendant(
      of: find.byType(MenuItemCard),
      matching: find.text(longName),
    );
    expect(tester.widget<Text>(gridTitle).maxLines, 2);
    expect(tester.widget<Text>(gridTitle).overflow, TextOverflow.ellipsis);
    await tester.tap(gridTitle);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text(longName)).maxLines, isNull);
    expect(find.textContaining('245'), findsOneWidget);
    expect(find.textContaining('480'), findsOneWidget);
    expect(find.textContaining('Примерные значения'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the price once and returns to it at zero quantity', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(tab('Меню'));
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('tataki-syake'));
    final add = find.descendant(
      of: card,
      matching: find.byTooltip('Добавить · Tataki Syake'),
    );
    final price = find.descendant(of: card, matching: find.text('3 500 ֏'));
    expect(price, findsOneWidget);
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(price, findsNothing);
    final remove = find.descendant(
      of: card,
      matching: find.byTooltip('Убрать порцию · Tataki Syake'),
    );
    expect(remove, findsOneWidget);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(remove, findsNothing);
    expect(price, findsOneWidget);
  });

  testWidgets('swipes the home banner without changing the selected tab', (
    tester,
  ) async {
    await pumpApp(tester);
    final carousel = find.byKey(const ValueKey('promotion-carousel'));
    await tester.drag(carousel, const Offset(-580, 0));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: carousel, matching: find.text('Luxe 36')),
      findsOneWidget,
    );
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
  });

  testWidgets('switches languages while retaining the selected tab', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(tab('Корзина'));
    await tester.pumpAndSettle();

    await tester.tap(languageButton('Հայերեն'));
    await tester.pumpAndSettle();
    expect(find.text('Զամբյուղը դատարկ է'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );

    await tester.tap(languageButton('English'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(tab('Home'), findsOneWidget);

    await tester.tap(languageButton('Русский'));
    await tester.pumpAndSettle();
    expect(find.text('Корзина пока пуста'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> pumpApp(
  WidgetTester tester, {
  OrderRepository? orders,
  List<Locale> systemLocales = const [Locale('ru', 'RU')],
}) async {
  final dispatcher = tester.binding.platformDispatcher;
  dispatcher.localesTestValue = systemLocales;
  addTearDown(dispatcher.clearLocalesTestValue);
  final items = await tester.runAsync(
    () => AssetMenuRepository(bundle: rootBundle).loadMenu(),
  );
  await tester.pumpWidget(
    ImperiaSushiApp(
      menuRepository: _LoadedMenu(items!),
      orderRepository: orders,
    ),
  );
  await tester.pumpAndSettle();
}

class _LoadedMenu implements MenuRepository {
  _LoadedMenu(this.items);

  final List<MenuItem> items;

  @override
  Future<List<MenuItem>> loadMenu() async => items;
}

Future<void> pumpCheckout(WidgetTester tester, OrderRepository orders) async {
  tester.view.physicalSize = const Size(390, 840);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await pumpApp(tester, orders: orders);
  await tester.tap(find.byTooltip('Добавить · Tataki Syake'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(NavigationDestination, 'Корзина'));
  await tester.pumpAndSettle();
  await openCheckoutAndSignIn(tester);
}

Future<void> openCheckoutAndSignIn(WidgetTester tester) async {
  expect(find.byKey(const ValueKey('delivery-address')), findsNothing);
  await tester.tap(find.widgetWithText(FilledButton, 'Оформление заказа'));
  await tester.pumpAndSettle();
  final phone = find.byKey(const ValueKey('account-phone'));
  expect(phone, findsOneWidget);
  await tester.enterText(phone, '+374 00 123456');
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey(LegalDocument.privacy)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey(LegalDocument.consent)));
  await tester.pumpAndSettle();
  final submit = find.byKey(const ValueKey('submit-auth'));
  await tester.ensureVisible(submit);
  await tester.pumpAndSettle();
  await tester.tap(submit);
  await tester.pumpAndSettle();
}

Future<void> submitOrder(WidgetTester tester) async {
  final submit = find.widgetWithText(FilledButton, 'Оформить заказ');
  await tester.scrollUntilVisible(
    submit,
    180,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(submit);
  await tester.pumpAndSettle();
  await tester.tap(submit);
  await tester.pumpAndSettle();
}

class _RecordingOrders implements OrderRepository {
  _RecordingOrders({this.fail = false});

  final bool fail;
  Cart? cart;
  CheckoutDraft? draft;
  final _history = <String, List<OrderSummary>>{};

  @override
  Stream<List<OrderSummary>> watchOrders(String phone) =>
      Stream.value(_history[phone] ?? []);

  @override
  Future<void> submit({
    required String phone,
    required Cart cart,
    required CheckoutDraft draft,
  }) async {
    this.cart = cart;
    this.draft = draft;
    if (fail) throw StateError('Local test failure');
    final order = OrderSummary.fromCart(
      cart: cart,
      draft: draft,
      placedAt: DateTime.now(),
    );
    (_history[phone] ??= []).insert(0, order);
  }
}
