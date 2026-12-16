import 'package:flutter_test/flutter_test.dart';
import 'package:imperia_sushi/domain/models/checkout_draft.dart';

void main() {
  final now = DateTime.utc(2026, 12, 12, 6);
  const day = '2026-12-12';

  CheckoutDraft draft({
    Fulfillment fulfillment = Fulfillment.delivery,
    String address = 'Атояна, 80',
    ReadyWhen readyWhen = ReadyWhen.asap,
    DateTime? readyAt,
    String note = '',
    int cutlery = 1,
    Payment? payment,
  }) {
    return CheckoutDraft(
      fulfillment: fulfillment,
      payment: payment ?? fulfillment.cardPayment,
      readyWhen: readyWhen,
      cutlery: cutlery,
      address: address,
      note: note,
      readyAt: readyAt,
    );
  }

  test('delivery requires an address and carries a minimum fee', () {
    final delivery = draft(address: '  ');
    expect(delivery.validate(now), {CheckoutError.missingAddress});
    expect(delivery.minimumFeeAmd, 600);
    expect(draft().validate(now), isEmpty);
  });

  test('pickup permits empty address and zero cutlery', () {
    final pickup = draft(
      fulfillment: Fulfillment.pickup,
      address: '',
      cutlery: 0,
    );
    expect(pickup.validate(now), isEmpty);
    expect(pickup.minimumFeeAmd, 0);
  });

  test('accepts only the payment methods for the fulfillment', () {
    for (final fulfillment in Fulfillment.values) {
      for (final payment in Payment.values) {
        final errors = draft(
          fulfillment: fulfillment,
          payment: payment,
        ).validate(now);
        final allowed =
            payment == Payment.cash ||
            (fulfillment == Fulfillment.pickup
                ? payment == Payment.card
                : payment == Payment.cardToCourier);
        expect(errors, allowed ? isEmpty : {CheckoutError.invalidPayment});
      }
    }
  });

  test('checks the limits of the Yerevan service window', () {
    final date = DateTime.parse(day);
    DateTime slot(int hour, int minute) =>
        CheckoutDraft.readyAtInUtc(date, hour, minute);
    Set<CheckoutError> errorsAt(int hour, int minute) => draft(
      readyWhen: ReadyWhen.scheduled,
      readyAt: slot(hour, minute),
    ).validate(now);

    expect(slot(11, 0), DateTime.utc(2026, 12, 12, 7));
    expect(errorsAt(10, 59), {CheckoutError.invalidTime});
    expect(errorsAt(11, 0), isEmpty);
    expect(errorsAt(23, 0), isEmpty);
    expect(errorsAt(23, 1), {CheckoutError.invalidTime});
    expect(
      draft(
        readyWhen: ReadyWhen.scheduled,
        readyAt: slot(11, 0),
      ).validate(DateTime.utc(2026, 12, 12, 7)),
      {CheckoutError.invalidTime},
    );
  });

  test('counts comment length by visible characters', () {
    final emoji = List.filled(CheckoutDraft.noteLimit, '🍣').join();
    expect(draft(note: emoji).validate(now), isEmpty);
    expect(draft(note: '$emoji🍣').validate(now), {CheckoutError.noteTooLong});
  });
}
