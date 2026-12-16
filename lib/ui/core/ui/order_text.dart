import 'package:material_ui/material_ui.dart';

import '../../../domain/models/checkout_draft.dart';
import '../../../l10n/generated/app_localizations.dart';

String paymentLabel(AppLocalizations strings, Payment payment) =>
    switch (payment) {
      Payment.cardToCourier => strings.cardToCourier,
      Payment.cash => strings.cash,
      Payment.card => strings.card,
    };

String orderDateTime(BuildContext context, DateTime instant) {
  final material = MaterialLocalizations.of(context);
  final date = CheckoutDraft.yerevanWallTime(instant);
  final time = material.formatTimeOfDay(
    TimeOfDay.fromDateTime(date),
    alwaysUse24HourFormat: true,
  );
  return '${material.formatShortDate(date)} · $time';
}
