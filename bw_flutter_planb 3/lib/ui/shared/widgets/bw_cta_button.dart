import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_text_styles.dart';

enum BwButtonStyle { primary, ghost, danger }

class BwCtaButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final BwButtonStyle style;

  const BwCtaButton({
    super.key,
    required this.label,
    this.onTap,
    this.isLoading = false,
    this.style = BwButtonStyle.primary,
  });

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (bgColor, textColor, borderColor) = switch (style) {
      BwButtonStyle.primary => (
          ext.accent,
          isDark ? ext.canvas : Colors.white,
          ext.accent,
        ),
      BwButtonStyle.ghost => (
          ext.accent.withOpacity(0.06),
          ext.accent,
          ext.accent.withOpacity(0.3),
        ),
      BwButtonStyle.danger => (
          ext.downColor.withOpacity(0.1),
          ext.downColor,
          ext.downColor.withOpacity(0.3),
        ),
    };

    return SizedBox(
      width: double.infinity,
      child: GestureDetector(
        onTap: isLoading ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: isLoading
              ? Center(
                  child: SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2, color: textColor,
                    ),
                  ),
                )
              : Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.ctaLabel(textColor),
                ),
        ),
      ),
    );
  }
}