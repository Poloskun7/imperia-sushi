import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../cart/cubit/cart_cubit.dart';
import '../core/cubit/language_cubit.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final cartCount = context.select((CartCubit cubit) => cubit.state.count);

    final compact = MediaQuery.sizeOf(context).width <= 620;
    final logoSize = compact ? 51.0 : 64.0;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF10110F),
        toolbarHeight: compact ? 66 : 78,
        shape: Border(bottom: BorderSide(color: colors.outlineVariant)),
        titleSpacing: 16,
        title: Row(
          children: [
            SizedBox(
              width: logoSize,
              height: logoSize,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: SvgPicture.asset(
                  'assets/brand/imperia-sushi.svg',
                  semanticsLabel: 'Imperia Sushi',
                ),
              ),
            ),
            SizedBox(width: compact ? 7 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    '11:00–23:00',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: const [_LanguagePicker(), SizedBox(width: 12)],
      ),
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: strings.showcase,
            ),
            NavigationDestination(
              icon: const Icon(Icons.grid_view_outlined),
              selectedIcon: const Icon(Icons.grid_view_rounded),
              label: strings.menu,
            ),
            NavigationDestination(
              tooltip: cartCount == 0
                  ? strings.cart
                  : strings.cartCount(cartCount),
              icon: _CartIcon(
                count: cartCount,
                icon: Icons.shopping_cart_outlined,
              ),
              selectedIcon: _CartIcon(
                count: cartCount,
                icon: Icons.shopping_cart,
              ),
              label: strings.cart,
            ),
            NavigationDestination(
              icon: const Icon(Icons.more_horiz),
              label: strings.more,
            ),
          ],
        ),
      ),
    );
  }
}

class _CartIcon extends StatelessWidget {
  const _CartIcon({required this.count, required this.icon});

  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: count > 0,
      backgroundColor: Theme.of(context).colorScheme.primary,
      textColor: Theme.of(context).colorScheme.onPrimary,
      label: ExcludeSemantics(child: Text('$count')),
      child: Icon(icon),
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker();

  @override
  Widget build(BuildContext context) {
    final selected = Localizations.localeOf(context);
    final strings = AppLocalizations.of(context)!;

    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: strings.language,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: colors.outlineVariant),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final language in AppLanguage.values)
                Semantics(
                  selected: selected == language.locale,
                  child: Tooltip(
                    message: language.label,
                    excludeFromSemantics: true,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: selected == language.locale
                            ? colors.onSecondaryContainer
                            : colors.onSurface,
                        backgroundColor: selected == language.locale
                            ? colors.secondaryContainer
                            : Colors.transparent,
                        minimumSize: const Size(32, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                      ),
                      onPressed: () =>
                          context.read<LanguageCubit>().select(language),
                      child: Semantics(
                        label: language.label,
                        excludeSemantics: true,
                        child: Text(language.code),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
