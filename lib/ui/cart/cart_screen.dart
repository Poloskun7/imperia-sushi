import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/models/cart.dart';
import '../../l10n/generated/app_localizations.dart';
import '../checkout/checkout_screen.dart';
import '../core/ui/item_stepper.dart';
import '../core/ui/money_text.dart';
import 'cubit/cart_cubit.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartCubit>().state;
    return CheckoutScreen(
      cartItems: [
        for (final line in cart.lines)
          _CartItem(key: ValueKey(line.item.id), line: line),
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
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                item.imageAsset,
                width: 62,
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
                  Text(
                    item.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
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
