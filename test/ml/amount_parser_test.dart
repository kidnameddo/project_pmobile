import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/ml/amount_parser.dart';

void main() {
  test('recognizes supported rupiah amount forms', () {
    final examples = <String, int>{
      'geprek 18rb': 18000,
      'geprek 18 rb': 18000,
      'geprek 18ribu': 18000,
      'geprek 18k': 18000,
      'geprek 18.000': 18000,
      'geprek 18000': 18000,
      'rp 18.000 geprek': 18000,
      'RP18000 geprek': 18000,
      'kopi 1,5jt': 1500000,
      'kopi 1.5 juta': 1500000,
      'kos 2jt': 2000000,
      'kopi 7,5rb': 7500,
      'beras 1.500': 1500,
    };

    for (final example in examples.entries) {
      expect(parseEntries(example.key).single.amountRp, example.value);
    }
  });

  test('uses digit length and unit word boundaries', () {
    expect(parseEntries('2 potong').isEmpty, isTrue);
    expect(parseEntries('2 kopi 20rb').single.amountRp, 20000);
    expect(parseEntries('2 kg beras 30rb').single.amountRp, 30000);
    expect(parseEntries('kopi 2 rb').single.amountRp, 2000);
    expect(parseEntries('kopi 2rbx').isEmpty, isTrue);
  });

  test('does not split separators inside decimal or grouped amounts', () {
    expect(parseEntries('kos 1,5jt').single.amountRp, 1500000);
    expect(parseEntries('beli 18.000').single.amountRp, 18000);
  });

  test('splits only when every segment has a nominal', () {
    expect(_values('geprek 15rb, es teh 5rb'), [
      (15000, 'geprek'),
      (5000, 'es teh'),
    ]);
    expect(_values('geprek 15rb + es teh 5rb'), [
      (15000, 'geprek'),
      (5000, 'es teh'),
    ]);
    expect(_values('kopi 8rb; roti 6rb'), [(8000, 'kopi'), (6000, 'roti')]);
    expect(_values('sarapan 12rb\nbus 6rb'), [
      (12000, 'sarapan'),
      (6000, 'bus'),
    ]);
    expect(_values('geprek + es teh 18rb'), [(18000, 'geprek + es teh')]);
  });

  test('sums amounts in an unsplittable entry and cleans its text', () {
    expect(_values('  beli kopi 5rb sama roti 10rb  '), [
      (15000, 'beli kopi sama roti'),
    ]);
    expect(_values('   18rb   '), [(18000, '')]);
  });

  test('returns an empty list when there is no amount', () {
    expect(parseEntries('makan nasi dan es teh'), isEmpty);
  });
}

List<(int, String)> _values(String input) => [
  for (final entry in parseEntries(input)) (entry.amountRp, entry.text),
];
