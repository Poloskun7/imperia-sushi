import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/models/menu_item.dart';
import '../../l10n/generated/app_localizations.dart';

import '../cart/cubit/cart_cubit.dart';
import '../core/ui/money_text.dart';
import '../menu/widgets/catalog_content.dart';
import '../menu/widgets/menu_item_card.dart';

class ShowcaseScreen extends StatelessWidget {
  const ShowcaseScreen({required this.onViewMenu, super.key});

  final VoidCallback onViewMenu;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CatalogContent(
      builder: (items) {
        if (items.isEmpty) return Center(child: Text(strings.menuEmpty));
        final featured = items.firstWhere(
          (item) => item.id == 'tataki-syake',
          orElse: () => items.first,
        );
        return _Showcase(
          featured: featured,
          items: items,
          onViewMenu: onViewMenu,
        );
      },
    );
  }
}

class _Showcase extends StatelessWidget {
  const _Showcase({
    required this.featured,
    required this.items,
    required this.onViewMenu,
  });

  final MenuItem featured;
  final List<MenuItem> items;
  final VoidCallback onViewMenu;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SizedBox(
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          featured.imageAsset,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          excludeFromSemantics: true,
                        ),
                      ),
                      const Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Color(0x660B0B09),
                                Color(0xFF0B0B09),
                              ],
                              stops: [0.18, 0.46, 1],
                            ),
                          ),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 340),
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                featured.category.label(strings),
                                style: theme.textTheme.labelLarge!.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                featured.name,
                                style: theme.textTheme.displaySmall,
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  FilledButton.icon(
                                    onPressed: () =>
                                        context.read<CartCubit>().add(featured),
                                    icon: const Icon(Icons.add, size: 18),
                                    label: Text(
                                      '${strings.addToCart} · ${formatAmd(context, featured.priceAmd)}',
                                    ),
                                  ),
                                  OutlinedButton(
                                    onPressed: onViewMenu,
                                    child: Text(strings.viewMenu),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (items.length > 1) ...[
            const SizedBox(height: 24),
            Text(strings.moreDishes, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 12),
            for (final item
                in items.where((item) => item.id != featured.id).take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: MenuItemCard(item: item),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
