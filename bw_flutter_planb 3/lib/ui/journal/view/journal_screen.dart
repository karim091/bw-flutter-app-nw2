import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../domain/entities/journal_entry.dart';
import '../viewmodel/journal_viewmodel.dart';
import '../../home/viewmodel/home_viewmodel.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});
  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final biz = context.read<HomeViewModel>().state.business;
      if (biz != null) context.read<JournalViewModel>().load(biz.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<JournalViewModel>();
    final ext = BwThemeExtension.of(context);
    final state = vm.state;

    return Scaffold(
      backgroundColor: ext.canvas,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('JOURNAL', style: AppTextStyles.display2(ext.t1)),
              Text('YOUR PERMANENT DECISION RECORD',
                style: AppTextStyles.monoSm(ext.t3)),
            ]),
          ),
          const SizedBox(height: 12),
          // Score card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _JudgmentCard(state: state, ext: ext)
              .animate().fadeIn(delay: 50.ms),
          ),
          const SizedBox(height: 12),
          // Filter tabs
          _FilterTabs(ext: ext, selected: state.selectedCategory,
            onSelect: (c) => vm.filterByCategory(c)),
          const SizedBox(height: 4),
          // Entries
          Expanded(child: state.isLoading
            ? Center(child: CircularProgressIndicator(color: ext.accent))
            : state.entries.isEmpty
              ? _Empty(ext: ext)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: state.entries.length,
                  itemBuilder: (_, i) => _JournalRow(
                    entry: state.entries[i], ext: ext,
                    onTap: () => context.push('/app/journal/${state.entries[i].id}'),
                  ).animate().fadeIn(delay: (i * 40).ms),
                )),
        ]),
      ),
    );
  }
}

class _JudgmentCard extends StatelessWidget {
  final JournalUiState state; final BwThemeExtension ext;
  const _JudgmentCard({required this.state, required this.ext});

  @override
  Widget build(BuildContext context) {
    final comps = state.judgmentComponents;
    final compList = [
      ('DECISIONS', comps['decision'] ?? 40, ext.upColor),
      ('RISK MGT',  comps['risk']     ?? 40, ext.accentViolet),
      ('TIMING',    comps['timing']   ?? 40, ext.accentAmber),
      ('RECOVERY',  comps['recovery'] ?? 40, ext.accent),
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: ext.glass1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ext.border2)),
      child: Row(children: [
        // Ring
        SizedBox(width: 90, height: 90, child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(child: CircularProgressIndicator(
              value: state.overallScore / 100,
              strokeWidth: 5, strokeCap: StrokeCap.round,
              backgroundColor: ext.border1,
              valueColor: AlwaysStoppedAnimation(ext.accent),
            )),
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(state.overallGrade,
                style: AppTextStyles.display3(ext.accent).copyWith(fontSize: 32)),
              Text('${state.overallScore.toStringAsFixed(0)}/100',
                style: AppTextStyles.monoSm(ext.t3)),
            ]),
          ],
        )),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('BUSINESS JUDGMENT SCORE', style: AppTextStyles.monoSm(ext.t3)),
          const SizedBox(height: 8),
          ...compList.map((c) {
            final (lbl, val, color) = c;
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(children: [
                SizedBox(width: 62, child: Text(lbl, style: AppTextStyles.monoSm(ext.t3))),
                const SizedBox(width: 6),
                Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: val / 100, minHeight: 3,
                    backgroundColor: ext.border1,
                    valueColor: AlwaysStoppedAnimation(color)))),
                const SizedBox(width: 6),
                SizedBox(width: 26, child: Text(val.toStringAsFixed(0),
                  style: AppTextStyles.monoSm(color), textAlign: TextAlign.right)),
              ]),
            );
          }),
        ])),
      ]),
    );
  }
}

class _FilterTabs extends StatelessWidget {
  final BwThemeExtension ext; final String? selected;
  final ValueChanged<String?> onSelect;
  const _FilterTabs({required this.ext, required this.selected, required this.onSelect});

  static const _tabs = [
    (null,        'All'),
    ('supplier',  'Supplier'),
    ('staff',     'Staff'),
    ('machine',   'Machine'),
    ('finance',   'Finance'),
  ];

  @override
  Widget build(BuildContext context) => SizedBox(height: 34,
    child: ListView(scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: _tabs.map((t) {
        final (val, lbl) = t;
        final on = val == selected;
        return GestureDetector(
          onTap: () => onSelect(val),
          child: Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: on ? ext.accent.withOpacity(0.08) : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: on ? ext.accent : ext.border1)),
            child: Text(lbl, style: AppTextStyles.monoSm(on ? ext.accent : ext.t3)
              .copyWith(letterSpacing: 0.8)),
          ),
        );
      }).toList()),
  );
}

class _JournalRow extends StatelessWidget {
  final JournalEntry entry; final BwThemeExtension ext; final VoidCallback onTap;
  const _JournalRow({required this.entry, required this.ext, required this.onTap});

  Color get _lineColor => switch (entry.category) {
    JournalCategory.decision  => ext.accentViolet,
    JournalCategory.risk      => ext.accentAmber,
    JournalCategory.recovery  => ext.upColor,
    JournalCategory.timing    => ext.accent,
    JournalCategory.growth    => ext.upColor,
  };

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: IntrinsicHeight(child: Row(children: [
        // Timeline line
        Container(width: 2, decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [_lineColor, _lineColor.withOpacity(0)]),
          borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('DAY ${entry.dayNumber} · ${entry.eventCategory.toUpperCase()}',
              style: AppTextStyles.monoSm(ext.t3)),
            const Spacer(),
            Row(children: [
              _chip('${entry.cashImpact >= 0 ? "+" : ""}\$${entry.cashImpact.abs().toStringAsFixed(0)}',
                entry.cashImpact >= 0 ? ext.upColor : ext.downColor, ext),
              const SizedBox(width: 5),
              _chip('${entry.repImpact >= 0 ? "+" : ""}${entry.repImpact} rep',
                entry.repImpact >= 0 ? ext.upColor : ext.downColor, ext),
            ]),
          ]),
          const SizedBox(height: 4),
          Text(entry.title, style: AppTextStyles.label(ext.t1).copyWith(fontSize: 13)),
          const SizedBox(height: 4),
          Text('💡 ${entry.lesson}', style: AppTextStyles.body2(ext.t2)
            .copyWith(fontSize: 11, fontStyle: FontStyle.italic),
            maxLines: 2, overflow: TextOverflow.ellipsis),
        ])),
        const SizedBox(width: 8),
        Icon(Icons.chevron_right, color: ext.t3, size: 18),
      ])),
    ),
  );

  Widget _chip(String text, Color color, BwThemeExtension ext) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
    child: Text(text, style: AppTextStyles.monoSm(color).copyWith(fontWeight: FontWeight.w700)));
}

class _Empty extends StatelessWidget {
  final BwThemeExtension ext;
  const _Empty({required this.ext});
  @override
  Widget build(BuildContext context) => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text('◈', style: TextStyle(fontSize: 40, color: ext.accentViolet)),
      const SizedBox(height: 12),
      Text('NO ENTRIES YET', style: AppTextStyles.display3(ext.t1).copyWith(fontSize: 22)),
      const SizedBox(height: 8),
      Text('Resolve events to start building\nyour permanent decision record.',
        style: AppTextStyles.body2(ext.t2), textAlign: TextAlign.center),
    ],
  ).animate().fadeIn());
}
