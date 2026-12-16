import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/cart.dart';
import '../../domain/models/checkout_draft.dart';
import '../../domain/models/order_summary.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cart/cubit/cart_cubit.dart';
import '../core/ui/money_text.dart';
import '../core/ui/night_bar_panel.dart';
import '../core/ui/order_text.dart';
import '../menu/menu_cubit.dart';

Future<void> showOrderDetails(BuildContext context, OrderSummary order) async {
  final lines = await showModalBottomSheet<List<CartLine>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 620),
    builder: (_) => _OrderDetailsSheet(order: order),
  );
  if (lines == null || lines.isEmpty || !context.mounted) return;

  context.read<CartCubit>().addAll(lines);
  context.goNamed('cart');
  if (lines.length < order.items.length) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.partialReorder)),
    );
  }
}

class _OrderDetailsSheet extends StatelessWidget {
  const _OrderDetailsSheet({required this.order});

  final OrderSummary order;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final menu = context.watch<MenuCubit>().state;
    final lines = menu is MenuLoaded
        ? order.resolveForReorder(menu.items)
        : <CartLine>[];
    final delivery = order.fulfillment == Fulfillment.delivery;
    final amount = formatAmd(context, order.minimumTotalAmd);
    final scheduled = order.readyAt;
    final cutlery = order.cutlery;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Text(strings.orderDetails, style: theme.textTheme.headlineMedium),
            Text(orderDateTime(context, order.placedAt)),
            NightBarPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  _Detail(
                    label: strings.fulfillment,
                    value: delivery ? strings.delivery : strings.pickup,
                  ),
                  _Detail(
                    label: strings.payment,
                    value: paymentLabel(strings, order.payment),
                  ),
                  if (cutlery != null)
                    _Detail(label: strings.cutlery, value: '$cutlery'),
                  if (scheduled != null || cutlery != null)
                    _Detail(
                      label: strings.whenReady,
                      value: scheduled == null
                          ? strings.asap
                          : orderDateTime(context, scheduled),
                    ),
                ],
              ),
            ),
            Text(strings.orderItems, style: theme.textTheme.titleMedium),
            for (final item in order.items)
              _Detail(
                label: item.name,
                value: item.unitPriceAmd == null
                    ? '×${item.quantity}'
                    : '×${item.quantity} · ${formatAmd(context, item.unitPriceAmd! * item.quantity)}',
              ),
            const Divider(height: 1),
            _Detail(
              label: strings.total,
              value: delivery ? strings.priceFrom(amount) : amount,
            ),
            if (menu is MenuUnavailable)
              TextButton(
                onPressed: context.read<MenuCubit>().load,
                child: Text(strings.retry),
              ),
            if (menu is MenuLoaded && lines.isEmpty)
              Text(strings.reorderUnavailable),
            FilledButton.icon(
              onPressed: lines.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(lines),
              icon: const Icon(Icons.replay),
              label: Text(strings.repeatOrder),
            ),
          ],
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: Text(label)),
      const SizedBox(width: 12),
      Flexible(child: Text(value, textAlign: TextAlign.end)),
    ],
  );
}
