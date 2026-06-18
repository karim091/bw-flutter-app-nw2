// ─────────────────────────────────────────────────────────────────
// HomeScreen — Plan B dashboard UI
// View only reads state from HomeViewModel.
// No business logic here.
// ─────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../viewmodel/home_viewmodel.dart';
import '../widgets/hud_header.dart';
import '../widgets/time_blocks_strip.dart';
import '../widgets/biz_visualizer.dart';
import '../../shared/widgets/bw_glass_card.dart';
import '../../shared/widgets/bw_stat_block.dart';
import '../../shared/widgets/bw_inventory_bar.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/formatters.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final state = vm.state;
    final ext = BwThemeExtension.of(context);

    if (state.isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: ext.accent)),
      );
    }

    final biz = state.business;
    if (biz == null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.go(AppRoutes.welcome),
      );
      return const SizedBox.shrink();
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: vm.refresh,
        color: ext.accent,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.of(context).padding.top + 8,
                16,
                100,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([

                  // ── HUD Header ────────────────────────────────
                  HudHeader(
                    bizName: biz.name,
                    dayNumber: biz.dayNumber,
                    cash: biz.cash,
                    block: biz.currentBlock,
                  ).animate().fadeIn(duration: 200.ms),

                  const SizedBox(height: 10),

                  // ── Time blocks strip ─────────────────────────
                  TimeBlocksStrip(
                    currentBlock: biz.currentBlock,
                    onAdvance: vm.advanceTimeBlock,
                  ).animate().fadeIn(delay: 50.ms),

                  const SizedBox(height: 10),

                  // ── Business visualizer ───────────────────────
                  BizVisualizer(bizType: biz.type)
                      .animate()
                      .fadeIn(delay: 80.ms),

                  const SizedBox(height: 12),

                  // ── XP bar ────────────────────────────────────
                  BWGlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('FOUNDER XP — PERMANENT',
                                style: AppTextStyles.monoSm(ext.accentViolet)),
                            Text('${biz.xp} / ${(biz.levelFromXp + 1) * 50}',
                                style: AppTextStyles.monoSm(ext.t3)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: biz.xpProgress,
                            backgroundColor: ext.border1,
                            valueColor: AlwaysStoppedAnimation(ext.accentViolet),
                            minHeight: 3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${biz.xpToNextLevel} XP to Level ${biz.levelFromXp + 2}'
                          '${biz.levelFromXp + 2 == 5 ? " · Delivery unlocks" : ""}',
                          style: AppTextStyles.monoSm(ext.t3),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 100.ms),

                  const SizedBox(height: 12),

                  // ── 2×2 KPI grid ──────────────────────────────
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.7,
                    children: [
                      BwStatBlock(
                        label: 'REVENUE TODAY',
                        value: Fmt.cash(biz.revenueToday),
                        delta: '↑ +12% VS YESTERDAY',
                        valueColor: ext.accent,
                        deltaColor: ext.upColor,
                      ),
                      BwStatBlock(
                        label: 'REPUTATION',
                        value: '${biz.reputation}',
                        delta: '↑ +6 THIS WEEK',
                        valueColor: ext.accentViolet,
                        deltaColor: ext.upColor,
                      ),
                      BwStatBlock(
                        label: 'CUSTOMERS',
                        value: '${biz.customersToday}',
                        delta: 'TODAY SO FAR',
                        valueColor: ext.upColor,
                        deltaColor: ext.t3,
                      ),
                      BwStatBlock(
                        label: 'JUDGMENT',
                        value: biz.judgmentGrade,
                        delta: '↑ +7 PTS',
                        valueColor: ext.accentAmber,
                        deltaColor: ext.upColor,
                      ),
                    ],
                  ).animate().fadeIn(delay: 120.ms),

                  const SizedBox(height: 12),

                  // ── Week revenue sparkline ────────────────────
                  _SectionHeader(
                    title: '7-DAY REVENUE',
                    action: 'DETAIL ›',
                    onAction: () {},
                  ),
                  BWGlassCard(
                    padding: const EdgeInsets.all(14),
                    child: SizedBox(
                      height: 70,
                      child: BarChart(_buildWeekChart(context, biz.weekRevenue, ext)),
                    ),
                  ).animate().fadeIn(delay: 140.ms),

                  const SizedBox(height: 12),

                  // ── Inventory ─────────────────────────────────
                  _SectionHeader(
                    title: 'INVENTORY',
                    action: 'REORDER ›',
                    onAction: () => context.go(AppRoutes.market),
                  ),
                  BWGlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    child: Column(
                      children: state.inventory
                          .map((item) => BwInventoryBar(item: item))
                          .toList(),
                    ),
                  ).animate().fadeIn(delay: 160.ms),

                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  BarChartData _buildWeekChart(
    BuildContext context,
    List<double> week,
    BwThemeExtension ext,
  ) {
    final max = week.reduce((a, b) => a > b ? a : b);
    return BarChartData(
      barTouchData: BarTouchData(enabled: false),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true, reservedSize: 16,
            getTitlesWidget: (v, _) {
              const days = ['M','T','W','T','F','S','S'];
              final isToday = v.toInt() == 6;
              return Text(days[v.toInt()],
                  style: AppTextStyles.monoSm(isToday ? ext.accent : ext.t3));
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      gridData: const FlGridData(show: false),
      barGroups: List.generate(7, (i) => BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: week[i],
            color: i == 6 ? ext.accent : ext.border2,
            width: 16,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
          ),
        ],
      )),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title, action;
  final VoidCallback onAction;
  const _SectionHeader({required this.title, required this.action, required this.onAction});

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title, style: AppTextStyles.monoSm(ext.t3)),
        GestureDetector(
          onTap: onAction,
          child: Text(action, style: AppTextStyles.monoSm(ext.accent)),
        ),
      ]),
    );
  }
}