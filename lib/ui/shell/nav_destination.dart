import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum AppDestination { home, history, stats, settings }

extension AppDestinationDetails on AppDestination {
  String get label => switch (this) {
    AppDestination.home => 'BERANDA',
    AppDestination.history => 'RIWAYAT',
    AppDestination.stats => 'STATISTIK',
    AppDestination.settings => 'PENGATURAN',
  };

  String get route => switch (this) {
    AppDestination.home => '/',
    AppDestination.history => '/riwayat',
    AppDestination.stats => '/statistik',
    AppDestination.settings => '/pengaturan',
  };

  IconData get icon => switch (this) {
    AppDestination.home => LucideIcons.house,
    AppDestination.history => LucideIcons.receiptText,
    AppDestination.stats => LucideIcons.chartNoAxesColumnIncreasing,
    AppDestination.settings => LucideIcons.settings2,
  };
}
