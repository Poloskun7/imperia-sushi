import 'package:material_ui/material_ui.dart';

import '../../../domain/models/menu_item.dart';
import 'menu_item_card.dart';

class MenuGrid extends StatelessWidget {
  const MenuGrid({required this.items, super.key});

  final Iterable<MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final singleColumn =
            constraints.maxWidth < 280 ||
            MediaQuery.textScalerOf(context).scale(16) > 21;
        final wide = constraints.maxWidth > 572;
        final columns = singleColumn ? 1 : (wide ? 3 : 2);
        final gap = wide ? 16.0 : 9.0;
        final width = ((constraints.maxWidth - gap * (columns - 1)) / columns)
            .floorToDouble();

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: MenuItemCard(key: ValueKey(item.id), item: item),
              ),
          ],
        );
      },
    );
  }
}
