import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/menu_item.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cart/product_cart_control.dart';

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
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ProductCartControl(item: item),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
