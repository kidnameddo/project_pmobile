import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/ml/balance_forecaster.dart';

void main() {
  test('projects steady spending to the exact run-out date', () {
    final result = forecast(
      allowanceRp: 10000,
      spends: [for (var day = 1; day <= 5; day++) _spend(day, 1000)],
      cycleStart: DateTime(2026, 12, 1),
      nextAllowance: DateTime(2026, 12, 10),
      now: DateTime(2026, 12, 5, 15, 30),
    );

    expect(result.status, ForecastStatus.safe);
    expect(result.spentSoFarRp, 5000);
    expect(result.remainingRp, 5000);
    expect(result.projectedDailyBurnRp, 1000);
    expect(result.runOutDate, DateTime(2026, 12, 10));
  });

  test('accelerating spending runs out earlier than the average rate', () {
    final result = forecast(
      allowanceRp: 4000,
      spends: [_spend(1, 100), _spend(2, 200), _spend(3, 300), _spend(4, 400)],
      cycleStart: DateTime(2026, 12, 1),
      nextAllowance: DateTime(2027, 1, 1),
      now: DateTime(2026, 12, 4),
    );
    final averageRateDate = DateTime(2026, 12, 4).add(
      Duration(days: (result.remainingRp / (result.spentSoFarRp / 4)).floor()),
    );

    expect(result.runOutDate?.isBefore(averageRateDate), isTrue);
  });

  test('zero spending is insufficient and retains current budget values', () {
    final result = forecast(
      allowanceRp: 1000,
      spends: const [],
      cycleStart: DateTime(2026, 12, 1),
      nextAllowance: DateTime(2026, 12, 10),
      now: DateTime(2026, 12, 3),
    );

    expect(result.status, ForecastStatus.insufficient);
    expect(result.spentSoFarRp, 0);
    expect(result.remainingRp, 1000);
    expect(result.safeDailyBudgetRp, 142);
    expect(result.runOutDate, isNull);
  });

  test('fewer than three distinct spending days is insufficient', () {
    final result = forecast(
      allowanceRp: 1000,
      spends: [_spend(1, 100), _spend(1, 25), _spend(3, 100)],
      cycleStart: DateTime(2026, 12, 1),
      nextAllowance: DateTime(2026, 12, 10),
      now: DateTime(2026, 12, 3),
    );

    expect(result.status, ForecastStatus.insufficient);
    expect(result.runOutDate, isNull);
  });

  test('overspending is dangerous and never projects a past date', () {
    final result = forecast(
      allowanceRp: 1000,
      spends: [_spend(1, 500), _spend(2, 500), _spend(3, 500)],
      cycleStart: DateTime(2026, 12, 1),
      nextAllowance: DateTime(2027, 1, 1),
      now: DateTime(2026, 12, 3),
    );

    expect(result.status, ForecastStatus.danger);
    expect(result.isOverspent, isTrue);
    expect(result.remainingRp, -500);
    expect(result.safeDailyBudgetRp, 0);
    expect(result.runOutDate, isNull);
  });

  test('an exactly exhausted allowance is marked overspent', () {
    final result = forecast(
      allowanceRp: 1500,
      spends: [_spend(1, 500), _spend(2, 500), _spend(3, 500)],
      cycleStart: DateTime(2026, 12, 1),
      nextAllowance: DateTime(2027, 1, 1),
      now: DateTime(2026, 12, 3),
    );

    expect(result.status, ForecastStatus.danger);
    expect(result.isOverspent, isTrue);
    expect(result.remainingRp, 0);
    expect(result.safeDailyBudgetRp, 0);
    expect(result.runOutDate, isNull);
  });

  test('classifies run-out on allowance day as safe', () {
    final result = _atAllowanceBoundary(
      allowanceRp: 800,
      nextAllowance: DateTime(2026, 12, 8),
    );

    expect(result.runOutDate, DateTime(2026, 12, 8));
    expect(result.status, ForecastStatus.safe);
  });

  test('classifies run-out three days before allowance as warning', () {
    final result = _atAllowanceBoundary(
      allowanceRp: 500,
      nextAllowance: DateTime(2026, 12, 8),
    );

    expect(result.runOutDate, DateTime(2026, 12, 5));
    expect(result.status, ForecastStatus.warning);
  });

  test('classifies run-out four days before allowance as danger', () {
    final result = _atAllowanceBoundary(
      allowanceRp: 400,
      nextAllowance: DateTime(2026, 12, 8),
    );

    expect(result.runOutDate, DateTime(2026, 12, 4));
    expect(result.status, ForecastStatus.danger);
  });

  test('empty days carry cumulative spending into the regression', () {
    final result = forecast(
      allowanceRp: 1000,
      spends: [_spend(1, 100), _spend(3, 100), _spend(5, 100)],
      cycleStart: DateTime(2026, 12, 1),
      nextAllowance: DateTime(2027, 1, 1),
      now: DateTime(2026, 12, 5),
    );

    expect(result.projectedDailyBurnRp, 50);
  });

  test('spending outside the current cycle and today is ignored', () {
    final result = forecast(
      allowanceRp: 1000,
      spends: [
        _spend(30, 10000, month: 11),
        _spend(1, 100),
        _spend(2, 100),
        _spend(3, 100),
        _spend(4, 90000),
      ],
      cycleStart: DateTime(2026, 12, 1),
      nextAllowance: DateTime(2027, 1, 1),
      now: DateTime(2026, 12, 3),
    );

    expect(result.spentSoFarRp, 300);
    expect(result.remainingRp, 700);
  });
}

Forecast _atAllowanceBoundary({
  required int allowanceRp,
  required DateTime nextAllowance,
}) => forecast(
  allowanceRp: allowanceRp,
  spends: [_spend(1, 100), _spend(2, 100), _spend(3, 100)],
  cycleStart: DateTime(2026, 12, 1),
  nextAllowance: nextAllowance,
  now: DateTime(2026, 12, 3),
);

DailySpend _spend(int day, int amountRp, {int month = 12}) =>
    DailySpend(date: DateTime(2026, month, day), amountRp: amountRp);
