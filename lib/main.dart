import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/repositories/asset_menu_repository.dart';
import 'data/repositories/local_order_repository.dart';
import 'domain/repositories/menu_repository.dart';
import 'domain/repositories/order_repository.dart';
import 'l10n/generated/app_localizations.dart';
import 'routing/app_router.dart';
import 'ui/account/session_cubit.dart';
import 'ui/cart/cubit/cart_cubit.dart';
import 'ui/core/cubit/language_cubit.dart';
import 'ui/core/themes/night_bar_theme.dart';
import 'ui/menu/menu_cubit.dart';

void main() => runApp(const ImperiaSushiApp());

class ImperiaSushiApp extends StatefulWidget {
  const ImperiaSushiApp({this.menuRepository, this.orderRepository, super.key});

  final MenuRepository? menuRepository;
  final OrderRepository? orderRepository;

  @override
  State<ImperiaSushiApp> createState() => _ImperiaSushiAppState();
}

class _ImperiaSushiAppState extends State<ImperiaSushiApp> {
  late final GoRouter _router = createAppRouter();
  late final ThemeData _theme = buildNightBarTheme();
  LocalOrderRepository? _localOrders;

  @override
  void dispose() {
    _router.dispose();
    _localOrders?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<OrderRepository>(
      create: (_) =>
          widget.orderRepository ??
          (_localOrders ??= LocalOrderRepository(SharedPreferencesAsync())),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => LanguageCubit()),
          BlocProvider(create: (_) => CartCubit()),
          BlocProvider(create: (_) => SessionCubit()),
          BlocProvider(
            create: (_) => MenuCubit(
              widget.menuRepository ?? AssetMenuRepository(bundle: rootBundle),
            )..load(),
          ),
        ],
        child: BlocBuilder<LanguageCubit, AppLanguage?>(
          builder: (context, language) => MaterialApp.router(
            title: 'Imperia Sushi',
            debugShowCheckedModeBanner: false,
            theme: _theme,
            locale: language?.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: [
              AppLanguage.russian.locale,
              ...AppLocalizations.supportedLocales.where(
                (locale) => locale != AppLanguage.russian.locale,
              ),
            ],
            routerConfig: _router,
          ),
        ),
      ),
    );
  }
}
