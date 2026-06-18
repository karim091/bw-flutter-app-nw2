// ─────────────────────────────────────────────────────────────────
// BWGlassCard — primary surface widget for Plan B
// Uses BwThemeExtension tokens only. No hardcoded colors.
// ─────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class BWGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final bool elevated;
  final Color? borderColor;
  final double radius;

  const BWGlassCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.elevated = false,
    this.borderColor,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: elevated ? ext.glass2 : ext.glass1,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: borderColor ?? (elevated ? ext.border2 : ext.border1),
            width: 1,
          ),
          boxShadow: elevated || !isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.07),
                    blurRadius: isDark ? 0 : 12,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: child,
      ),
    );
  }
}