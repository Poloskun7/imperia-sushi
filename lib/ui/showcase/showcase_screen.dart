import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/showcase_banners.dart';
import '../../domain/models/menu_item.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cart/cubit/cart_cubit.dart';
import '../core/ui/money_text.dart';
import '../core/ui/night_bar_page.dart';
import '../menu/widgets/catalog_content.dart';
import '../menu/widgets/menu_grid.dart';
import '../menu/widgets/menu_item_card.dart';

class ShowcaseScreen extends StatelessWidget {
  const ShowcaseScreen({required this.onViewMenu, super.key});

  final VoidCallback onViewMenu;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return CatalogContent(
      builder: (items) {
        if (items.isEmpty) return Center(child: Text(strings.menuEmpty));
        final featured = items.firstWhere(
          (item) => item.id == 'tataki-syake',
          orElse: () => items.first,
        );

        return NightBarPage(
          children: [
            _BannerCarousel(
              slides: [
                for (final banner in showcaseBanners)
                  (
                    asset: banner.asset,
                    item: items
                        .where((item) => item.id == banner.itemId)
                        .firstOrNull,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              children: [
                if (items.length > 1)
                  Text(
                    strings.moreDishes,
                    style: theme.textTheme.headlineMedium!.copyWith(
                      fontSize: MediaQuery.sizeOf(context).width <= 620
                          ? 24
                          : 30,
                    ),
                  ),
                TextButton.icon(
                  onPressed: onViewMenu,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: Text(strings.viewMenu),
                ),
              ],
            ),
            const SizedBox(height: 8),
            MenuGrid(
              items: items.where((item) => item.id != featured.id).take(3),
            ),
          ],
        );
      },
    );
  }
}

class _BannerCarousel extends StatefulWidget {
  const _BannerCarousel({required this.slides});

  final List<({String asset, MenuItem? item})> slides;

  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final height = 290.0 + (scale - 1).clamp(0.0, 2.0) * 115;
    return Column(
      children: [
        SizedBox(
          height: height,
          child: PageView.builder(
            key: const ValueKey('promotion-carousel'),
            controller: _controller,
            itemCount: widget.slides.length,
            onPageChanged: (index) => setState(() => _page = index),
            itemBuilder: (_, index) {
              final slide = widget.slides[index];
              return _HeroCard(asset: slide.asset, item: slide.item);
            },
          ),
        ),
        if (widget.slides.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var index = 0; index < widget.slides.length; index++)
                IconButton(
                  tooltip: strings.bannerNumber(index + 1),
                  onPressed: () => _controller.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                  ),
                  iconSize: 8,
                  icon: Icon(
                    Icons.circle,
                    color: index == _page
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outline,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.asset, required this.item});

  final String asset;
  final MenuItem? item;

  @override
  Widget build(BuildContext context) {
    final product = item;
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).width <= 620;
    final radius = BorderRadius.circular(18);

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: GestureDetector(
          onTap: product == null
              ? null
              : () => context.pushNamed(
                  'product',
                  pathParameters: {'id': product.id},
                ),
          child: ColoredBox(
            color: const Color(0xFF090909),
            child: Stack(
              children: [
                Positioned.fill(
                  child: FractionallySizedBox(
                    alignment: Alignment.centerRight,
                    widthFactor: compact ? 1 : 0.72,
                    child: Image.asset(
                      asset,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                if (product != null)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: compact
                            ? const LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Color(0xFF080907),
                                  Color(0xCD080907),
                                  Colors.transparent,
                                ],
                                stops: [0.02, 0.35, 0.85],
                              )
                            : const LinearGradient(
                                colors: [
                                  Color(0xFF0B0B09),
                                  Color(0xE00A0A09),
                                  Colors.transparent,
                                ],
                                stops: [0.15, 0.34, 0.8],
                              ),
                      ),
                    ),
                  ),
                if (product != null)
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.all(compact ? 20 : 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            product.category.label(strings),
                            style: theme.textTheme.labelLarge!.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.displaySmall!.copyWith(
                              fontSize: compact ? 41 : 53,
                              height: 1.08,
                            ),
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: () =>
                                context.read<CartCubit>().add(product),
                            iconAlignment: IconAlignment.end,
                            icon: const Icon(Icons.add, size: 18),
                            label: Text(
                              '${strings.addToCart} · ${formatAmd(context, product.priceAmd)}',
                            ),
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
    );
  }
}
