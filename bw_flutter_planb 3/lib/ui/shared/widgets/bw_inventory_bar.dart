import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_text_styles.dart';
import '../../../domain/entities/inventory_item.dart';

class BwInventoryBar extends StatelessWidget {
  final InventoryItem item;
  const BwInventoryBar({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    final barColor = item.isCritical
        ? ext.downColor
        : item.isLow
            ? ext.accentAmber
            : ext.upColor;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        SizedBox(
          width: 80,
          child: Text(item.name, style: AppTextStyles.body2(ext.t1).copyWith(
            fontWeight: FontWeight.w500, fontSize: 11,
          ), overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: item.percent / 100,
              backgroundColor: ext.border1,
              valueColor: AlwaysStoppedAnimation(barColor),
              minHeight: 3,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 36,
          child: Text(
            '${item.percent.round()}%',
            style: AppTextStyles.monoSm(barColor),
            textAlign: TextAlign.right,
          ),
        ),
      ]),
    );
  }
}