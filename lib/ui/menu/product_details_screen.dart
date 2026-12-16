import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/menu_item.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cart/product_cart_control.dart';
import '../core/ui/night_bar_page.dart';
import '../core/ui/night_bar_panel.dart';
import 'widgets/catalog_content.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({required this.itemId, super.key});

  final String itemId;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CatalogContent(
      builder: (items) {
        final item = items.where((item) => item.id == itemId).firstOrNull;
        return NightBarPage(
          maxWidth: 620,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.goNamed('menu');
                  }
                },
                icon: const Icon(Icons.arrow_back, size: 18),
                label: Text(strings.back),
              ),
            ),
            if (item == null)
              Text(strings.productUnavailable)
            else
              _ProductBody(item: item),
          ],
        );
      },
    );
  }
}

class _ProductBody extends StatelessWidget {
  const _ProductBody({required this.item});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final formatter = NumberFormat.decimalPattern(strings.localeName);
    final nutrition = item.nutrition;
    const defaults = ProductNutrition(
      kcal: 190,
      protein: 11,
      fat: 6,
      carbs: 23,
    );
    final usesDemoNutrition = [
      nutrition?.kcal,
      nutrition?.protein,
      nutrition?.fat,
      nutrition?.carbs,
    ].contains(null);
    String measure(num? amount, String unit) => amount == null
        ? strings.notSpecified
        : '${formatter.format(amount)} $unit';
    String nutrient(num? amount, num fallback, String unit) =>
        '${measure(amount ?? fallback, unit)}${amount == null ? ' *' : ''}';

    final description = switch (item.id) {
      'tataki-syake' => strings.tatakiDescription,
      'kani-burger' => strings.kaniDescription,
      'ebi-roll-dog' => strings.ebiDescription,
      _ when item.category == MenuCategory.set => strings.setDescription,
      _ => strings.notSpecified,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: 1.6,
            child: Image.asset(
              item.imageAsset,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(item.name, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 16),
        Text(strings.description, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(description),
        const SizedBox(height: 16),
        NightBarPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(strings.nutrition, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final entry in {
                strings.weight: measure(item.weightGrams, strings.grams),
                strings.calories: nutrient(
                  nutrition?.kcal,
                  defaults.kcal!,
                  strings.kcal,
                ),
                strings.protein: nutrient(
                  nutrition?.protein,
                  defaults.protein!,
                  strings.grams,
                ),
                strings.fat: nutrient(
                  nutrition?.fat,
                  defaults.fat!,
                  strings.grams,
                ),
                strings.carbs: nutrient(
                  nutrition?.carbs,
                  defaults.carbs!,
                  strings.grams,
                ),
              }.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(child: Text(entry.key)),
                      Expanded(
                        child: Text(entry.value, textAlign: TextAlign.end),
                      ),
                    ],
                  ),
                ),
              if (usesDemoNutrition) ...[
                const SizedBox(height: 8),
                Text(
                  strings.exampleNutrition,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ProductCartControl(item: item),
        ),
      ],
    );
  }
}
