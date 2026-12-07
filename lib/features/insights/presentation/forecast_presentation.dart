import 'package:kasku/core/date_utils.dart';
import 'package:kasku/core/money_format.dart';
import 'package:kasku/ml/balance_forecaster.dart';
import 'package:kasku/ui/widgets/app_tag.dart';

AppTagTone forecastTagTone(ForecastStatus status) => switch (status) {
  ForecastStatus.safe => AppTagTone.info,
  ForecastStatus.warning => AppTagTone.warning,
  ForecastStatus.danger => AppTagTone.danger,
  ForecastStatus.insufficient => AppTagTone.info,
};

String forecastStatusLabel(ForecastStatus status) => switch (status) {
  ForecastStatus.safe => 'AMAN',
  ForecastStatus.warning => 'WASPADA',
  ForecastStatus.danger => 'BAHAYA',
  ForecastStatus.insufficient => 'PROYEKSI',
};

String forecastMessage(Forecast forecast) {
  final runOut = forecast.runOutDate;
  final nextAllowance = forecast.nextAllowance;
  if (forecast.isOverspent) {
    final overspentRp = -forecast.remainingRp;
    return overspentRp == 0
        ? 'Uang sakumu sudah habis.'
        : 'Uang sakumu sudah habis, kelebihan ${formatMoney(overspentRp)}.';
  }
  if (forecast.status == ForecastStatus.insufficient) {
    return 'Catat pengeluaran di 3 hari berbeda supaya proyeksi muncul.';
  }
  if (forecast.status == ForecastStatus.safe) {
    return nextAllowance == null
        ? 'Uangmu aman sampai uang saku masuk.'
        : 'Uangmu aman sampai uang saku masuk tanggal ${formatSentenceDate(nextAllowance)}.';
  }
  if (runOut == null || nextAllowance == null) {
    return 'Catat pengeluaran di 3 hari berbeda supaya proyeksi muncul.';
  }
  final daysBeforeAllowance = nextAllowance.difference(runOut).inDays;
  return 'Uangmu diperkirakan habis tanggal ${formatSentenceDate(runOut)}, $daysBeforeAllowance hari sebelum uang saku masuk.';
}
