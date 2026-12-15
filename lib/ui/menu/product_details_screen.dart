import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/menu_item.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cart/cubit/cart_cubit.dart';
import '../core/ui/money_text.dart';
import '../core/ui/night_bar_page.dart';
import '../core/ui/night_bar_panel.dart';
import 'widgets/catalog_content.dart';
import 'widgets/menu_item_card.dart';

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
    String measure(num? amount, String unit) => amount == null
        ? strings.notSpecified
        : '${formatter.format(amount)} $unit';

    final description = switch (item.id) {
      'tataki-syake' => strings.tatakiDescription,
      'kani-burger' => strings.kaniDescription,
      'ebi-roll-dog' => strings.ebiDescription,
      _ when item.category == MenuCategory.set => strings.setDescription,
      _ => item.category.label(strings),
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
        Text(item.category.label(strings), style: theme.textTheme.labelLarge),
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
                strings.calories: measure(nutrition?.kcal, strings.kcal),
                strings.protein: measure(nutrition?.protein, strings.grams),
                strings.fat: measure(nutrition?.fat, strings.grams),
                strings.carbs: measure(nutrition?.carbs, strings.grams),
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
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => context.read<CartCubit>().add(item),
          icon: const Icon(Icons.add),
          label: Text(
            '${strings.addToCart} · ${formatAmd(context, item.priceAmd)}',
          ),
        ),
      ],
    );
  }
}
