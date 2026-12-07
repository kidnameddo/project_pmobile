import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/features/insights/domain/chart_axis_ticks.dart';

void main() {
  test('keeps chart ticks integral and within three to five intervals', () {
    for (final maximum in [0, 1, 7, 9, 10, 12, 100000, 999999, 1500000]) {
      for (final allowance in [0, 50000]) {
        final ticks = calculateChartAxisTicks(
          dataMaximumRp: maximum,
          allowanceRp: allowance,
        );

        expect(ticks.maximumRp, greaterThanOrEqualTo(maximum));
        expect(ticks.maximumRp, greaterThanOrEqualTo(allowance));
        expect(ticks.maximumRp % ticks.intervalRp, 0);
        expect(ticks.intervalRp, greaterThan(0));
        expect(ticks.intervalCount, inInclusiveRange(3, 5));
      }
    }
  });
}
