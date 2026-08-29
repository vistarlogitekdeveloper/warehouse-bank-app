import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Vistar Premium Design System Tokens with Dark & Light support
class VistarTokens {
  // Brand Ribbon Colors (Universal across themes)
  static const Color purple = Color(0xFF7A1FB0);
  static const Color violet = Color(0xFF9B30C9);
  static const Color magenta = Color(0xFFC018C0);
  static const Color pink = Color(0xFFE0218A);
  static const Color red = Color(0xFFC8102E);
  static const Color orangeRed = Color(0xFFF0480C);
  static const Color orange = Color(0xFFF06000);
  static const Color amber = Color(0xFFF0C000);
  static const Color yellow = Color(0xFFF0E060);
  static const Color cream = Color(0xFFFFF6CC);

  // Ribbon Gradients
  static const LinearGradient ribbon = LinearGradient(
    colors: [
      Color(0xFF7A1FB0),
      Color(0xFFB81FB8),
      Color(0xFFE0218A),
      Color(0xFFD11630),
      Color(0xFFF0480C),
      Color(0xFFF06000),
      Color(0xFFF0C000),
      Color(0xFFF7EE9A),
    ],
    stops: [0.0, 0.22, 0.40, 0.56, 0.70, 0.80, 0.92, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient ribbonHorizontal = LinearGradient(
    colors: [
      Color(0xFF7A1FB0),
      Color(0xFFB81FB8),
      Color(0xFFE0218A),
      Color(0xFFD11630),
      Color(0xFFF0480C),
      Color(0xFFF06000),
      Color(0xFFF0C000),
      Color(0xFFF7EE9A),
    ],
    stops: [0.0, 0.22, 0.40, 0.56, 0.70, 0.80, 0.92, 1.0],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient ribbonSoft = LinearGradient(
    colors: [
      Color(0xE69B30C9),
      Color(0xE6E0218A),
      Color(0xE6F0480C),
      Color(0xE6F0C000),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Near-black Premium Dark Surfaces
  static const Color bg = Color(0xFF070611);
  static const Color bg2 = Color(0xFF0B0A18);
  static const Color surface = Color(0xFF110F1E);
  static const Color surface2 = Color(0xFF16142A);
  static const Color surface3 = Color(0xFF1D1A33);

  // Light Theme Surfaces
  static const Color lightBg = Color(0xFFF6F7FB);
  static const Color lightBg2 = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurface2 = Color(0xFFF0F2F8);
  static const Color lightSurface3 = Color(0xFFE8EAF3);

  // Hairlines & Borders
  static const Color line = Color(0x14FFFFFF); // 8% white for dark
  static const Color line2 = Color(0x21FFFFFF); // 13% white for dark
  static const Color lightLine = Color(0x1C110F24); // 11% ink for light
  static const Color lightLine2 = Color(0x33110F24); // 20% ink for light

  // Text Hierarchy (Dark Mode)
  static const Color txt = Color(0xFFF2EEFB);
  static const Color txt2 = Color(0xFFB9B2D6);
  static const Color txt3 = Color(0xFF7E769B);

  // Text Hierarchy (Light Mode)
  static const Color lightTxt = Color(0xFF110F24);
  static const Color lightTxt2 = Color(0xFF4A4560);
  static const Color lightTxt3 = Color(0xFF8A84A3);

  // Status & Accents
  static const Color ok = Color(0xFF34D399);
  static const Color okBg = Color(0x2434D399);
  static const Color warn = Color(0xFFFBBF24);
  static const Color warnBg = Color(0x24F0C000);
  static const Color bad = Color(0xFFFB6F84);
  static const Color badBg = Color(0x24FB6F84);
  static const Color info = Color(0xFF5BA8FF);
  static const Color infoBg = Color(0x245BA8FF);

  // Zone Accents (using refined brand palette)
  static const Color zoneNRW = Color(0xFF5BA8FF); // North - Info Blue
  static const Color zoneWRW = Color(0xFF34D399); // West - Emerald Ok
  static const Color zoneSRW = Color(0xFFF0C000); // South - Amber
  static const Color zoneERW = Color(0xFF9B30C9); // East - Violet
  static const Color zoneCRW = Color(0xFFE0218A); // Central - Pink

  // Radii
  static const double rSm = 11.0;
  static const double rMd = 16.0;
  static const double r = 16.0;
  static const double rLg = 22.0;

  // Box Shadows & Glows
  static List<BoxShadow> get cardShadow => [
        const BoxShadow(
          color: Color(0xD9000000),
          blurRadius: 40,
          offset: Offset(0, 16),
        ),
      ];

  static List<BoxShadow> get lightCardShadow => [
        BoxShadow(
          color: const Color(0xFF110F24).withValues(alpha: 0.06),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get glow => [
        const BoxShadow(
          color: Color(0x0DFFFFFF),
          blurRadius: 1,
          spreadRadius: 1,
        ),
        const BoxShadow(
          color: Color(0x66C018C0),
          blurRadius: 30,
          spreadRadius: -10,
          offset: Offset(0, 12),
        ),
      ];

  static List<BoxShadow> get buttonGlow => [
        const BoxShadow(
          color: Color(0xB3E0218A),
          blurRadius: 28,
          spreadRadius: -6,
          offset: Offset(0, 8),
        ),
      ];

  // Asset paths
  static const String logoMark = 'assets/images/logo.png';
  static const String logoWordmark = 'assets/images/logo_name.png';

  // Helper getters for dynamic context-aware colors
  static bool isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  static Color getBg(BuildContext context) => isDark(context) ? bg : lightBg;
  static Color getBg2(BuildContext context) => isDark(context) ? bg2 : lightBg2;
  static Color getSurface(BuildContext context) => isDark(context) ? surface : lightSurface;
  static Color getSurface2(BuildContext context) => isDark(context) ? surface2 : lightSurface2;
  static Color getSurface3(BuildContext context) => isDark(context) ? surface3 : lightSurface3;
  static Color getLine(BuildContext context) => isDark(context) ? line : lightLine;
  static Color getLine2(BuildContext context) => isDark(context) ? line2 : lightLine2;
  static Color getText(BuildContext context) => isDark(context) ? txt : lightTxt;
  static Color getText2(BuildContext context) => isDark(context) ? txt2 : lightTxt2;
  static Color getText3(BuildContext context) => isDark(context) ? txt3 : lightTxt3;
  static List<BoxShadow> getShadow(BuildContext context) => isDark(context) ? cardShadow : lightCardShadow;

  // Zone color helper
  static Color getZoneColor(String zone) {
    final z = zone.trim().toLowerCase();
    if (z.contains('north') || z == 'nrw') return zoneNRW;
    if (z.contains('west') || z == 'wrw') return zoneWRW;
    if (z.contains('south') || z == 'srw') return zoneSRW;
    if (z.contains('east') || z == 'erw') return zoneERW;
    if (z.contains('central') || z == 'crw') return zoneCRW;
    return pink;
  }

  // Typography styles
  static TextStyle display({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w800,
    Color? color,
    double letterSpacing = -0.4,
  }) {
    return GoogleFonts.bricolageGrotesque(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle body({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double letterSpacing = 0.1,
    double? height,
  }) {
    return GoogleFonts.manrope(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  // Theme Builders
  static ThemeData get darkThemeData => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: purple,
          secondary: pink,
          surface: surface,
          error: bad,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: txt,
        ),
        textTheme: GoogleFonts.manropeTextTheme(
          ThemeData.dark().textTheme.apply(
                bodyColor: txt2,
                displayColor: txt,
              ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: txt,
          elevation: 0,
          centerTitle: false,
        ),
        dividerColor: line,
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(r),
            side: const BorderSide(color: line, width: 1),
          ),
        ),
      );

  static ThemeData get lightThemeData => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: lightBg,
        colorScheme: const ColorScheme.light(
          primary: purple,
          secondary: pink,
          surface: lightSurface,
          error: bad,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: lightTxt,
        ),
        textTheme: GoogleFonts.manropeTextTheme(
          ThemeData.light().textTheme.apply(
                bodyColor: lightTxt2,
                displayColor: lightTxt,
              ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: lightTxt,
          elevation: 0,
          centerTitle: false,
        ),
        dividerColor: lightLine,
        cardTheme: CardThemeData(
          color: lightSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(r),
            side: const BorderSide(color: lightLine, width: 1),
          ),
        ),
      );
}
