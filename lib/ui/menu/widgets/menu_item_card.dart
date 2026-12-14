import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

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
                Text(item.name, style: theme.textTheme.titleMedium),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: colors.onSurfaceVariant,
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: () => _openSource(context),
                  icon: const Icon(Icons.open_in_new, size: 13),
                  iconAlignment: IconAlignment.end,
                  label: Text(strings.originalPost),
                ),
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
    );
  }

  Future<void> _openSource(BuildContext context) async {
    try {
      final opened = await launchUrl(
        item.sourceUrl,
        mode: LaunchMode.externalApplication,
      );
      if (opened) return;
    } on PlatformException {
      // The operating system could not open the browser.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.postError)),
    );
  }
}
