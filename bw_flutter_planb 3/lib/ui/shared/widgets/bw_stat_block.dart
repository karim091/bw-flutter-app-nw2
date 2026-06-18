import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_text_styles.dart';

class BwStatBlock extends StatelessWidget {
  final String label;
  final String value;
  final String? delta;
  final Color valueColor;
  final Color? deltaColor;

  const BwStatBlock({
    super.key,
    required this.label,
    required this.value,
    this.delta,
    required this.valueColor,
    this.deltaColor,
  });

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ext.glass1,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ext.border1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppTextStyles.monoSm(ext.t3)),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.monoHero(valueColor)),
        if (delta != null) ...[
          const SizedBox(height: 2),
          Text(delta!, style: AppTextStyles.monoSm(deltaColor ?? ext.t3)),
        ],
      ]),
    );
  }
}