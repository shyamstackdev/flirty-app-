import 'package:flutter/material.dart';

/// Official Flirtly Brand Palette & Editorial Design System
class FlirtlyColors {
  FlirtlyColors._();

  // Approved Primary Palette (Prompt & PRD harmonized)
  static const Color burgundy = Color(0xFF722C42);
  static const Color deepBurgundy = Color(0xFF512335);
  static const Color softRose = Color(0xFFE8C7CC);
  static const Color warmCream = Color(0xFFFAF5EF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color primaryText = Color(0xFF292329);

  // Supporting Editorial Neutrals
  static const Color muted = Color(0xFF766A6D);
  static const Color paleRose = Color(0xFFF1E3E4);
  static const Color border = Color(0xFFE4D6D2);
  static const Color surfaceWarm = Color(0xFFF5EFE6);
  static const Color roseAccent = Color(0xFFD99AA8);
  static const Color success = Color(0xFF3F6B4E);
  static const Color warning = Color(0xFF9C6621);
  static const Color danger = Color(0xFF9E2A2B);

  // Dark Reading Theme
  static const Color darkBg = Color(0xFF1A1417);
  static const Color darkSurface = Color(0xFF251D21);
  static const Color darkCard = Color(0xFF2E2429);
  static const Color darkBorder = Color(0xFF42343B);
  static const Color darkText = Color(0xFFF4ECEE);
  static const Color darkMuted = Color(0xFFB5A4AA);
  static const Color darkRose = Color(0xFFD9A3AE);
}

class FlirtlyTypography {
  FlirtlyTypography._();

  /// Elegant serif family for literary content, quotes, poetry, headings
  static const String serifFamily = 'serif';

  /// Clean modern sans-serif for controls, metadata, dense UI
  static const String sansFamily = 'sans-serif';

  static TextStyle display({Color? color, double size = 32}) => TextStyle(
        fontFamily: serifFamily,
        fontSize: size,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.4,
        color: color,
      );

  static TextStyle title({Color? color, double size = 22}) => TextStyle(
        fontFamily: serifFamily,
        fontSize: size,
        fontWeight: FontWeight.w600,
        height: 1.28,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle section({Color? color, double size = 18}) => TextStyle(
        fontFamily: serifFamily,
        fontSize: size,
        fontWeight: FontWeight.w600,
        height: 1.32,
        color: color,
      );

  static TextStyle literary({
    Color? color,
    double size = 18,
    double height = 1.65,
    FontStyle style = FontStyle.normal,
    FontWeight weight = FontWeight.w400,
  }) =>
      TextStyle(
        fontFamily: serifFamily,
        fontSize: size,
        fontWeight: weight,
        fontStyle: style,
        height: height,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle body({Color? color, double size = 14.5, FontWeight weight = FontWeight.w400}) =>
      TextStyle(
        fontFamily: sansFamily,
        fontSize: size,
        fontWeight: weight,
        height: 1.55,
        color: color,
      );

  static TextStyle label({Color? color, double size = 12, FontWeight weight = FontWeight.w600}) =>
      TextStyle(
        fontFamily: sansFamily,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: 0.5,
        height: 1.3,
        color: color,
      );

  static TextStyle overline({Color? color}) => TextStyle(
        fontFamily: sansFamily,
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
        height: 1.2,
        color: color,
      );
}

class FlirtlyTheme {
  FlirtlyTheme._();

  static ThemeData light() {
    final scheme = ColorScheme(
      brightness: Brightness.light,
      primary: FlirtlyColors.burgundy,
      onPrimary: FlirtlyColors.white,
      primaryContainer: FlirtlyColors.paleRose,
      onPrimaryContainer: FlirtlyColors.deepBurgundy,
      secondary: FlirtlyColors.softRose,
      onSecondary: FlirtlyColors.deepBurgundy,
      secondaryContainer: FlirtlyColors.surfaceWarm,
      onSecondaryContainer: FlirtlyColors.primaryText,
      tertiary: FlirtlyColors.deepBurgundy,
      onTertiary: FlirtlyColors.white,
      error: FlirtlyColors.danger,
      onError: FlirtlyColors.white,
      surface: FlirtlyColors.warmCream,
      onSurface: FlirtlyColors.primaryText,
      surfaceContainerLowest: FlirtlyColors.white,
      surfaceContainerLow: FlirtlyColors.surfaceWarm,
      surfaceContainer: FlirtlyColors.paleRose,
      surfaceContainerHighest: FlirtlyColors.softRose,
      onSurfaceVariant: FlirtlyColors.muted,
      outline: FlirtlyColors.border,
      outlineVariant: const Color(0xFFEDE4DC),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: FlirtlyColors.warmCream,
      fontFamily: FlirtlyTypography.sansFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: FlirtlyColors.warmCream,
        foregroundColor: FlirtlyColors.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: FlirtlyTypography.title(color: FlirtlyColors.deepBurgundy, size: 24),
      ),
      cardTheme: CardThemeData(
        color: FlirtlyColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: FlirtlyColors.border, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: FlirtlyColors.border,
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: FlirtlyColors.white,
        selectedColor: FlirtlyColors.burgundy,
        labelStyle: FlirtlyTypography.label(color: FlirtlyColors.primaryText, size: 12.5),
        secondaryLabelStyle: FlirtlyTypography.label(color: FlirtlyColors.white, size: 12.5),
        side: const BorderSide(color: FlirtlyColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        labelPadding: const EdgeInsets.symmetric(horizontal: 2),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: FlirtlyColors.burgundy,
          foregroundColor: FlirtlyColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: FlirtlyTypography.label(size: 14, weight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: FlirtlyColors.burgundy,
          side: const BorderSide(color: FlirtlyColors.burgundy, width: 1.1),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: FlirtlyTypography.label(size: 13.5, weight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: FlirtlyColors.burgundy,
          textStyle: FlirtlyTypography.label(size: 13.5, weight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FlirtlyColors.white,
        hintStyle: FlirtlyTypography.body(color: FlirtlyColors.muted, size: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: FlirtlyColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: FlirtlyColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: FlirtlyColors.burgundy, width: 1.4),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: FlirtlyColors.white,
        selectedItemColor: FlirtlyColors.burgundy,
        unselectedItemColor: FlirtlyColors.muted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: FlirtlyColors.white,
        indicatorColor: FlirtlyColors.paleRose,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: FlirtlyColors.burgundy, size: 24);
          }
          return const IconThemeData(color: FlirtlyColors.muted, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: FlirtlyColors.burgundy,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            );
          }
          return const TextStyle(
            color: FlirtlyColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: FlirtlyColors.deepBurgundy,
        contentTextStyle: FlirtlyTypography.body(color: FlirtlyColors.white, size: 13.5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: FlirtlyColors.darkRose,
      onPrimary: FlirtlyColors.deepBurgundy,
      primaryContainer: FlirtlyColors.deepBurgundy,
      onPrimaryContainer: FlirtlyColors.softRose,
      secondary: FlirtlyColors.roseAccent,
      onSecondary: FlirtlyColors.deepBurgundy,
      secondaryContainer: FlirtlyColors.darkCard,
      onSecondaryContainer: FlirtlyColors.darkText,
      tertiary: FlirtlyColors.softRose,
      onTertiary: FlirtlyColors.deepBurgundy,
      error: const Color(0xFFE07A7C),
      onError: FlirtlyColors.darkBg,
      surface: FlirtlyColors.darkBg,
      onSurface: FlirtlyColors.darkText,
      surfaceContainerLowest: const Color(0xFF140F11),
      surfaceContainerLow: FlirtlyColors.darkSurface,
      surfaceContainer: FlirtlyColors.darkCard,
      surfaceContainerHighest: const Color(0xFF3A2D33),
      onSurfaceVariant: FlirtlyColors.darkMuted,
      outline: FlirtlyColors.darkBorder,
      outlineVariant: const Color(0xFF32272C),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: FlirtlyColors.darkBg,
      fontFamily: FlirtlyTypography.sansFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: FlirtlyColors.darkBg,
        foregroundColor: FlirtlyColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: FlirtlyTypography.title(color: FlirtlyColors.softRose, size: 22),
      ),
      cardTheme: CardThemeData(
        color: FlirtlyColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: FlirtlyColors.darkBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: FlirtlyColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: FlirtlyColors.darkSurface,
        selectedColor: FlirtlyColors.burgundy,
        labelStyle: FlirtlyTypography.label(color: FlirtlyColors.darkText, size: 12.5),
        secondaryLabelStyle: FlirtlyTypography.label(color: FlirtlyColors.white, size: 12.5),
        side: const BorderSide(color: FlirtlyColors.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: FlirtlyColors.darkRose,
          foregroundColor: FlirtlyColors.deepBurgundy,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: FlirtlyTypography.label(size: 14, weight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: FlirtlyColors.darkRose,
          side: const BorderSide(color: FlirtlyColors.darkRose, width: 1.1),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FlirtlyColors.darkSurface,
        hintStyle: FlirtlyTypography.body(color: FlirtlyColors.darkMuted, size: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FlirtlyColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FlirtlyColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FlirtlyColors.darkRose, width: 1.4),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: FlirtlyColors.darkSurface,
        selectedItemColor: FlirtlyColors.darkRose,
        unselectedItemColor: FlirtlyColors.darkMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: FlirtlyColors.darkSurface,
        indicatorColor: FlirtlyColors.deepBurgundy,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: FlirtlyColors.darkRose, size: 24);
          }
          return const IconThemeData(color: FlirtlyColors.darkMuted, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: FlirtlyColors.darkRose,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            );
          }
          return const TextStyle(
            color: FlirtlyColors.darkMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: FlirtlyColors.darkCard,
        contentTextStyle: FlirtlyTypography.body(color: FlirtlyColors.darkText, size: 13.5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
