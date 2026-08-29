import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/india_geo_data.dart';
import '../providers/theme_provider.dart';
import '../theme/vistar_tokens.dart';

/// 1) Ambient page background: aurora glows + faint S watermark
class VistarBackground extends StatelessWidget {
  final Widget child;
  final bool showWatermark;

  const VistarBackground({
    super.key,
    required this.child,
    this.showWatermark = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = VistarTokens.isDark(context);

    return Stack(
      children: [
        // Base canvas
        Container(
          color: VistarTokens.getBg(context),
        ),

        // Aurora radial glow 1: Top-Left Violet/Purple
        Positioned(
          left: -120,
          top: -100,
          child: Container(
            width: 450,
            height: 450,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  VistarTokens.purple.withValues(alpha: isDark ? 0.22 : 0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Aurora radial glow 2: Top-Right Pink/Magenta
        Positioned(
          right: -100,
          top: 60,
          child: Container(
            width: 400,
            height: 400,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  VistarTokens.pink.withValues(alpha: isDark ? 0.16 : 0.06),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Aurora radial glow 3: Bottom-Right Orange/Amber
        Positioned(
          right: -50,
          bottom: -100,
          child: Container(
            width: 500,
            height: 500,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  VistarTokens.orange.withValues(alpha: isDark ? 0.12 : 0.05),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Faint S watermark swoosh
        if (showWatermark)
          Positioned(
            right: -60,
            top: MediaQuery.of(context).size.height * 0.25,
            child: IgnorePointer(
              child: Opacity(
                opacity: isDark ? 0.045 : 0.03,
                child: Transform.rotate(
                  angle: 6 * math.pi / 180,
                  child: Image.asset(
                    VistarTokens.logoMark,
                    width: 550,
                    height: 550,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),

        // Content
        Positioned.fill(child: child),
      ],
    );
  }
}

/// 2) Signature Vistar Card with hairline border and optional corner S accent
class VistarCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool hasGlow;
  final bool showCornerS;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final double borderRadius;
  final Border? border;

  const VistarCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.hasGlow = false,
    this.showCornerS = false,
    this.onTap,
    this.backgroundColor,
    this.borderRadius = VistarTokens.r,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = VistarTokens.isDark(context);
    final cardBg = backgroundColor ?? VistarTokens.getSurface(context);
    final cardBorder = border ?? Border.all(color: hasGlow ? VistarTokens.getLine2(context) : VistarTokens.getLine(context), width: 1);
    final cardShadows = hasGlow ? VistarTokens.glow : VistarTokens.getShadow(context);

    Widget content = Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: cardBorder,
        boxShadow: cardShadows,
        gradient: backgroundColor == null && isDark
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xB316142A),
                  Color(0xB3110F1E),
                ],
              )
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Stack(
            children: [
              if (showCornerS)
                Positioned(
                  right: -24,
                  bottom: -24,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: isDark ? 0.04 : 0.025,
                      child: Image.asset(
                        VistarTokens.logoMark,
                        width: 110,
                        height: 110,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: padding,
                child: child,
              ),
            ],
          ),
        ),
      ),
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          hoverColor: VistarTokens.getSurface3(context).withValues(alpha: 0.5),
          splashColor: VistarTokens.pink.withValues(alpha: 0.15),
          child: content,
        ),
      );
    }

    return content;
  }
}

/// 3) Vistar Button with signature ribbon gradient or ghost style
class VistarButton extends StatelessWidget {
  final String label;
  final Widget? icon;
  final VoidCallback? onPressed;
  final bool isGradient;
  final bool isGhost;
  final bool isDanger;
  final bool isSmall;
  final bool isLoading;
  final double? width;

  const VistarButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.isGradient = true,
    this.isGhost = false,
    this.isDanger = false,
    this.isSmall = false,
    this.isLoading = false,
    this.width,
  });

  const VistarButton.ghost({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.isSmall = false,
    this.isLoading = false,
    this.width,
  })  : isGradient = false,
        isGhost = true,
        isDanger = false;

  const VistarButton.danger({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.isSmall = false,
    this.isLoading = false,
    this.width,
  })  : isGradient = false,
        isGhost = false,
        isDanger = true;

  @override
  Widget build(BuildContext context) {
    final double padV = isSmall ? 9 : 13;
    final double padH = isSmall ? 14 : 20;
    final double fontSize = isSmall ? 13 : 14;

    BoxDecoration decoration;
    Color textColor;

    if (isGradient) {
      decoration = BoxDecoration(
        gradient: VistarTokens.ribbon,
        borderRadius: BorderRadius.circular(isSmall ? 9 : VistarTokens.rSm),
        boxShadow: VistarTokens.buttonGlow,
      );
      textColor = Colors.white;
    } else if (isGhost) {
      decoration = BoxDecoration(
        color: VistarTokens.getSurface2(context),
        borderRadius: BorderRadius.circular(isSmall ? 9 : VistarTokens.rSm),
        border: Border.all(color: VistarTokens.getLine(context), width: 1),
      );
      textColor = VistarTokens.getText(context);
    } else if (isDanger) {
      decoration = BoxDecoration(
        color: VistarTokens.badBg,
        borderRadius: BorderRadius.circular(isSmall ? 9 : VistarTokens.rSm),
        border: Border.all(color: VistarTokens.bad.withValues(alpha: 0.5), width: 1),
      );
      textColor = VistarTokens.bad;
    } else {
      decoration = BoxDecoration(
        color: VistarTokens.getSurface3(context),
        borderRadius: BorderRadius.circular(isSmall ? 9 : VistarTokens.rSm),
        border: Border.all(color: VistarTokens.getLine2(context), width: 1),
      );
      textColor = VistarTokens.getText(context);
    }

    Widget childContent = Row(
      mainAxisSize: width == null ? MainAxisSize.min : MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: isSmall ? 14 : 16,
            height: isSmall ? 14 : 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          ),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          icon!,
          const SizedBox(width: 8),
        ],
        Text(
          label,
          style: VistarTokens.body(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ],
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        borderRadius: BorderRadius.circular(isSmall ? 9 : VistarTokens.rSm),
        child: Container(
          width: width,
          padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
          decoration: decoration,
          child: childContent,
        ),
      ),
    );
  }
}

/// 4) Section Title with signature 4px rainbow ribbon bar accent
class VistarSectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const VistarSectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Ribbon vertical accent bar
        Container(
          width: 4,
          height: subtitle != null ? 36 : 18,
          decoration: BoxDecoration(
            gradient: VistarTokens.ribbon,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: VistarTokens.display(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: VistarTokens.getText(context),
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: VistarTokens.body(
                    fontSize: 12,
                    color: VistarTokens.getText3(context),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// 5) Metric KPI Card
class VistarKpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final String? subtitle;
  final Color iconColor;
  final Color? iconBg;
  final Widget? badge;
  final VoidCallback? onTap;

  const VistarKpiCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.subtitle,
    this.iconColor = VistarTokens.pink,
    this.iconBg,
    this.badge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return VistarCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      showCornerS: true,
      hasGlow: false,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg ?? iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(VistarTokens.rSm),
                  border: Border.all(color: iconColor.withValues(alpha: 0.2), width: 1),
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              if (badge != null) badge!,
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: VistarTokens.display(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: VistarTokens.getText(context),
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: VistarTokens.body(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: VistarTokens.getText2(context),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: VistarTokens.body(
                fontSize: 10.5,
                color: VistarTokens.getText3(context),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

/// 6) Status Pill / Badge
class VistarPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color? backgroundColor;
  final bool showDot;
  final IconData? icon;
  final EdgeInsetsGeometry padding;

  const VistarPill({
    super.key,
    required this.label,
    this.color = VistarTokens.info,
    this.backgroundColor,
    this.showDot = true,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
  });

  factory VistarPill.status(String status) {
    Color c;
    String text = status.toUpperCase();
    switch (text) {
      case 'ACTIVE':
        c = VistarTokens.ok;
        text = 'Active';
        break;
      case 'LEASED':
        c = VistarTokens.violet;
        text = 'Leased';
        break;
      case 'UNDER_MAINTENANCE':
        c = VistarTokens.orange;
        text = 'Maintenance';
        break;
      default:
        c = VistarTokens.txt3;
    }
    return VistarPill(
      label: text,
      color: c,
      backgroundColor: c.withValues(alpha: 0.14),
    );
  }

  factory VistarPill.zone(String zone) {
    final c = VistarTokens.getZoneColor(zone);
    final displayLabel = IndiaGeoData.toDisplayZone(zone);
    return VistarPill(
      label: displayLabel,
      color: c,
      backgroundColor: c.withValues(alpha: 0.14),
      showDot: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.6),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: VistarTokens.body(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// 7) Vistar Input Field
class VistarTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hintText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function()? onTap;
  final bool readOnly;

  const VistarTextField({
    super.key,
    this.controller,
    this.label,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: VistarTokens.body(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: VistarTokens.getText2(context),
            ),
          ),
          const SizedBox(height: 7),
        ],
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          onChanged: onChanged,
          onTap: onTap,
          readOnly: readOnly,
          style: VistarTokens.body(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: VistarTokens.getText(context),
          ),
          cursorColor: VistarTokens.pink,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: VistarTokens.body(
              fontSize: 14,
              color: VistarTokens.getText3(context),
            ),
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: VistarTokens.getSurface(context),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(VistarTokens.rSm),
              borderSide: BorderSide(color: VistarTokens.getLine(context), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(VistarTokens.rSm),
              borderSide: const BorderSide(color: VistarTokens.pink, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(VistarTokens.rSm),
              borderSide: const BorderSide(color: VistarTokens.bad, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(VistarTokens.rSm),
              borderSide: const BorderSide(color: VistarTokens.bad, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

/// 8) Vistar Theme Switcher Component (Dark / Light / System)
class VistarThemeSwitcher extends StatelessWidget {
  final bool isCompact;

  const VistarThemeSwitcher({super.key, this.isCompact = false});

  @override
  Widget build(BuildContext context) {
    final themeProv = context.watch<ThemeProvider>();

    if (isCompact) {
      return PopupMenuButton<ThemeMode>(
        tooltip: 'Change Theme',
        icon: Icon(
          themeProv.themeMode == ThemeMode.dark
              ? Icons.dark_mode_rounded
              : (themeProv.themeMode == ThemeMode.light ? Icons.light_mode_rounded : Icons.settings_suggest_rounded),
          size: 18,
          color: VistarTokens.getText2(context),
        ),
        color: VistarTokens.getSurface2(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VistarTokens.rSm),
          side: BorderSide(color: VistarTokens.getLine(context)),
        ),
        itemBuilder: (ctx) => [
          _buildPopupItem(ThemeMode.dark, Icons.dark_mode_rounded, 'Dark Theme', themeProv.themeMode),
          _buildPopupItem(ThemeMode.light, Icons.light_mode_rounded, 'Light Theme', themeProv.themeMode),
          _buildPopupItem(ThemeMode.system, Icons.settings_suggest_rounded, 'System Auto', themeProv.themeMode),
        ],
        onSelected: (mode) => themeProv.setThemeMode(mode),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: VistarTokens.getSurface2(context),
        borderRadius: BorderRadius.circular(VistarTokens.rSm),
        border: Border.all(color: VistarTokens.getLine(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSegmentButton(context, ThemeMode.dark, Icons.dark_mode_rounded, 'Dark', themeProv),
          _buildSegmentButton(context, ThemeMode.light, Icons.light_mode_rounded, 'Light', themeProv),
          _buildSegmentButton(context, ThemeMode.system, Icons.settings_suggest_rounded, 'System', themeProv),
        ],
      ),
    );
  }

  PopupMenuItem<ThemeMode> _buildPopupItem(ThemeMode mode, IconData icon, String label, ThemeMode active) {
    final isSelected = active == mode;
    return PopupMenuItem(
      value: mode,
      child: Row(
        children: [
          Icon(icon, size: 16, color: isSelected ? VistarTokens.pink : null),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? VistarTokens.pink : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentButton(
    BuildContext context,
    ThemeMode mode,
    IconData icon,
    String label,
    ThemeProvider themeProv,
  ) {
    final isSelected = themeProv.themeMode == mode;

    return InkWell(
      onTap: () => themeProv.setThemeMode(mode),
      borderRadius: BorderRadius.circular(VistarTokens.rSm - 3),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? VistarTokens.getSurface(context) : Colors.transparent,
          borderRadius: BorderRadius.circular(VistarTokens.rSm - 3),
          border: isSelected ? Border.all(color: VistarTokens.getLine2(context)) : null,
          boxShadow: isSelected ? VistarTokens.getShadow(context) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? VistarTokens.pink : VistarTokens.getText3(context),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: VistarTokens.body(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                color: isSelected ? VistarTokens.getText(context) : VistarTokens.getText3(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
