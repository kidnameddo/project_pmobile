const _shortMonths = [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MEI',
  'JUN',
  'JUL',
  'AGU',
  'SEP',
  'OKT',
  'NOV',
  'DES',
];

const _longMonths = [
  'JANUARI',
  'FEBRUARI',
  'MARET',
  'APRIL',
  'MEI',
  'JUNI',
  'JULI',
  'AGUSTUS',
  'SEPTEMBER',
  'OKTOBER',
  'NOVEMBER',
  'DESEMBER',
];

String formatShortDate(DateTime date) =>
    '${date.day} ${_shortMonths[date.month - 1]}';

String formatSentenceDate(DateTime date) {
  final month = _shortMonths[date.month - 1];
  return '${date.day} ${month[0]}${month.substring(1).toLowerCase()}';
}

String formatMonth(DateTime date) =>
    '${_longMonths[date.month - 1]} ${date.year}';

DateTime cycleStart(int cycleStartDay, DateTime now) {
  final currentMonthDay = _dayInMonth(now.year, now.month, cycleStartDay);
  final startMonth = now.day >= currentMonthDay ? now.month : now.month - 1;
  final year = startMonth < 1 ? now.year - 1 : now.year;
  final month = startMonth < 1 ? 12 : startMonth;
  return DateTime(year, month, _dayInMonth(year, month, cycleStartDay));
}

DateTime nextAllowanceDate(int cycleStartDay, DateTime now) {
  final currentMonthDay = _dayInMonth(now.year, now.month, cycleStartDay);
  final allowanceMonth = now.day < currentMonthDay ? now.month : now.month + 1;
  final year = allowanceMonth > 12 ? now.year + 1 : now.year;
  final month = allowanceMonth > 12 ? 1 : allowanceMonth;
  return DateTime(year, month, _dayInMonth(year, month, cycleStartDay));
}

int _dayInMonth(int year, int month, int requestedDay) {
  if (requestedDay < 1 || requestedDay > 31) {
    throw ArgumentError.value(requestedDay, 'requestedDay');
  }
  final lastDay = DateTime(year, month + 1, 0).day;
  return requestedDay > lastDay ? lastDay : requestedDay;
}
