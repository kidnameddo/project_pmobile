import 'dart:math' as math;

class DailySpend {
  const DailySpend({required this.date, required this.amountRp});

  final DateTime date;
  final int amountRp;
}

class Forecast {
  const Forecast({
    required this.status,
    required this.spentSoFarRp,
    required this.remainingRp,
    required this.projectedDailyBurnRp,
    required this.safeDailyBudgetRp,
    required this.runOutDate,
    required this.nextAllowance,
    required this.isOverspent,
  });

  const Forecast.insufficient({
    this.spentSoFarRp = 0,
    this.remainingRp = 0,
    this.safeDailyBudgetRp = 0,
    this.nextAllowance,
  }) : status = ForecastStatus.insufficient,
       projectedDailyBurnRp = 0,
       runOutDate = null,
       isOverspent = false;

  final ForecastStatus status;
  final int spentSoFarRp;
  final int remainingRp;
  final int projectedDailyBurnRp;
  final int safeDailyBudgetRp;
  final DateTime? runOutDate;
  final DateTime? nextAllowance;
  final bool isOverspent;
}

enum ForecastStatus { safe, warning, danger, insufficient }

Forecast forecast({
  required int allowanceRp,
  required List<DailySpend> spends,
  required DateTime cycleStart,
  required DateTime nextAllowance,
  required DateTime now,
}) {
  final startDay = _localDate(cycleStart);
  final today = _localDate(now);
  final allowanceDay = _localDate(nextAllowance);
  final dailyTotals = <DateTime, int>{};

  for (final spend in spends) {
    final day = _localDate(spend.date);
    if (day.isBefore(startDay) || day.isAfter(today)) continue;
    dailyTotals.update(
      day,
      (amount) => amount + spend.amountRp,
      ifAbsent: () => spend.amountRp,
    );
  }

  final spentSoFar = dailyTotals.values.fold<int>(
    0,
    (sum, amount) => sum + amount,
  );
  final remaining = allowanceRp - spentSoFar;
  final daysUntilAllowance = math.max(1, _daysBetween(today, allowanceDay));
  final safeDailyBudget = remaining <= 0 ? 0 : remaining ~/ daysUntilAllowance;
  final dataDays = dailyTotals.values.where((amount) => amount > 0).length;
  final projectedBurn = dataDays < 3
      ? 0.0
      : _projectedDailyBurn(
          dailyTotals: dailyTotals,
          cycleStart: startDay,
          today: today,
        );
  final projectedBurnRp = projectedBurn > 0 ? projectedBurn.round() : 0;

  if (remaining <= 0) {
    return Forecast(
      status: ForecastStatus.danger,
      spentSoFarRp: spentSoFar,
      remainingRp: remaining,
      projectedDailyBurnRp: projectedBurnRp,
      safeDailyBudgetRp: 0,
      runOutDate: null,
      nextAllowance: allowanceDay,
      isOverspent: true,
    );
  }

  if (dataDays < 3) {
    return Forecast.insufficient(
      spentSoFarRp: spentSoFar,
      remainingRp: remaining,
      safeDailyBudgetRp: safeDailyBudget,
      nextAllowance: allowanceDay,
    );
  }

  if (projectedBurn <= 0) {
    return Forecast(
      status: ForecastStatus.safe,
      spentSoFarRp: spentSoFar,
      remainingRp: remaining,
      projectedDailyBurnRp: 0,
      safeDailyBudgetRp: safeDailyBudget,
      runOutDate: null,
      nextAllowance: allowanceDay,
      isOverspent: false,
    );
  }

  final daysLeft = remaining / projectedBurn;
  final runOutDate = DateTime(
    today.year,
    today.month,
    today.day + daysLeft.floor(),
  );
  final status = !runOutDate.isBefore(allowanceDay)
      ? ForecastStatus.safe
      : _daysBetween(runOutDate, allowanceDay) <= 3
      ? ForecastStatus.warning
      : ForecastStatus.danger;

  return Forecast(
    status: status,
    spentSoFarRp: spentSoFar,
    remainingRp: remaining,
    projectedDailyBurnRp: projectedBurnRp,
    safeDailyBudgetRp: safeDailyBudget,
    runOutDate: runOutDate,
    nextAllowance: allowanceDay,
    isOverspent: false,
  );
}

double _projectedDailyBurn({
  required Map<DateTime, int> dailyTotals,
  required DateTime cycleStart,
  required DateTime today,
}) {
  final numberOfDays = _daysBetween(cycleStart, today) + 1;
  if (numberOfDays <= 0) return 0;

  final points = <(double, double)>[];
  var cumulative = 0;
  for (var dayIndex = 0; dayIndex < numberOfDays; dayIndex++) {
    final day = DateTime(
      cycleStart.year,
      cycleStart.month,
      cycleStart.day + dayIndex,
    );
    cumulative += dailyTotals[day] ?? 0;
    points.add((dayIndex.toDouble(), cumulative.toDouble()));
  }

  final meanX =
      points.fold<double>(0, (sum, point) => sum + point.$1) / points.length;
  final meanY =
      points.fold<double>(0, (sum, point) => sum + point.$2) / points.length;
  var numerator = 0.0;
  var denominator = 0.0;
  for (final point in points) {
    final deltaX = point.$1 - meanX;
    numerator += deltaX * (point.$2 - meanY);
    denominator += deltaX * deltaX;
  }
  return denominator == 0 ? 0 : numerator / denominator;
}

DateTime _localDate(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

int _daysBetween(DateTime start, DateTime end) => DateTime.utc(
  end.year,
  end.month,
  end.day,
).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
