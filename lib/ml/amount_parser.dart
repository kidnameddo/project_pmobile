class ParsedEntry {
  const ParsedEntry({required this.amountRp, required this.text});

  final int amountRp;
  final String text;
}

final RegExp _amountPattern = RegExp(
  r'(?<![\p{L}\p{N}_])(?:rp\s*)?(\d+(?:[.,]\d+)*)(?:\s*(rb|ribu|k|jt|juta)\b)?(?![\p{L}\p{N}_])',
  caseSensitive: false,
  unicode: true,
);

List<ParsedEntry> parseEntries(String input) {
  final amounts = [
    for (final match in _amountPattern.allMatches(input))
      if (_parseAmount(match) case final amount?)
        _AmountToken(match.start, match.end, amount),
  ];
  if (amounts.isEmpty) return const [];

  final segments = _splitSegments(input, amounts);
  if (segments.length > 1 &&
      segments.every((segment) => _hasAmount(segment, amounts))) {
    return List.unmodifiable([
      for (final segment in segments)
        ParsedEntry(
          amountRp: _sumAmounts(segment, amounts),
          text: _cleanText(input, segment.start, segment.end, amounts),
        ),
    ]);
  }

  return [
    ParsedEntry(
      amountRp: amounts.fold<int>(0, (total, token) => total + token.amountRp),
      text: _cleanText(input, 0, input.length, amounts),
    ),
  ];
}

String removeAmountTokens(String input) {
  final result = StringBuffer();
  var cursor = 0;
  for (final match in _amountPattern.allMatches(input)) {
    if (_parseAmount(match) == null) continue;
    result
      ..write(input.substring(cursor, match.start))
      ..write(' ');
    cursor = match.end;
  }
  result.write(input.substring(cursor));
  return result.toString();
}

int? _parseAmount(RegExpMatch match) {
  final value = match.group(1);
  if (value == null) return null;

  final prefix = match.group(0)!.toLowerCase().startsWith('rp');
  final unit = match.group(2)?.toLowerCase();
  final digits = value.replaceAll(RegExp(r'\D'), '');
  if (unit == null && !prefix && digits.length < 4) return null;

  final multiplier = switch (unit) {
    'rb' || 'ribu' || 'k' => 1000,
    'jt' || 'juta' => 1000000,
    _ => 1,
  };
  final separators = RegExp(r'[.,]').allMatches(value).length;
  if (unit != null && separators > 0) {
    if (separators != 1) return null;
    final parts = value.split(RegExp(r'[.,]'));
    if (parts.length != 2 || parts[0].isEmpty || parts[1].isEmpty) {
      return null;
    }
    final whole = int.tryParse(parts[0]);
    final fraction = int.tryParse(parts[1]);
    if (whole == null || fraction == null) return null;
    return whole * multiplier +
        fraction * multiplier ~/ _powerOfTen(parts[1].length);
  }

  if (unit == null && separators > 0) {
    final parts = value.split(RegExp(r'[.,]'));
    if (parts.first.isEmpty ||
        parts.first.length > 3 ||
        parts.skip(1).any((part) => part.length != 3)) {
      return null;
    }
    return int.tryParse(parts.join());
  }

  final number = int.tryParse(value);
  return number == null ? null : number * multiplier;
}

int _powerOfTen(int exponent) {
  var result = 1;
  for (var index = 0; index < exponent; index++) {
    result *= 10;
  }
  return result;
}

List<_Segment> _splitSegments(String input, List<_AmountToken> amounts) {
  final segments = <_Segment>[];
  var start = 0;
  var amountIndex = 0;

  for (var index = 0; index < input.length; index++) {
    while (amountIndex < amounts.length && amounts[amountIndex].end <= index) {
      amountIndex++;
    }
    final insideAmount =
        amountIndex < amounts.length &&
        amounts[amountIndex].start <= index &&
        index < amounts[amountIndex].end;
    final character = input[index];
    final isSeparator =
        character == '+' ||
        character == ';' ||
        character == '\n' ||
        character == '\r' ||
        (character == ',' && !insideAmount);
    if (!isSeparator) continue;

    segments.add(_Segment(start, index));
    if (character == '\r' &&
        index + 1 < input.length &&
        input[index + 1] == '\n') {
      index++;
    }
    start = index + 1;
  }
  segments.add(_Segment(start, input.length));
  return segments;
}

bool _hasAmount(_Segment segment, List<_AmountToken> amounts) => amounts.any(
  (amount) => amount.start >= segment.start && amount.end <= segment.end,
);

int _sumAmounts(_Segment segment, List<_AmountToken> amounts) => amounts
    .where(
      (amount) => amount.start >= segment.start && amount.end <= segment.end,
    )
    .fold<int>(0, (total, amount) => total + amount.amountRp);

String _cleanText(
  String input,
  int start,
  int end,
  List<_AmountToken> amounts,
) {
  final result = StringBuffer();
  var cursor = start;
  for (final amount in amounts) {
    if (amount.start < start || amount.end > end) continue;
    result
      ..write(input.substring(cursor, amount.start))
      ..write(' ');
    cursor = amount.end;
  }
  result.write(input.substring(cursor, end));
  return result.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

class _AmountToken {
  const _AmountToken(this.start, this.end, this.amountRp);

  final int start;
  final int end;
  final int amountRp;
}

class _Segment {
  const _Segment(this.start, this.end);

  final int start;
  final int end;
}
