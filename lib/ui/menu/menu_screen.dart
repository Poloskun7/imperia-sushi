import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(strings.menu, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 24),
        Text(strings.menuEmpty, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}
