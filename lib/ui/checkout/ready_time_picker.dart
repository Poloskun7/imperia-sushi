import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoDatePicker,
        CupertinoDatePickerMode,
        CupertinoTheme,
        CupertinoThemeData;
import 'package:material_ui/material_ui.dart';

import '../../domain/models/checkout_draft.dart';
import '../../l10n/generated/app_localizations.dart';

Future<DateTime?> pickReadyTime(BuildContext context, DateTime? readyAt) {
  final strings = AppLocalizations.of(context)!;
  final theme = Theme.of(context);
  final now = DateTime.now();
  final wallTime = CheckoutDraft.yerevanWallTime(now);
  final nextMinute = DateTime(
    wallTime.year,
    wallTime.month,
    wallTime.day,
    wallTime.hour,
    wallTime.minute,
  ).add(const Duration(minutes: 1));

  DateTime toInstant(DateTime value) =>
      CheckoutDraft.readyAtInUtc(value, value.hour, value.minute);

  final todayOpening = DateTime(
    wallTime.year,
    wallTime.month,
    wallTime.day,
    11,
  );
  final tomorrowOpening = DateTime(
    wallTime.year,
    wallTime.month,
    wallTime.day + 1,
    11,
  );
  final first = nextMinute.isBefore(todayOpening)
      ? todayOpening
      : CheckoutDraft.isValidReadyTime(toInstant(nextMinute), now)
      ? nextMinute
      : tomorrowOpening;
  final last = DateTime(first.year + 1, first.month, first.day, 23);
  final previous = readyAt == null
      ? null
      : CheckoutDraft.yerevanWallTime(readyAt);
  var selection = previous == null
      ? first
      : DateTime(
          previous.year,
          previous.month,
          previous.day,
          previous.hour,
          previous.minute,
        );
  if (selection.isBefore(first) || selection.isAfter(last)) selection = first;
  final initial = selection;

  return showModalBottomSheet<DateTime>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 620),
    builder: (context) => StatefulBuilder(
      builder: (context, setSheetState) {
        final instant = toInstant(selection);
        final valid = CheckoutDraft.isValidReadyTime(instant, DateTime.now());
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(strings.chooseTime, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(strings.yerevanTime, style: theme.textTheme.bodySmall),
                SizedBox(
                  height: 210,
                  child: CupertinoTheme(
                    data: CupertinoThemeData(
                      brightness: Brightness.dark,
                      primaryColor: theme.colorScheme.primary,
                    ),
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.dateAndTime,
                      use24hFormat: true,
                      initialDateTime: initial,
                      minimumDate: first,
                      maximumDate: last,
                      onDateTimeChanged: (value) =>
                          setSheetState(() => selection = value),
                    ),
                  ),
                ),
                if (!valid) Text(strings.invalidTime),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(strings.close),
                    ),
                    FilledButton(
                      onPressed: valid
                          ? () => Navigator.of(context).pop(instant)
                          : null,
                      child: Text(strings.confirmTime),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
