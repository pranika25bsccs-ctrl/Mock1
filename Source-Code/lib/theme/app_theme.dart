import 'package:material_ui/material_ui.dart';

/// Custom semantic pastel colors tailored for WeekendWise.
@immutable
class PastelPalette extends ThemeExtension<PastelPalette> {
  const PastelPalette({
    required this.lavender,
    required this.lavenderSoft,
    required this.peach,
    required this.peachSoft,
    required this.mint,
    required this.mintSoft,
    required this.butter,
    required this.butterSoft,
    required this.sky,
    required this.skySoft,
    required this.rose,
    required this.roseSoft,
    required this.ink,
    required this.mutedInk,
    required this.cardShadow,
    required this.heroGradient,
  });

  final Color lavender;
  final Color lavenderSoft;
  final Color peach;
  final Color peachSoft;
  final Color mint;
  final Color mintSoft;
  final Color butter;
  final Color butterSoft;
  final Color sky;
  final Color skySoft;
  final Color rose;
  final Color roseSoft;
  final Color ink;
  final Color mutedInk;
  final Color cardShadow;
  final List<Color> heroGradient;

  static const PastelPalette light = PastelPalette(
    lavender: Color(0xFF7B6AE0),
    lavenderSoft: Color(0xFFECE8FF),
    peach: Color(0xFFF08A6C),
    peachSoft: Color(0xFFFFEAE3),
    mint: Color(0xFF4BAE92),
    mintSoft: Color(0xFFE0F5EE),
    butter: Color(0xFFE2AD44),
    butterSoft: Color(0xFFFFF5D9),
    sky: Color(0xFF5FA5DC),
    skySoft: Color(0xFFE4F2FC),
    rose: Color(0xFFDE7899),
    roseSoft: Color(0xFFFCE9F0),
    ink: Color(0xFF231F33),
    mutedInk: Color(0xFF6D6782),
    cardShadow: Color(0x145E4FA2),
    heroGradient: [
      Color(0xFFCBBBFF),
      Color(0xFFFFCFC2),
      Color(0xFFBFECE0),
    ],
  );

  static const PastelPalette dark = PastelPalette(
    lavender: Color(0xFFB9ACFF),
    lavenderSoft: Color(0xFF2C2548),
    peach: Color(0xFFFFB49E),
    peachSoft: Color(0xFF3E2924),
    mint: Color(0xFF84DFC4),
    mintSoft: Color(0xFF1F3832),
    butter: Color(0xFFF8CF7B),
    butterSoft: Color(0xFF3A311D),
    sky: Color(0xFF8CC5F2),
    skySoft: Color(0xFF1F3142),
    rose: Color(0xFFF49CB8),
    roseSoft: Color(0xFF3C232D),
    ink: Color(0xFFF4F0FA),
    mutedInk: Color(0xFFAFA8C4),
    cardShadow: Color(0x40000000),
    heroGradient: [
      Color(0xFF3D3366),
      Color(0xFF593842),
      Color(0xFF234543),
    ],
  );

  @override
  PastelPalette copyWith({
    Color? lavender,
    Color? lavenderSoft,
    Color? peach,
    Color? peachSoft,
    Color? mint,
    Color? mintSoft,
    Color? butter,
    Color? butterSoft,
    Color? sky,
    Color? skySoft,
    Color? rose,
    Color? roseSoft,
    Color? ink,
    Color? mutedInk,
    Color? cardShadow,
    List<Color>? heroGradient,
  }) {
    return PastelPalette(
      lavender: lavender ?? this.lavender,
      lavenderSoft: lavenderSoft ?? this.lavenderSoft,
      peach: peach ?? this.peach,
      peachSoft: peachSoft ?? this.peachSoft,
      mint: mint ?? this.mint,
      mintSoft: mintSoft ?? this.mintSoft,
      butter: butter ?? this.butter,
      butterSoft: butterSoft ?? this.butterSoft,
      sky: sky ?? this.sky,
      skySoft: skySoft ?? this.skySoft,
      rose: rose ?? this.rose,
      roseSoft: roseSoft ?? this.roseSoft,
      ink: ink ?? this.ink,
      mutedInk: mutedInk ?? this.mutedInk,
      cardShadow: cardShadow ?? this.cardShadow,
      heroGradient: heroGradient ?? this.heroGradient,
    );
  }

  @override
  PastelPalette lerp(ThemeExtension<PastelPalette>? other, double t) {
    if (other is! PastelPalette) return this;
    return PastelPalette(
      lavender: Color.lerp(lavender, other.lavender, t)!,
      lavenderSoft: Color.lerp(lavenderSoft, other.lavenderSoft, t)!,
      peach: Color.lerp(peach, other.peach, t)!,
      peachSoft: Color.lerp(peachSoft, other.peachSoft, t)!,
      mint: Color.lerp(mint, other.mint, t)!,
      mintSoft: Color.lerp(mintSoft, other.mintSoft, t)!,
      butter: Color.lerp(butter, other.butter, t)!,
      butterSoft: Color.lerp(butterSoft, other.butterSoft, t)!,
      sky: Color.lerp(sky, other.sky, t)!,
      skySoft: Color.lerp(skySoft, other.skySoft, t)!,
      rose: Color.lerp(rose, other.rose, t)!,
      roseSoft: Color.lerp(roseSoft, other.roseSoft, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      heroGradient: List<Color>.generate(
        heroGradient.length,
        (i) => Color.lerp(heroGradient[i], other.heroGradient[i], t)!,
      ),
    );
  }
}

extension PastelContextX on BuildContext {
  PastelPalette get pastel =>
      Theme.of(this).extension<PastelPalette>() ?? PastelPalette.light;
}

abstract final class AppTheme {
  static const String bodyFont = 'Plus Jakarta Sans';
  static const List<String> bodyFallback = <String>[
    'Poppins',
    'DM Sans',
    'Roboto',
    'sans-serif',
  ];

  static const String displayFont = 'Fraunces';
  static const List<String> displayFallback = <String>[
    'Georgia',
    'Times New Roman',
    'serif',
  ];

  /// Editorial serif style for hero headlines and greeting titles.
  static TextStyle displayStyle({
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double height = 1.15,
    double letterSpacing = -0.5,
  }) {
    return TextStyle(
      fontFamily: displayFont,
      fontFamilyFallback: displayFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextTheme _buildTextTheme(PastelPalette palette) {
    return TextTheme(
      displaySmall: displayStyle(fontSize: 32, color: palette.ink),
      headlineLarge: displayStyle(fontSize: 28, color: palette.ink),
      headlineMedium: displayStyle(fontSize: 24, color: palette.ink),
      headlineSmall: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: bodyFallback,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: palette.ink,
        letterSpacing: -0.3,
      ),
      titleLarge: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: bodyFallback,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: palette.ink,
        letterSpacing: -0.2,
      ),
      titleMedium: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: bodyFallback,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: palette.ink,
      ),
      titleSmall: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: bodyFallback,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: palette.ink,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: bodyFallback,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: palette.ink,
        height: 1.45,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: bodyFallback,
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        color: palette.mutedInk,
        height: 1.4,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: bodyFallback,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: palette.mutedInk,
      ),
      labelLarge: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: bodyFallback,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: bodyFallback,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
      ),
      labelSmall: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: bodyFallback,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    );
  }

  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        palette: PastelPalette.light,
        scaffold: const Color(0xFFFBF8FF),
        surface: Colors.white,
        surfaceHigh: const Color(0xFFF3EEFF),
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        palette: PastelPalette.dark,
        scaffold: const Color(0xFF15131F),
        surface: const Color(0xFF1F1C2E),
        surfaceHigh: const Color(0xFF2A263D),
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required PastelPalette palette,
    required Color scaffold,
    required Color surface,
    required Color surfaceHigh,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.lavender,
      onPrimary: isDark ? const Color(0xFF1A1432) : Colors.white,
      primaryContainer: palette.lavenderSoft,
      onPrimaryContainer: palette.ink,
      secondary: palette.peach,
      onSecondary: isDark ? const Color(0xFF331811) : Colors.white,
      secondaryContainer: palette.peachSoft,
      onSecondaryContainer: palette.ink,
      tertiary: palette.mint,
      onTertiary: isDark ? const Color(0xFF0E2C24) : Colors.white,
      tertiaryContainer: palette.mintSoft,
      onTertiaryContainer: palette.ink,
      error: isDark ? const Color(0xFFFF9FB0) : const Color(0xFFD65A74),
      onError: isDark ? const Color(0xFF3A0C18) : Colors.white,
      surface: surface,
      onSurface: palette.ink,
      onSurfaceVariant: palette.mutedInk,
      surfaceContainerLowest: surface,
      surfaceContainerLow: scaffold,
      surfaceContainer: surface,
      surfaceContainerHigh: surfaceHigh,
      surfaceContainerHighest: surfaceHigh,
      outline: isDark
          ? const Color(0xFF3B3552)
          : const Color(0xFFE6E0F2),
      outlineVariant: isDark
          ? const Color(0xFF2E2942)
          : const Color(0xFFEEE9F7),
    );

    final textTheme = _buildTextTheme(palette);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: bodyFont,
      fontFamilyFallback: bodyFallback,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffold,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[palette],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: palette.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          side: BorderSide(color: colorScheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        hintStyle: textTheme.bodyMedium,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: palette.lavender, width: 1.6),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF312C49) : palette.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: palette.lavender,
        inactiveTrackColor: palette.lavenderSoft,
        thumbColor: palette.lavender,
        overlayColor: palette.lavender.withValues(alpha: 0.16),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return palette.mutedInk;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return palette.lavender;
          return surfaceHigh;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}
