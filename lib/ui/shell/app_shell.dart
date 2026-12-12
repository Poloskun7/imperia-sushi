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

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF10110F),
        toolbarHeight: 76,
        shape: Border(bottom: BorderSide(color: colors.outlineVariant)),
        titleSpacing: 16,
        title: Row(
          children: [
            SizedBox(
              width: 56,
              height: 56,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: SvgPicture.asset(
                  'assets/brand/imperia-sushi.svg',
                  semanticsLabel: 'Imperia Sushi',
                ),
              ),
            ),
            const SizedBox(width: 12),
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
          onDestinationSelected: navigationShell.goBranch,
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
      backgroundColor: const Color(0xFFC32132),
      textColor: Colors.white,
      label: ExcludeSemantics(child: Text('$count')),
      child: Icon(icon),
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker();

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<LanguageCubit>().state;
    final strings = AppLocalizations.of(context)!;

    return PopupMenuButton<AppLanguage>(
      tooltip: strings.language,
      initialValue: selected,
      onSelected: context.read<LanguageCubit>().select,
      itemBuilder: (_) => [
        for (final language in AppLanguage.values)
          CheckedPopupMenuItem(
            value: language,
            checked: selected == language,
            child: Text(language.label),
          ),
      ],
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.language, size: 19),
              const SizedBox(width: 6),
              Text(selected.code),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ),
    );
  }
}
