import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/router/app_router.dart';
import '../viewmodel/operation_viewmodel.dart';

class OperationScreen extends StatelessWidget {
  const OperationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OperationViewModel>();
    final ext = BwThemeExtension.of(context);
    final biz = vm.business;
    final level = biz?.level ?? 1;
    final xpProgress = biz?.xpProgress ?? 0.0;

    final tiles = [
      _Tile('◧', 'Menu & Pricing',    'Items, prices, margin',      false, 1,  AppRoutes.menu,    ext.accent),
      _Tile('◈', 'Hiring & Team',     'Staff roster, candidates',   false, 1,  AppRoutes.hiring,  ext.accent),
      _Tile('◉', 'Contracts',         'Leases, licenses, deals',    false, 1,  null,              ext.accent),
      _Tile('◇', 'Invoices',          'Every purchase logged',      false, 1,  null,              ext.accent),
      _Tile('⊞', 'Reconciliation',    'Cash audit & variance',      false, 1,  null,              ext.accent),
      _Tile('▲', 'Leaderboard',       'Metro City rankings',        false, 1,  null,              ext.accent),
      _Tile('♻', 'Recovery',          'Comeback & rescue ops',      false, 1,  null,              ext.accent),
      _Tile('🛵', 'Delivery',          'Couriers & fleet ops',       true,  5,  null,              ext.accentAmber),
      _Tile('🤖', 'AI Managers',       'Delegate operations',        true,  10, null,              ext.t3),
      _Tile('📊', 'Portfolio',         'Analytics D/W/M/Y',          true,  15, null,              ext.t3),
      _Tile('🌆', 'City Map',          'Metro district view',        true,  15, null,              ext.t3),
    ];

    return Scaffold(
      backgroundColor: ext.canvas,
      body: SafeArea(
        child: CustomScrollView(slivers: [
          SliverPadding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('OPERATION', style: AppTextStyles.display2(ext.t1)),
                Text('LEVEL $level · BUSINESS CONTROL CENTRE',
                  style: AppTextStyles.monoSm(ext.t3)),
                const SizedBox(height: 10),
                // XP bar
                Container(padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: ext.accentViolet.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: ext.accentViolet.withOpacity(0.2))),
                  child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('FOUNDER XP — PERMANENT, NEVER LOST',
                        style: AppTextStyles.monoSm(ext.accentViolet)),
                      Text('${biz?.xp ?? 0} XP',
                        style: AppTextStyles.monoSm(ext.t3)),
                    ]),
                    const SizedBox(height: 6),
                    ClipRRect(borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: xpProgress, minHeight: 3,
                        backgroundColor: ext.border1,
                        valueColor: AlwaysStoppedAnimation(ext.accentViolet))),
                    const SizedBox(height: 4),
                    Text('${biz?.xpToNextLevel ?? 50} XP to Level ${level + 1}'
                      '${level + 1 == 5 ? " · Delivery unlocks" : ""}',
                      style: AppTextStyles.monoSm(ext.t3)),
                  ])).animate().fadeIn(),
                const SizedBox(height: 16),
                Text('CORE TOOLS', style: AppTextStyles.monoSm(ext.t3)),
                const SizedBox(height: 8),
              ]))),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8,
                childAspectRatio: 1.5),
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  if (i >= tiles.length) return null;
                  final t = tiles[i];
                  if (t.locked && i == 7) {
                    // Show section header before locked tiles
                  }
                  return _OpTile(tile: t, level: level, ext: ext)
                    .animate().fadeIn(delay: (i * 35).ms);
                },
                childCount: tiles.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ]),
      ),
    );
  }
}

class _Tile {
  final String icon, name, desc; final bool locked;
  final int requiredLevel; final String? route; final Color color;
  const _Tile(this.icon, this.name, this.desc, this.locked,
    this.requiredLevel, this.route, this.color);
}

class _OpTile extends StatelessWidget {
  final _Tile tile; final int level; final BwThemeExtension ext;
  const _OpTile({required this.tile, required this.level, required this.ext});

  bool get _isAvailable => level >= tile.requiredLevel;

  @override
  Widget build(BuildContext context) {
    final available = _isAvailable;
    return GestureDetector(
      onTap: available && tile.route != null
        ? () => context.push(tile.route!)
        : available ? () => _showComingSoon(context) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: available ? ext.glass1 : ext.glass1.withOpacity(0.4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: available
            ? (tile.color == ext.accentAmber && !available ? ext.accentAmber.withOpacity(0.3) : ext.border1)
            : ext.border1.withOpacity(0.5))),
        child: Stack(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 34, height: 34, decoration: BoxDecoration(
              color: available ? tile.color.withOpacity(0.12) : ext.glass1,
              borderRadius: BorderRadius.circular(8)),
              child: Center(child: Text(tile.icon, style: TextStyle(
                fontSize: 16, color: available ? null : ext.t3)))),
            const SizedBox(height: 8),
            Text(tile.name, style: AppTextStyles.monoSm(available ? ext.t1 : ext.t3)
              .copyWith(fontWeight: FontWeight.w700, fontSize: 10)),
            const SizedBox(height: 2),
            Text(tile.desc, style: AppTextStyles.body2(available ? ext.t3 : ext.t3.withOpacity(0.5))
              .copyWith(fontSize: 10),
              maxLines: 2, overflow: TextOverflow.ellipsis),
          ]),
          if (!available) Positioned(top: 0, right: 0,
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(color: tile.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(5)),
              child: Text('LV.${tile.requiredLevel}',
                style: AppTextStyles.monoSm(tile.color).copyWith(fontSize: 8)))),
          if (available && tile.locked) Positioned(top: 0, right: 0,
            child: Container(width: 8, height: 8,
              decoration: BoxDecoration(color: ext.upColor, shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: ext.upColor.withOpacity(0.5), blurRadius: 4)]))),
        ]),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${tile.name} — coming soon',
        style: AppTextStyles.body2(BwThemeExtension.of(context).canvas)),
      backgroundColor: BwThemeExtension.of(context).accentViolet,
      duration: const Duration(seconds: 2)));
  }
}
