import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/palette.dart';

abstract final class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    const shape = RoundedRectangleBorder(borderRadius: BorderRadius.zero);

    return base.copyWith(
      colorScheme: const ColorScheme.dark(
        primary: Palette.accent,
        onPrimary: Palette.bg,
        secondary: Palette.accent,
        onSecondary: Palette.bg,
        surface: Palette.surface,
        onSurface: Palette.text,
        error: Palette.red,
        onError: Palette.bg,
      ),
      scaffoldBackgroundColor: Palette.bg,
      canvasColor: Palette.bg,
      dividerColor: Palette.line,
      textTheme: base.textTheme.apply(
        fontFamily: GoogleFonts.inter().fontFamily,
        bodyColor: Palette.text,
        displayColor: Palette.text,
      ),
      splashFactory: NoSplash.splashFactory,
      cardTheme: const CardThemeData(
        color: Palette.surface,
        elevation: 0,
        shape: shape,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shape: shape,
          splashFactory: NoSplash.splashFactory,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          shape: shape,
          splashFactory: NoSplash.splashFactory,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: shape,
          splashFactory: NoSplash.splashFactory,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: shape,
          splashFactory: NoSplash.splashFactory,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Palette.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.zero),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Palette.line),
          borderRadius: BorderRadius.zero,
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Palette.lineStrong),
          borderRadius: BorderRadius.zero,
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Palette.red),
          borderRadius: BorderRadius.zero,
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Palette.red),
          borderRadius: BorderRadius.zero,
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Palette.surface,
        elevation: 0,
        shape: shape,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Palette.surface,
        elevation: 0,
        shape: shape,
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: Palette.surface,
        elevation: 0,
        side: BorderSide(color: Palette.line),
        shape: shape,
      ),
    );
  }
}
