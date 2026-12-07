import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Spacing.controlGap),
    child: Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.sectionTitle(),
    ),
  );
}
