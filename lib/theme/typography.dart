import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';

abstract final class AppTypography {
  static final TextStyle wordmark = GoogleFonts.syncopate(
    fontSize: Spacing.fontWordmark,
    fontWeight: FontWeight.w700,
    letterSpacing: Spacing.wordmarkLetterSpacing,
    color: Palette.text,
  );

  static TextStyle cellTitle({double size = Spacing.fontCellTitle}) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: Spacing.headingLetterSpacing,
        color: Palette.text,
      );

  static TextStyle sectionTitle({Color color = Palette.text}) =>
      GoogleFonts.inter(
        fontSize: Spacing.fontSectionTitle,
        fontWeight: FontWeight.w700,
        letterSpacing: Spacing.headingLetterSpacing,
        color: color,
      );

  static TextStyle rowTitle({Color color = Palette.text}) => GoogleFonts.inter(
    fontSize: Spacing.fontRowTitle,
    fontWeight: FontWeight.w600,
    letterSpacing: Spacing.headingLetterSpacing,
    color: color,
  );

  static TextStyle body({Color color = Palette.text}) =>
      GoogleFonts.inter(fontSize: Spacing.fontBody, color: color);

  static TextStyle mono({
    double size = Spacing.fontMonoDefault,
    FontWeight weight = FontWeight.w400,
    Color color = Palette.text,
  }) => GoogleFonts.jetBrainsMono(
    fontSize: size,
    fontWeight: weight,
    letterSpacing: Spacing.labelLetterSpacing,
    color: color,
  );

  static TextStyle label({Color color = Palette.muted}) =>
      mono(size: Spacing.fontMonoTag, color: color);

  static TextStyle button({Color color = Palette.text}) =>
      mono(size: Spacing.fontMonoButton, weight: FontWeight.w600, color: color);

  static TextStyle amount({
    double size = Spacing.fontAmountRow,
    Color color = Palette.text,
  }) => GoogleFonts.jetBrainsMono(
    fontSize: size,
    fontWeight: FontWeight.w600,
    fontFeatures: const [FontFeature.tabularFigures()],
    color: color,
  );
}
