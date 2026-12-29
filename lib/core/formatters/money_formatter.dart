import 'package:intl/intl.dart';

import '../money.dart';

String formatMoney(Money money, {String locale = 'es'}) {
  final sign = money.minorAmount.isNegative ? '-' : '';
  final absolute = money.minorAmount.abs();
  final major = absolute ~/ 100;
  final minor = absolute % 100;
  final majorText = NumberFormat.decimalPattern(locale).format(major);
  final symbol = money.currency == Currency.cup ? 'CUP' : 'USD';

  return '$sign$majorText.${minor.toString().padLeft(2, '0')} $symbol';
}
