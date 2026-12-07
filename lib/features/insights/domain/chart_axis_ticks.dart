import 'dart:math' as math;

class ChartAxisTicks {
  const ChartAxisTicks({required this.maximumRp, required this.intervalRp});

  final int maximumRp;
  final int intervalRp;

  int get intervalCount => maximumRp ~/ intervalRp;
}

ChartAxisTicks calculateChartAxisTicks({
  required int dataMaximumRp,
  required int allowanceRp,
}) {
  final observedMaximum = dataMaximumRp > allowanceRp
      ? dataMaximumRp
      : allowanceRp;
  final maximum = observedMaximum < 3 ? 3 : observedMaximum;
  var interval = _niceStepAtLeast(maximum / 4);
  var axisMaximum = _roundUp(maximum, interval);
  var intervalCount = axisMaximum ~/ interval;

  if (intervalCount < 3) {
    interval = _niceStepBelow(interval);
    axisMaximum = _roundUp(maximum, interval);
    intervalCount = axisMaximum ~/ interval;
  }
  while (intervalCount > 5) {
    interval = _niceStepAbove(interval);
    axisMaximum = _roundUp(maximum, interval);
    intervalCount = axisMaximum ~/ interval;
  }

  return ChartAxisTicks(maximumRp: axisMaximum, intervalRp: interval);
}

int _niceStepAtLeast(double target) {
  final exponent = math.max(0, (math.log(target) / math.ln10).floor()).toInt();
  for (
    var currentExponent = exponent;
    currentExponent <= 18;
    currentExponent++
  ) {
    final magnitude = math.pow(10, currentExponent).toInt();
    for (final multiplier in [1.0, 2.0, 2.5, 5.0, 10.0]) {
      final candidate = magnitude * multiplier;
      if (candidate >= target &&
          candidate >= 1 &&
          candidate == candidate.roundToDouble()) {
        return candidate.toInt();
      }
    }
  }
  return math.pow(10, 18).toInt();
}

int _niceStepBelow(int step) {
  var previous = 1;
  final maxExponent = (math.log(step) / math.ln10).floor();
  for (var exponent = 0; exponent <= maxExponent; exponent++) {
    final magnitude = math.pow(10, exponent).toInt();
    for (final multiplier in [1.0, 2.0, 2.5, 5.0, 10.0]) {
      final candidate = magnitude * multiplier;
      if (candidate < step &&
          candidate >= 1 &&
          candidate == candidate.roundToDouble() &&
          candidate > previous) {
        previous = candidate.toInt();
      }
    }
  }
  return previous;
}

int _niceStepAbove(int step) {
  for (var exponent = 0; exponent <= 18; exponent++) {
    final magnitude = math.pow(10, exponent).toInt();
    for (final multiplier in [1.0, 2.0, 2.5, 5.0, 10.0]) {
      final candidate = magnitude * multiplier;
      if (candidate > step &&
          candidate >= 1 &&
          candidate == candidate.roundToDouble()) {
        return candidate.toInt();
      }
    }
  }
  return math.pow(10, 18).toInt();
}

int _roundUp(int value, int interval) =>
    ((value + interval - 1) ~/ interval) * interval;
