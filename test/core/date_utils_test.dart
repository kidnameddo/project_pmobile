import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/core/date_utils.dart';

void main() {
  test('sentence dates use title-case month abbreviations', () {
    expect(formatSentenceDate(DateTime(2026, 12, 24)), '24 Des');
    expect(formatSentenceDate(DateTime(2027, 1, 1)), '1 Jan');
  });

  test('clamps day 31 in leap and common year February', () {
    expect(nextAllowanceDate(31, DateTime(2024, 2, 1)), DateTime(2024, 2, 29));
    expect(nextAllowanceDate(31, DateTime(2025, 2, 1)), DateTime(2025, 2, 28));
  });

  test('clamps day 30 and preserves day 31 in full-length months', () {
    expect(nextAllowanceDate(30, DateTime(2025, 4, 1)), DateTime(2025, 4, 30));
    expect(nextAllowanceDate(31, DateTime(2025, 1, 1)), DateTime(2025, 1, 31));
  });

  test('cycle start and next allowance use clamped dates', () {
    expect(cycleStart(31, DateTime(2024, 2, 20)), DateTime(2024, 1, 31));
    expect(nextAllowanceDate(31, DateTime(2024, 2, 20)), DateTime(2024, 2, 29));
    expect(cycleStart(31, DateTime(2025, 2, 20)), DateTime(2025, 1, 31));
    expect(nextAllowanceDate(31, DateTime(2025, 2, 20)), DateTime(2025, 2, 28));
  });
}
