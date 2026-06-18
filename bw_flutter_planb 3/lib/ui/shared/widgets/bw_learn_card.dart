import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_text_styles.dart';

// 💡 LEARN — always at TOP of scroll content, per project spec
class BwLearnCard extends StatelessWidget {
  final String text;
  const BwLearnCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ext.accentViolet.withOpacity(0.08),
            ext.glass1,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(6),
        border: Border(
          left: BorderSide(color: ext.accentViolet, width: 2),
          top: BorderSide(color: ext.accentViolet.withOpacity(0.2)),
          right: BorderSide(color: ext.border1),
          bottom: BorderSide(color: ext.border1),
        ),
      ),
      child: RichText(
        text: TextSpan(
          style: AppTextStyles.body2(ext.t2),
          children: [
            TextSpan(
              text: 'LEARN: ',
              style: AppTextStyles.monoSm(ext.accentViolet).copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(text: text),
          ],
        ),
      ),
    );
  }
}