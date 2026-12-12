import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

String formatAmd(BuildContext context, int amount) {
  final locale = Localizations.localeOf(context).languageCode;
  return '${NumberFormat.decimalPattern(locale).format(amount)} ֏';
}
