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
    final strings = AppLocalizations.of(context)!;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 2,
            child: Image.asset(
              item.imageAsset,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.category.label(strings),
                  style: theme.textTheme.labelMedium,
                ),
                Text(item.name, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatAmd(context, item.priceAmd),
                      style: theme.textTheme.titleMedium,
                    ),
                    IconButton.filled(
                      tooltip: '${strings.addToCart} · ${item.name}',
                      onPressed: () => context.read<CartCubit>().add(item),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () => _openSource(context),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: Text(strings.originalPost),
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
