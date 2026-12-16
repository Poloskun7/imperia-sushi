import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/menu_item.dart';
import '../../l10n/generated/app_localizations.dart';
import '../core/ui/item_stepper.dart';
import '../core/ui/money_text.dart';
import 'cubit/cart_cubit.dart';

class ProductCartControl extends StatelessWidget {
  const ProductCartControl({required this.item, super.key});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartCubit>();
    final quantity = context.select(
      (CartCubit cubit) => cubit.state.quantityOf(item.id),
    );
    final strings = AppLocalizations.of(context)!;
    final addLabel = '${strings.addToCart} · ${item.name}';

    if (quantity == 0) {
      return Tooltip(
        message: addLabel,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          onPressed: () => cart.add(item),
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.add, size: 18),
          label: Text(formatAmd(context, item.priceAmd)),
        ),
      );
    }

    return ItemStepper(
      filled: true,
      quantity: quantity,
      addLabel: addLabel,
      removeLabel: '${strings.removeOne} · ${item.name}',
      onAdd: () => cart.add(item),
      onRemove: () => cart.removeOne(item.id),
    );
  }
}
