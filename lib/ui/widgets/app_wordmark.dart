import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/typography.dart';

class AppWordmark extends StatelessWidget {
  const AppWordmark({super.key});

  @override
  Widget build(BuildContext context) =>
      Text('KASKU', style: AppTypography.wordmark);
}
