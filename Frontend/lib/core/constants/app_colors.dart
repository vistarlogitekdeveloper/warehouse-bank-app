import 'package:flutter/material.dart';
import '../theme/vistar_tokens.dart';

/// Legacy AppColors wrapper mapped to VistarTokens
class AppColors {
  // Brand & Ribbon
  static const Color primary = VistarTokens.purple;
  static const Color primaryDark = VistarTokens.bg;
  static const Color accent = VistarTokens.pink;
  static const Color accentLight = VistarTokens.violet;
  static const Color secondary = VistarTokens.orange;

  // Surface & Backgrounds
  static const Color background = VistarTokens.bg;
  static const Color surface = VistarTokens.surface;
  static const Color surfaceDark = VistarTokens.surface2;
  static const Color cardBg = VistarTokens.surface;

  // Status & Badges
  static const Color success = VistarTokens.ok;
  static const Color successBg = VistarTokens.okBg;
  static const Color warning = VistarTokens.warn;
  static const Color warningBg = VistarTokens.warnBg;
  static const Color danger = VistarTokens.bad;
  static const Color dangerBg = VistarTokens.badBg;
  static const Color info = VistarTokens.info;
  static const Color infoBg = VistarTokens.infoBg;

  // Text
  static const Color textPrimary = VistarTokens.txt;
  static const Color textSecondary = VistarTokens.txt2;
  static const Color textMuted = VistarTokens.txt3;

  // Borders & Dividers
  static const Color border = VistarTokens.line;
  static const Color borderDark = VistarTokens.line2;

  // Zone Accents
  static const Color zoneNRW = VistarTokens.zoneNRW;
  static const Color zoneWRW = VistarTokens.zoneWRW;
  static const Color zoneSRW = VistarTokens.zoneSRW;
  static const Color zoneERW = VistarTokens.zoneERW;
  static const Color zoneCRW = VistarTokens.zoneCRW;

  static Color getZoneColor(String zone) => VistarTokens.getZoneColor(zone);
}
