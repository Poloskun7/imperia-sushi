import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imperia_sushi/data/repositories/asset_menu_repository.dart';
import 'package:imperia_sushi/domain/models/menu_item.dart';
import 'package:imperia_sushi/domain/repositories/menu_repository.dart';
import 'package:imperia_sushi/main.dart';
import 'package:imperia_sushi/ui/core/cubit/language_cubit.dart';

void main() {
  Finder tab(String label) => find.widgetWithText(NavigationDestination, label);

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

    await tester.tap(tab('Витрина'));
    await tester.pumpAndSettle();
    expect(find.text('Tataki Syake'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('aggregates quantities and clears the badge when cart is empty', (
    tester,
  ) async {
    await pumpApp(tester);
    final add = find.widgetWithIcon(FilledButton, Icons.add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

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

    await tester.tap(find.byTooltip('Язык приложения'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<AppLanguage>, 'Հայերեն'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Զամբյուղը դատարկ է'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );

    await tester.tap(find.byTooltip('Հավելվածի լեզուն'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<AppLanguage>, 'English'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(tab('Home'), findsOneWidget);

    await tester.tap(find.byTooltip('App language'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<AppLanguage>, 'Русский'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Корзина пока пуста'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> pumpApp(WidgetTester tester) async {
  final items = await tester.runAsync(
    () => AssetMenuRepository(bundle: rootBundle).loadMenu(),
  );
  await tester.pumpWidget(ImperiaSushiApp(menuRepository: _LoadedMenu(items!)));
  await tester.pumpAndSettle();
}

class _LoadedMenu implements MenuRepository {
  _LoadedMenu(this.items);

  final List<MenuItem> items;

  @override
  Future<List<MenuItem>> loadMenu() async => items;
}
