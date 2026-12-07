import 'package:intl/intl.dart';

String formatMoney(int amountRp) {
  final sign = amountRp < 0 ? '-' : '';
  final formattedAmount = NumberFormat.decimalPattern('id_ID')
      .format(amountRp.abs());
  return '${sign}Rp$formattedAmount';
}

String formatRupiahCompact(int amountRp) {
  final absoluteAmount = amountRp.abs();
  if (absoluteAmount < 1000) return amountRp.toString();

  var divisor = absoluteAmount < 1000000 ? 1000 : 1000000;
  var unit = divisor == 1000 ? 'rb' : 'jt';
  var tenths = _roundTenths(absoluteAmount, divisor);
  if (divisor == 1000 && tenths >= 10000) {
    divisor = 1000000;
    unit = 'jt';
    tenths = _roundTenths(absoluteAmount, divisor);
  }

  final whole = tenths ~/ 10;
  final decimal = tenths % 10;
  final amount = decimal == 0 ? '$whole' : '$whole,$decimal';
  final sign = amountRp < 0 ? '-' : '';
  return '$sign$amount$unit';
}

int _roundTenths(int amount, int divisor) =>
    (amount ~/ divisor) * 10 +
    ((amount % divisor) * 10 + divisor ~/ 2) ~/ divisor;
