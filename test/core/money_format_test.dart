import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/core/money_format.dart';

void main() {
  test('formats rupiah without decimals', () {
    expect(formatMoney(18000), 'Rp18.000');
    expect(formatMoney(0), 'Rp0');
    expect(formatMoney(-70000), '-Rp70.000');
  });

  test('formats compact rupiah with Indonesian units', () {
    expect(formatRupiahCompact(0), '0');
    expect(formatRupiahCompact(500), '500');
    expect(formatRupiahCompact(1000), '1rb');
    expect(formatRupiahCompact(1500), '1,5rb');
    expect(formatRupiahCompact(50000), '50rb');
    expect(formatRupiahCompact(222000), '222rb');
    expect(formatRupiahCompact(1000000), '1jt');
    expect(formatRupiahCompact(1500000), '1,5jt');
    expect(formatRupiahCompact(2240000), '2,2jt');
    expect(formatRupiahCompact(-70000), '-70rb');
    expect(formatRupiahCompact(999999), '1jt');
  });
}
