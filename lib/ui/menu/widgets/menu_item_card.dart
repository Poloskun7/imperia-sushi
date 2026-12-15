import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/menu_item.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cart/cubit/cart_cubit.dart';
import '../../core/ui/money_text.dart';

extension MenuCategoryLabel on MenuCategory {
  String label(AppLocalizations strings) => switch (this) {
    MenuCategory.roll => strings.rolls,
    MenuCategory.streetFood => strings.streetFood,
    MenuCategory.set => strings.sets,
  };
}

class MenuItemCard extends StatelessWidget {
  const MenuItemCard({required this.item, super.key});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final strings = AppLocalizations.of(context)!;
    final compact = MediaQuery.sizeOf(context).width <= 620;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            context.pushNamed('product', pathParameters: {'id': item.id}),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: compact ? 1.4 : 1.85,
              child: Image.asset(
                item.imageAsset,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(compact ? 9 : 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.category.label(strings),
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatAmd(context, item.priceAmd),
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          minimumSize: const Size.square(36),
                          padding: const EdgeInsets.all(7),
                          iconSize: 19,
                        ),
                        tooltip: '${strings.addToCart} · ${item.name}',
                        onPressed: () => context.read<CartCubit>().add(item),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
