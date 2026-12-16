import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/checkout_draft.dart';
import '../../domain/models/order_summary.dart';
import '../../domain/repositories/order_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../core/ui/money_text.dart';
import '../core/ui/night_bar_page.dart';
import '../core/ui/night_bar_panel.dart';
import '../core/ui/order_text.dart';
import 'auth_screen.dart';
import 'order_details_sheet.dart';
import 'session_cubit.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    if (session == null) return const AuthScreen(backTo: 'more');

    final strings = AppLocalizations.of(context)!;
    return NightBarPage(
      maxWidth: 620,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => context.goNamed('more'),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text(strings.back),
          ),
        ),
        Text(
          strings.account,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        NightBarPanel(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline),
            title: Text(session.name ?? strings.phone),
            subtitle: Text(session.phone),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          strings.orderHistory,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        _OrderHistory(key: ValueKey(session.phone), phone: session.phone),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: context.read<SessionCubit>().signOut,
          child: Text(strings.signOut),
        ),
      ],
    );
  }
}

class _OrderHistory extends StatefulWidget {
  const _OrderHistory({required this.phone, super.key});

  final String phone;

  @override
  State<_OrderHistory> createState() => _OrderHistoryState();
}

class _OrderHistoryState extends State<_OrderHistory> {
  late Stream<List<OrderSummary>> _orders = _watchOrders();

  Stream<List<OrderSummary>> _watchOrders() =>
      context.read<OrderRepository>().watchOrders(widget.phone);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return StreamBuilder<List<OrderSummary>>(
      stream: _orders,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return NightBarPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.orderHistoryUnavailable),
                TextButton(
                  onPressed: () => setState(() => _orders = _watchOrders()),
                  child: Text(strings.retry),
                ),
              ],
            ),
          );
        }
        final orders = snapshot.data;
        if (orders == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (orders.isEmpty) {
          return NightBarPanel(child: Text(strings.orderHistoryEmpty));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [for (final order in orders) _OrderCard(order: order)],
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final OrderSummary order;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final price = formatAmd(context, order.minimumTotalAmd);
    final delivery = order.fulfillment == Fulfillment.delivery;

    return NightBarPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            orderDateTime(context, order.placedAt),
            style: theme.textTheme.titleMedium,
          ),
          Text(
            '${delivery ? strings.delivery : strings.pickup} · '
            '${paymentLabel(strings, order.payment)}',
            style: theme.textTheme.bodySmall,
          ),
          for (final item in order.items.take(2))
            Row(
              children: [
                Expanded(child: Text(item.name)),
                const SizedBox(width: 12),
                Text('×${item.quantity}'),
              ],
            ),
          if (order.items.length > 2)
            Text(strings.moreOrderItems(order.items.length - 2)),
          const Divider(height: 1),
          Row(
            children: [
              Expanded(
                child: Text(
                  delivery ? strings.priceFrom(price) : price,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: () => showOrderDetails(context, order),
                child: Text(strings.orderDetails),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
