import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/ml/category.dart';

extension CategoryPresentation on Category {
  String get label => switch (this) {
    Category.food => 'MAKAN',
    Category.transport => 'TRANSPORT',
    Category.housing => 'KOS & TAGIHAN',
    Category.shopping => 'BELANJA',
    Category.entertainment => 'HIBURAN',
    Category.education => 'KULIAH',
    Category.health => 'KESEHATAN',
    Category.other => 'LAINNYA',
  };

  IconData get icon => switch (this) {
    Category.food => LucideIcons.utensils,
    Category.transport => LucideIcons.bus,
    Category.housing => LucideIcons.house,
    Category.shopping => LucideIcons.shoppingBag,
    Category.entertainment => LucideIcons.film,
    Category.education => LucideIcons.bookOpen,
    Category.health => LucideIcons.heartPulse,
    Category.other => LucideIcons.ellipsis,
  };
}

Category? categoryFromLabel(String label) {
  for (final category in Category.values) {
    if (category.label == label) return category;
  }
  return null;
}
