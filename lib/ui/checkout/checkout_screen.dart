import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/checkout_draft.dart';
import '../../domain/models/order_summary.dart';
import '../../domain/repositories/order_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/auth_screen.dart';
import '../account/session_cubit.dart';
import '../cart/cubit/cart_cubit.dart';
import '../core/ui/item_stepper.dart';
import '../core/ui/money_text.dart';
import '../core/ui/night_bar_page.dart';
import '../core/ui/night_bar_panel.dart';
import '../core/ui/order_text.dart';
import 'ready_time_picker.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return context.watch<SessionCubit>().state == null
        ? const AuthScreen(backTo: 'cart')
        : const _CheckoutForm();
  }
}

class _CheckoutForm extends StatefulWidget {
  const _CheckoutForm();

  @override
  State<_CheckoutForm> createState() => _CheckoutFormState();
}

class _CheckoutFormState extends State<_CheckoutForm> {
  final _address = TextEditingController();
  final _note = TextEditingController();
  final _addressField = GlobalKey();
  final _timeField = GlobalKey();
  Fulfillment _fulfillment = Fulfillment.delivery;
  bool _payInCash = false;
  ReadyWhen _readyWhen = ReadyWhen.asap;
  int _cutlery = 1;
  DateTime? _readyAt;
  Set<CheckoutError> _errors = {};
  bool _submitting = false;
  OrderSummary? _submittedOrder;

  CheckoutDraft get _draft => CheckoutDraft(
    fulfillment: _fulfillment,
    payment: _payInCash ? Payment.cash : _fulfillment.cardPayment,
    readyWhen: _readyWhen,
    cutlery: _cutlery,
    address: _fulfillment == Fulfillment.delivery ? _address.text.trim() : '',
    note: _note.text,
    readyAt: _readyWhen == ReadyWhen.scheduled ? _readyAt : null,
  );

  @override
  void dispose() {
    _address.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || _submittedOrder != null) return;
    final cart = context.read<CartCubit>();
    final snapshot = cart.state;
    final draft = _draft;
    final errors = draft.validate(DateTime.now());
    setState(() => _errors = errors);
    if (errors.isNotEmpty) {
      final field = errors.contains(CheckoutError.missingAddress)
          ? _addressField.currentContext
          : _timeField.currentContext;
      if (field != null) {
        await Scrollable.ensureVisible(
          field,
          duration: const Duration(milliseconds: 200),
          alignment: 0.15,
        );
      }
      return;
    }
    final session = context.read<SessionCubit>().state;
    if (snapshot.isEmpty || session == null) return;
    final repository = context.read<OrderRepository>();
    setState(() => _submitting = true);

    try {
      await repository.submit(
        phone: session.phone,
        cart: snapshot,
        draft: draft,
      );
      if (!cart.isClosed) cart.complete(snapshot);
      if (mounted) {
        _address.clear();
        _note.clear();
        setState(() {
          _submittedOrder = OrderSummary.fromCart(
            cart: snapshot,
            draft: draft,
            placedAt: DateTime.now(),
          );
          _fulfillment = Fulfillment.delivery;
          _payInCash = false;
          _readyWhen = ReadyWhen.asap;
          _cutlery = 1;
          _readyAt = null;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.orderFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _pickTime() async {
    final selected = await pickReadyTime(context, _readyAt);
    if (!mounted || selected == null) return;
    setState(() {
      _readyAt = selected;
      _errors.remove(CheckoutError.invalidTime);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cart = context.watch<CartCubit>().state;
    final draft = _draft;
    final pickedTime = _readyAt;
    final order = _submittedOrder;
    if (order != null) return _OrderConfirmation(order: order);
    const panelPadding = EdgeInsets.all(10);

    return NightBarPage(
      maxWidth: 620,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => context.goNamed('cart'),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text(strings.cart),
          ),
        ),
        Text(strings.checkout, style: theme.textTheme.headlineMedium),
        if (cart.isEmpty) ...[
          const SizedBox(height: 24),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Icon(
              Icons.shopping_cart_outlined,
              size: 40,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(strings.cartEmpty),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () => context.goNamed('menu'),
            child: Text(strings.viewMenu),
          ),
        ] else ...[
          const SizedBox(height: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              NightBarPanel(
                padding: panelPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Options(
                      label: strings.fulfillment,
                      labels: {
                        Fulfillment.delivery: strings.delivery,
                        Fulfillment.pickup: strings.pickup,
                      },
                      value: _fulfillment,
                      onChanged: (value) =>
                          setState(() => _fulfillment = value),
                    ),
                    if (draft.isDelivery) ...[
                      Text(
                        strings.deliveryAddress,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Semantics(
                        key: _addressField,
                        label: strings.deliveryAddress,
                        child: TextField(
                          key: const ValueKey('delivery-address'),
                          controller: _address,
                          maxLength: 200,
                          buildCounter: (
                            _, {
                            required currentLength,
                            required isFocused,
                            maxLength,
                          }) => null,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: strings.addressHint,
                            errorText:
                                _errors.contains(CheckoutError.missingAddress)
                                ? strings.addressRequired
                                : null,
                          ),
                          onChanged: (_) {
                            if (_errors.contains(
                              CheckoutError.missingAddress,
                            )) {
                              setState(
                                () => _errors.remove(
                                  CheckoutError.missingAddress,
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ] else
                      Text(
                        strings.pickupAddress,
                        style: theme.textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
              NightBarPanel(
                padding: panelPadding,
                child: _Options(
                  label: strings.payment,
                  labels: {
                    for (final option in draft.fulfillment.paymentOptions)
                      option: paymentLabel(strings, option),
                  },
                  value: draft.payment,
                  onChanged: (value) =>
                      setState(() => _payInCash = value == Payment.cash),
                ),
              ),
              NightBarPanel(
                padding: panelPadding,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.cutlery,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    ItemStepper(
                      quantity: _cutlery,
                      addLabel: strings.moreCutlery,
                      removeLabel: strings.lessCutlery,
                      onAdd: () => setState(() => _cutlery++),
                      onRemove: _cutlery > 0
                          ? () => setState(() => _cutlery--)
                          : null,
                    ),
                  ],
                ),
              ),
              NightBarPanel(
                padding: panelPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Options(
                      label: strings.whenReady,
                      labels: {
                        ReadyWhen.asap: strings.asap,
                        ReadyWhen.scheduled: strings.scheduled,
                      },
                      value: _readyWhen,
                      onChanged: (value) => setState(() => _readyWhen = value),
                    ),
                    if (_readyWhen == ReadyWhen.scheduled) ...[
                      OutlinedButton.icon(
                        key: _timeField,
                        onPressed: _pickTime,
                        icon: const Icon(Icons.schedule),
                        label: Text(
                          pickedTime == null
                              ? strings.chooseTime
                              : orderDateTime(context, pickedTime),
                        ),
                      ),
                      Text(strings.yerevanTime),
                      if (_errors.contains(CheckoutError.invalidTime))
                        Text(
                          strings.invalidTime,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(strings.orderNote, style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          Semantics(
            label: strings.orderNote,
            child: TextField(
              controller: _note,
              maxLength: CheckoutDraft.noteLimit,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                isDense: true,
                hintText: strings.noteHint,
              ),
            ),
          ),
          _AmountRow(
            label: strings.foodSubtotal,
            amount: formatAmd(context, cart.totalAmd),
          ),
          if (draft.isDelivery)
            _AmountRow(
              label: strings.delivery,
              amount: strings.priceFrom(
                formatAmd(context, draft.minimumFeeAmd),
              ),
            ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          _AmountRow(
            label: strings.total,
            amount: draft.isDelivery
                ? strings.priceFrom(
                    formatAmd(context, cart.totalAmd + draft.minimumFeeAmd),
                  )
                : formatAmd(context, cart.totalAmd),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: Text(_submitting ? strings.submitting : strings.placeOrder),
          ),
        ],
      ],
    );
  }
}

class _OrderConfirmation extends StatelessWidget {
  const _OrderConfirmation({required this.order});

  final OrderSummary order;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final delivery = order.fulfillment == Fulfillment.delivery;
    final amount = formatAmd(context, order.minimumTotalAmd);
    final scheduled = order.readyAt;

    return NightBarPage(
      maxWidth: 480,
      children: [
        const SizedBox(height: 16),
        NightBarPanel(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: colors.secondaryContainer,
                  foregroundColor: colors.onSecondaryContainer,
                  child: const Icon(Icons.check_rounded, size: 34),
                ),
              ),
              Text(
                strings.orderConfirmed,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              ),
              Text(
                delivery ? strings.delivery : strings.pickup,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const Divider(height: 1),
              _AmountRow(
                label: strings.whenReady,
                amount: scheduled == null
                    ? strings.asap
                    : orderDateTime(context, scheduled),
              ),
              _AmountRow(
                label: strings.payment,
                amount: paymentLabel(strings, order.payment),
              ),
              _AmountRow(
                label: strings.total,
                amount: delivery ? strings.priceFrom(amount) : amount,
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => context.goNamed('account'),
          icon: const Icon(Icons.history),
          label: Text(strings.orderHistory),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => context.goNamed('menu'),
          child: Text(strings.viewMenu),
        ),
      ],
    );
  }
}

class _Options<T extends Enum> extends StatelessWidget {
  const _Options({
    required this.label,
    required this.labels,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final Map<T, String> labels;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 2),
          Wrap(
            spacing: 8,
            runSpacing: 0,
            children: [
              for (final entry in labels.entries)
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(entry.value),
                  selected: value == entry.key,
                  onSelected: (_) => onChanged(entry.key),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.label, required this.amount, this.style});

  final String label;
  final String amount;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(amount, textAlign: TextAlign.end, style: style),
        ),
      ],
    );
  }
}
