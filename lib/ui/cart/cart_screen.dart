import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(strings.cart, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 36),
        Icon(
          Icons.shopping_cart_outlined,
          size: 40,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 12),
        Text(
          strings.cartEmpty,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 18),
        Center(
          child: OutlinedButton(
            onPressed: () => context.goNamed('menu'),
            child: Text(strings.viewMenu),
          ),
        ),
      ],
    );
  }
}
