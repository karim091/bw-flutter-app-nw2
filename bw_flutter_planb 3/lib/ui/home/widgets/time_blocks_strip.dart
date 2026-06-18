import 'package:flutter/material.dart';
import '../../../domain/entities/business.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';

class TimeBlocksStrip extends StatelessWidget {
  final TimeBlock currentBlock;
  final VoidCallback onAdvance;

  const TimeBlocksStrip({
    super.key, required this.currentBlock, required this.onAdvance,
  });

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    final blocks = TimeBlock.values;

    return Row(
      children: blocks.map((block) {
        final idx = blocks.indexOf(block);
        final currentIdx = blocks.indexOf(currentBlock);
        final isDone = idx < currentIdx;
        final isActive = idx == currentIdx;

        return Expanded(
          child: GestureDetector(
            onTap: isActive ? onAdvance : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: isActive
                      ? ext.accent
                      : isDone
                          ? ext.upColor.withOpacity(0.4)
                          : ext.border1,
                ),
                color: isActive
                    ? ext.accent.withOpacity(0.06)
                    : null,
              ),
              child: Column(children: [
                Text(
                  block.label,
                  style: AppTextStyles.monoSm(
                    isActive ? ext.accent : isDone ? ext.upColor : ext.t3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 3),
                Container(
                  width: 4, height: 4,
                  decoration: BoxDecoration(
                    color: isActive ? ext.accent : isDone ? ext.upColor : ext.border1,
                    shape: BoxShape.circle,
                  ),
                ),
              ]),
            ),
          ),
        );
      }).toList(),
    );
  }
}