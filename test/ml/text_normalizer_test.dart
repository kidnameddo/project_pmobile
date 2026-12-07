import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/ml/text_normalizer.dart';

void main() {
  test('lowercases and removes amounts and currency words', () {
    expect(normalizeText('Beli KOPI Rp 18.000 rb ribu jt juta'), [
      'beli',
      'kopi',
    ]);
  });

  test('drops tokens shorter than two letters', () {
    expect(normalizeText('a i kos x kampus'), ['kos', 'kampus']);
  });

  test('maps common student brands and slang', () {
    expect(
      normalizeText('GoFood GrabFood ShopeeFood Grab Gojek GoCar Maxim Shopee'),
      ['makan', 'makan', 'makan', 'ojol', 'ojol', 'ojol', 'ojol', 'belanja'],
    );
  });

  test('extracts unigrams and adjacent bigrams in order', () {
    expect(extractFeatures(['nasi', 'ayam', 'geprek']), [
      'nasi',
      'ayam',
      'geprek',
      'nasi ayam',
      'ayam geprek',
    ]);
  });
}
