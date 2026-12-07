import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:kasku/features/entry/domain/classifier_repository.dart';
import 'package:kasku/ml/category.dart';

const classifierSeedAssetPath = 'assets/seed/category_seed.json';

Future<List<ClassifierSeedExample>> loadClassifierSeedExamples({
  AssetBundle? bundle,
}) async => parseClassifierSeedExamples(
  await (bundle ?? rootBundle).loadString(classifierSeedAssetPath),
);

List<ClassifierSeedExample> parseClassifierSeedExamples(String source) {
  final decoded = jsonDecode(source);
  if (decoded is! List<Object?>) {
    throw const FormatException('Data seed kategori harus berupa list.');
  }

  return List.unmodifiable([
    for (final value in decoded)
      if (value is Map<String, Object?> &&
          value['text'] is String &&
          value['category'] is String)
        ClassifierSeedExample(
          text: value['text']! as String,
          category: Category.values.byName(value['category']! as String),
        )
      else
        throw const FormatException('Baris data seed kategori tidak valid.'),
  ]);
}
