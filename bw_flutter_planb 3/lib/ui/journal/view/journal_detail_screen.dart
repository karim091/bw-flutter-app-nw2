import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/journal_entry.dart';
import '../viewmodel/journal_viewmodel.dart';

class JournalDetailScreen extends StatelessWidget {
  final int id;
  const JournalDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    final vm = context.watch<JournalViewModel>();
    final entry = vm.state.entries.where((e) => e.id == id).firstOrNull;

    return Scaffold(
      backgroundColor: ext.canvas,
      appBar: AppBar(
        title: Text('JOURNAL ENTRY', style: AppTextStyles.monoSm(ext.t2)
          .copyWith(letterSpacing: 1.5)),
        backgroundColor: ext.canvas,
        foregroundColor: ext.t1,
        elevation: 0,
      ),
      body: entry == null
        ? Center(child: Text('Entry not found', style: AppTextStyles.body1(ext.t2)))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('DAY ${entry.dayNumber} · ${entry.eventCategory.toUpperCase()}',
                style: AppTextStyles.monoSm(ext.t3)),
              const SizedBox(height: 6),
              Text(entry.title, style: AppTextStyles.display3(ext.t1)),
              const SizedBox(height: 16),
              // Choice made
              _Section(label: 'DECISION MADE', content: entry.choiceMade, ext: ext),
              const SizedBox(height: 14),
              // Impact
              Row(children: [
                _ImpactTile(label: 'CASH', value:
                  '${entry.cashImpact >= 0 ? "+" : ""}\$${entry.cashImpact.abs().toStringAsFixed(0)}',
                  color: entry.cashImpact >= 0 ? ext.upColor : ext.downColor, ext: ext),
                const SizedBox(width: 8),
                _ImpactTile(label: 'REPUTATION', value:
                  '${entry.repImpact >= 0 ? "+" : ""}${entry.repImpact}',
                  color: entry.repImpact >= 0 ? ext.upColor : ext.downColor, ext: ext),
                const SizedBox(width: 8),
                _ImpactTile(label: 'XP EARNED', value: '+${entry.xpEarned}',
                  color: ext.accentViolet, ext: ext),
              ]),
              const SizedBox(height: 16),
              // Lesson
              Container(padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: ext.accentViolet.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border(left: BorderSide(color: ext.accentViolet, width: 2),
                    top: BorderSide(color: ext.border1),
                    right: BorderSide(color: ext.border1),
                    bottom: BorderSide(color: ext.border1))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('💡 LESSON', style: AppTextStyles.monoSm(ext.accentViolet)
                    .copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(entry.lesson, style: AppTextStyles.body1(ext.t2)
                    .copyWith(fontStyle: FontStyle.italic)),
                ])),
              if (entry.why != null) ...[
                const SizedBox(height: 14),
                _Section(label: 'WHY THIS HAPPENED', content: entry.why!, ext: ext),
              ],
              if (entry.alternative != null) ...[
                const SizedBox(height: 14),
                _Section(label: 'ALTERNATIVE APPROACH', content: entry.alternative!, ext: ext),
              ],
              const SizedBox(height: 30),
              Text(entry.timestamp.toLocal().toString().substring(0, 16),
                style: AppTextStyles.monoSm(ext.t3)),
            ]),
          ),
    );
  }
}

class _Section extends StatelessWidget {
  final String label, content; final BwThemeExtension ext;
  const _Section({required this.label, required this.content, required this.ext});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTextStyles.monoSm(ext.t3)),
      const SizedBox(height: 5),
      Text(content, style: AppTextStyles.body1(ext.t2)),
    ]);
}

class _ImpactTile extends StatelessWidget {
  final String label, value; final Color color; final BwThemeExtension ext;
  const _ImpactTile({required this.label, required this.value,
    required this.color, required this.ext});
  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: ext.glass1, borderRadius: BorderRadius.circular(8),
      border: Border.all(color: ext.border1)),
    child: Column(children: [
      Text(label, style: AppTextStyles.monoSm(ext.t3).copyWith(fontSize: 7)),
      const SizedBox(height: 4),
      Text(value, style: AppTextStyles.monoMd(color)
        .copyWith(fontWeight: FontWeight.w700, fontSize: 14)),
    ])));
}
