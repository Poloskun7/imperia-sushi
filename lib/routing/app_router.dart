import 'package:go_router/go_router.dart';

import '../ui/account/account_screen.dart';
import '../ui/cart/cart_screen.dart';
import '../ui/checkout/checkout_screen.dart';
import '../ui/menu/product_details_screen.dart';
import '../ui/more/more_screen.dart';
import '../ui/menu/menu_screen.dart';
import '../ui/shell/app_shell.dart';
import '../ui/showcase/showcase_screen.dart';

GoRouter createAppRouter() {
  return GoRouter(
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) =>
                    ShowcaseScreen(onViewMenu: () => context.goNamed('menu')),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/menu',
                name: 'menu',
                builder: (context, state) => const MenuScreen(),
                routes: [
                  GoRoute(
                    path: 'item/:id',
                    name: 'product',
                    builder: (context, state) => ProductDetailsScreen(
                      itemId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cart',
                name: 'cart',
                builder: (context, state) => const CartScreen(),
                routes: [
                  GoRoute(
                    path: 'checkout',
                    name: 'checkout',
                    builder: (context, state) => const CheckoutScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                name: 'more',
                builder: (context, state) => const MoreScreen(),
                routes: [
                  GoRoute(
                    path: 'account',
                    name: 'account',
                    builder: (context, state) => const AccountScreen(),
                  ),
                  GoRoute(
                    path: 'contacts',
                    name: 'contacts',
                    builder: (context, state) => const ContactsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
