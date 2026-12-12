import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/cart.dart';
import '../../l10n/generated/app_localizations.dart';
import '../core/ui/item_stepper.dart';
import '../core/ui/money_text.dart';
import 'cubit/cart_cubit.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cart = context.watch<CartCubit>().state;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(strings.cart, style: theme.textTheme.headlineMedium),
        if (cart.isEmpty) ...[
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
        ] else ...[
          const SizedBox(height: 16),
          for (final line in cart.lines)
            _CartItem(key: ValueKey(line.item.id), line: line),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(strings.foodSubtotal, style: theme.textTheme.titleMedium),
              Text(
                formatAmd(context, cart.totalAmd),
                style: theme.textTheme.titleLarge,
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.goNamed('checkout'),
            child: Text(strings.checkout),
          ),
        ],
      ],
    );
  }
}

class _CartItem extends StatelessWidget {
  const _CartItem({required this.line, super.key});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final cart = context.read<CartCubit>();
    final item = line.item;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                item.imageAsset,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name),
                  Text(formatAmd(context, line.totalAmd)),
                ],
              ),
            ),
            ItemStepper(
              quantity: line.quantity,
              addLabel: '${strings.addToCart} · ${item.name}',
              removeLabel: '${strings.removeOne} · ${item.name}',
              onAdd: () => cart.add(item),
              onRemove: () => cart.removeOne(item.id),
            ),
          ],
        ),
      ),
    );
  }
}
