import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/game_event.dart';
import '../viewmodel/events_viewmodel.dart';
import '../../shared/widgets/bw_learn_card.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EventsViewModel>();
    final ext = BwThemeExtension.of(context);
    final state = vm.state;

    return Scaffold(
      backgroundColor: ext.canvas,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('EVENTS', style: AppTextStyles.display2(ext.t1)),
                  Text(
                    state.urgentEvents.isEmpty
                      ? 'ALL CLEAR — NO ACTIVE EVENTS'
                      : '${state.totalBadgeCount} ITEM${state.totalBadgeCount == 1 ? "" : "S"} REQUIRE ATTENTION',
                    style: AppTextStyles.monoSm(
                      state.urgentEvents.isEmpty ? ext.upColor : ext.downColor)),
                ]),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: ext.glass2,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: ext.border2)),
                  child: Text('DAY ${context.read<EventsViewModel>().state.urgentEvents.isNotEmpty ? "12" : "1"}',
                    style: AppTextStyles.monoSm(ext.t2))),
              ]),
          ),
          const SizedBox(height: 4),
          Expanded(child: state.urgentEvents.isEmpty
            ? _EmptyState(ext: ext)
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                itemCount: state.urgentEvents.length + 1,
                itemBuilder: (_, i) {
                  if (i == 0) return BwLearnCard(
                    text: 'CRITICAL events cost more the longer you wait. Every time block ignored adds ~\$80 in lost sales. Resolve them first.',
                  ).animate().fadeIn();
                  final evt = state.urgentEvents[i - 1];
                  return _EventCard(event: evt, ext: ext, vm: vm)
                    .animate().fadeIn(delay: (i * 60).ms).slideY(begin: 0.04);
                },
              )),
        ]),
      ),
    );
  }
}

class _EventCard extends StatefulWidget {
  final GameEvent event; final BwThemeExtension ext; final EventsViewModel vm;
  const _EventCard({required this.event, required this.ext, required this.vm});
  @override
  State<_EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<_EventCard> {
  bool _expanded = true;

  Color get _borderColor => switch (widget.event.urgency) {
    EventUrgency.critical     => widget.ext.downColor,
    EventUrgency.operational  => widget.ext.accentAmber,
    EventUrgency.opportunity  => widget.ext.accent,
  };
  Color get _bgColor => _borderColor.withOpacity(0.06);
  String get _tag => switch (widget.event.urgency) {
    EventUrgency.critical    => '● CRITICAL',
    EventUrgency.operational => '◆ OPERATIONAL',
    EventUrgency.opportunity => '◇ OPPORTUNITY',
  };

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    final ext = widget.ext;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border(
            left: BorderSide(color: _borderColor, width: 3),
            top: BorderSide(color: _borderColor.withOpacity(0.2)),
            right: BorderSide(color: ext.border1),
            bottom: BorderSide(color: ext.border1),
          ),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Tag
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: _borderColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: _borderColor.withOpacity(0.3))),
            child: Text(_tag, style: AppTextStyles.monoSm(_borderColor)
              .copyWith(fontWeight: FontWeight.w700))),
          const SizedBox(height: 8),
          Text(e.title, style: AppTextStyles.label(ext.t1).copyWith(fontSize: 15)),
          const SizedBox(height: 6),
          Text(e.situation, style: AppTextStyles.body2(ext.t2)),
          if (e.blocksIgnored > 0) ...[
            const SizedBox(height: 6),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: ext.downColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4)),
              child: Text('⚡ IGNORED ${e.blocksIgnored} BLOCK${e.blocksIgnored > 1 ? "S" : ""}'
                ' · EST. EXTRA COST: \$${e.estimatedExtraCost}',
                style: AppTextStyles.monoSm(ext.downColor)
                  .copyWith(fontWeight: FontWeight.w700))),
          ],
          if (_expanded && e.choices.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...e.choices.asMap().entries.map((entry) {
              final i = entry.key; final choice = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: GestureDetector(
                  onTap: () => _resolve(context, i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    decoration: BoxDecoration(
                      color: ext.glass2, borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: ext.border2)),
                    child: Row(children: [
                      Container(width: 22, height: 22,
                        decoration: BoxDecoration(color: ext.glass1,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: ext.border2)),
                        child: Center(child: Text(String.fromCharCode(65 + i),
                          style: AppTextStyles.monoSm(ext.t2)
                            .copyWith(fontWeight: FontWeight.w700)))),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(choice.label,
                            style: AppTextStyles.body2(ext.t1)
                              .copyWith(fontWeight: FontWeight.w600)),
                          if (choice.description.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(choice.description,
                              style: AppTextStyles.body2(ext.t2).copyWith(fontSize: 10)),
                          ],
                        ])),
                    ]),
                  ),
                ),
              );
            }),
          ] else if (!_expanded) ...[
            const SizedBox(height: 6),
            Text('Tap to expand choices', style: AppTextStyles.monoSm(ext.t3)),
          ],
        ]),
      ),
    );
  }

  void _resolve(BuildContext context, int choiceIndex) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _OutcomeSheet(
        event: widget.event, choiceIndex: choiceIndex,
        ext: widget.ext,
        onConfirm: () {
          Navigator.of(ctx).pop();
          widget.vm.resolveEvent(widget.event, choiceIndex);
        },
      ),
    );
  }
}

class _OutcomeSheet extends StatelessWidget {
  final GameEvent event; final int choiceIndex;
  final BwThemeExtension ext; final VoidCallback onConfirm;
  const _OutcomeSheet({required this.event, required this.choiceIndex,
    required this.ext, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    final outcome = event.outcomes[choiceIndex];
    final choice = event.choices[choiceIndex];
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: ext.panel, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ext.border2)),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('OUTCOME PREVIEW', style: AppTextStyles.monoSm(ext.t3)),
          const SizedBox(height: 6),
          Text(choice.label, style: AppTextStyles.label(ext.t1).copyWith(fontSize: 15)),
          const SizedBox(height: 12),
          Row(children: [
            _ImpactChip('\$${outcome.cashDelta >= 0 ? "+" : ""}${outcome.cashDelta.toStringAsFixed(0)}',
              outcome.cashDelta >= 0 ? ext.upColor : ext.downColor, ext),
            const SizedBox(width: 8),
            _ImpactChip('${outcome.repDelta >= 0 ? "+" : ""}${outcome.repDelta} rep',
              outcome.repDelta >= 0 ? ext.upColor : ext.downColor, ext),
            const SizedBox(width: 8),
            _ImpactChip(outcome.isGood ? '✓ GOOD' : '⚠ RISK',
              outcome.isGood ? ext.upColor : ext.accentAmber, ext),
          ]),
          const SizedBox(height: 14),
          Text(outcome.why, style: AppTextStyles.body2(ext.t2)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(color: ext.glass1, borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: ext.border2)),
                child: Text('CANCEL', textAlign: TextAlign.center,
                  style: AppTextStyles.ctaLabel(ext.t2))),
            )),
            const SizedBox(width: 10),
            Expanded(flex: 2, child: GestureDetector(
              onTap: onConfirm,
              child: Container(padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(color: ext.accent, borderRadius: BorderRadius.circular(8)),
                child: Text('CONFIRM CHOICE', textAlign: TextAlign.center,
                  style: AppTextStyles.ctaLabel(ext.canvas))),
            )),
          ]),
          const SizedBox(height: 8),
        ]),
    );
  }
}

class _ImpactChip extends StatelessWidget {
  final String text; final Color color; final BwThemeExtension ext;
  const _ImpactChip(this.text, this.color, this.ext);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: color.withOpacity(0.3))),
    child: Text(text, style: AppTextStyles.monoSm(color)
      .copyWith(fontWeight: FontWeight.w700)),
  );
}

class _EmptyState extends StatelessWidget {
  final BwThemeExtension ext;
  const _EmptyState({required this.ext});
  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text('◎', style: TextStyle(fontSize: 48, color: ext.upColor)),
      const SizedBox(height: 16),
      Text('ALL CLEAR', style: AppTextStyles.display3(ext.t1)),
      const SizedBox(height: 8),
      Text('No events requiring attention.\nAdvance the time block to continue.',
        style: AppTextStyles.body2(ext.t2), textAlign: TextAlign.center),
    ],
  ).animate().fadeIn();
}
