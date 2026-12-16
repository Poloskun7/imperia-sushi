import '../../../domain/models/checkout_draft.dart';
import '../../../l10n/generated/app_localizations.dart';

String paymentLabel(AppLocalizations strings, Payment payment) =>
    switch (payment) {
      Payment.cardToCourier => strings.cardToCourier,
      Payment.cash => strings.cash,
      Payment.card => strings.card,
    };
