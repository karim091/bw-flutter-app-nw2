import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/router/app_router.dart';

class BwBottomNav extends StatelessWidget {
  final int badgeCount;
  const BwBottomNav({super.key, this.badgeCount = 0});

  static const _tabs = [
    _NavTab(label: 'HOME',   icon: '⌂', route: AppRoutes.home),
    _NavTab(label: 'EVENTS', icon: '⚡', route: AppRoutes.events, hasBadge: true),
    _NavTab(label: 'JOURNAL',icon: '◉', route: AppRoutes.journal),
    _NavTab(label: 'MARKET', icon: '◈', route: AppRoutes.market),
    _NavTab(label: 'OPS',    icon: '⚙', route: AppRoutes.operation),
  ];

  int _currentIndex(String location) {
    if (location.startsWith(AppRoutes.events))    return 1;
    if (location.startsWith(AppRoutes.journal))   return 2;
    if (location.startsWith(AppRoutes.market))    return 3;
    if (location.startsWith(AppRoutes.operation)) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final location = GoRouterState.of(context).uri.toString();
    final current = _currentIndex(location);

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF090C18).withOpacity(0.92)
            : const Color(0xFFFFFDF8).withOpacity(0.94),
        border: Border(top: BorderSide(color: ext.border2, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: _tabs.asMap().entries.map((entry) {
              final i = entry.key;
              final tab = entry.value;
              final isOn = i == current;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.go(tab.route),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(clipBehavior: Clip.none, children: [
                        Text(tab.icon, style: TextStyle(
                          fontSize: isOn ? 20 : 18,
                          color: isOn ? ext.accent : ext.t3,
                        )),
                        if (tab.hasBadge && badgeCount > 0)
                          Positioned(
                            top: -4, right: -8,
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: ext.downColor,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                badgeCount > 9 ? '9+' : '$badgeCount',
                                style: const TextStyle(
                                  color: Colors.white, fontSize: 8,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'JetBrainsMono',
                                ),
                              ),
                            ),
                          ),
                        if (isOn)
                          Positioned(
                            bottom: -10, left: 0, right: 0,
                            child: Center(
                              child: Container(
                                width: 4, height: 4,
                                decoration: BoxDecoration(
                                  color: ext.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                      ]),
                      const SizedBox(height: 3),
                      Text(tab.label, style: AppTextStyles.monoSm(
                        isOn ? ext.accent : ext.t3,
                      )),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NavTab {
  final String label, icon, route;
  final bool hasBadge;
  const _NavTab({
    required this.label, required this.icon, required this.route,
    this.hasBadge = false,
  });
}