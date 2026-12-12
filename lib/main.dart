import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'l10n/generated/app_localizations.dart';
import 'routing/app_router.dart';
import 'ui/core/cubit/language_cubit.dart';
import 'ui/core/themes/night_bar_theme.dart';

void main() => runApp(const ImperiaSushiApp());

class ImperiaSushiApp extends StatefulWidget {
  const ImperiaSushiApp({super.key});

  @override
  State<ImperiaSushiApp> createState() => _ImperiaSushiAppState();
}

class _ImperiaSushiAppState extends State<ImperiaSushiApp> {
  late final GoRouter _router = createAppRouter();
  late final ThemeData _theme = buildNightBarTheme();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LanguageCubit(),
      child: BlocBuilder<LanguageCubit, AppLanguage>(
        builder: (context, language) => MaterialApp.router(
          title: 'Imperia Sushi',
          debugShowCheckedModeBanner: false,
          theme: _theme,
          locale: language.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: _router,
        ),
      ),
    );
  }
}
