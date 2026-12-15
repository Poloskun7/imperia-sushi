import 'package:material_ui/material_ui.dart';

import '../../domain/models/menu_item.dart';
import '../../l10n/generated/app_localizations.dart';
import '../core/ui/night_bar_page.dart';
import 'widgets/catalog_content.dart';
import 'widgets/menu_grid.dart';
import 'widgets/menu_item_card.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  MenuCategory? _category;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;

    return CatalogContent(
      builder: (items) {
        final filtered = _category == null
            ? items
            : items.where((item) => item.category == _category);

        return NightBarPage(
          children: [
            Text(
              strings.menu,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final category in [null, ...MenuCategory.values])
                  ChoiceChip(
                    label: Text(category?.label(strings) ?? strings.allDishes),
                    selected: category == _category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (filtered.isEmpty)
              Text(strings.menuEmpty)
            else
              MenuGrid(items: filtered),
          ],
        );
      },
    );
  }
}
