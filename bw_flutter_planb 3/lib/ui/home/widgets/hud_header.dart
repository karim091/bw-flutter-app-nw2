import 'package:flutter/material.dart';
import '../../../domain/entities/business.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';

class HudHeader extends StatelessWidget {
  final String bizName;
  final int dayNumber;
  final double cash;
  final TimeBlock block;

  const HudHeader({
    super.key,
    required this.bizName,
    required this.dayNumber,
    required this.cash,
    required this.block,
  });

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 7, height: 7,
              decoration: BoxDecoration(
                color: ext.upColor, shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(bizName, style: AppTextStyles.label(ext.t1)),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: ext.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: ext.accent.withOpacity(0.2)),
              ),
              child: Text('LV.4', style: AppTextStyles.monoSm(ext.accent)),
            ),
          ]),
          const SizedBox(height: 3),
          Text(
            '${Fmt.dayNumber(dayNumber)} · ${block.label}',
            style: AppTextStyles.monoSm(ext.t3),
          ),
        ]),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('CASH ON HAND', style: AppTextStyles.monoSm(ext.t3)),
          Text(
            Fmt.cash(cash),
            style: AppTextStyles.monoHero(ext.accent),
          ),
        ]),
      ],
    );
  }
}