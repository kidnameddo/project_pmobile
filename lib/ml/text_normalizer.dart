import 'amount_parser.dart';

const Map<String, String> slangMap = {
  'gofood': 'makan',
  'grabfood': 'makan',
  'shopeefood': 'makan',
  'mcd': 'makan',
  'janjiw': 'kopi',
  'kopken': 'kopi',
  'grab': 'ojol',
  'gojek': 'ojol',
  'gocar': 'ojol',
  'maxim': 'ojol',
  'indrive': 'ojol',
  'shopee': 'belanja',
  'tokopedia': 'belanja',
  'tokped': 'belanja',
  'lazada': 'belanja',
  'netflix': 'hiburan',
  'spotify': 'musik',
  'indomaret': 'minimarket',
  'alfamart': 'minimarket',
  'ovo': 'bayar',
  'gopay': 'bayar',
  'dana': 'bayar',
};

final RegExp _currencyWords = RegExp(
  r'\b(?:rp|rb|ribu|k|jt|juta)\b',
  caseSensitive: false,
);
final RegExp _nonLetters = RegExp(r'[^a-z]+');

List<String> normalizeText(String input) {
  final withoutAmounts = removeAmountTokens(input.toLowerCase());
  final withoutCurrency = withoutAmounts.replaceAll(_currencyWords, ' ');
  final tokens = withoutCurrency
      .replaceAll(_nonLetters, ' ')
      .split(RegExp(r'\s+'))
      .where((token) => token.length >= 2)
      .map((token) => slangMap[token] ?? token)
      .toList(growable: false);
  return List.unmodifiable(tokens);
}

List<String> extractFeatures(List<String> tokens) => List.unmodifiable([
  ...tokens,
  for (var index = 0; index + 1 < tokens.length; index++)
    '${tokens[index]} ${tokens[index + 1]}',
]);
