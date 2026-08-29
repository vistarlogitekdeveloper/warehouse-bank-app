import 'package:flutter/material.dart';
import '../../../core/theme/vistar_tokens.dart';
import '../../../core/widgets/vistar_components.dart';

class KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;
  final Widget? badge;
  final VoidCallback? onTap;

  const KpiCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    this.accentColor = VistarTokens.pink,
    this.badge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return VistarKpiCard(
      title: title,
      value: value,
      subtitle: subtitle,
      icon: icon,
      iconColor: accentColor,
      badge: badge,
      onTap: onTap,
    );
  }
}
