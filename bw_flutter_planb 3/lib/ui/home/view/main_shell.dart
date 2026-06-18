import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../shared/widgets/bw_bottom_nav.dart';
import '../../events/viewmodel/events_viewmodel.dart';

/// Shell wraps the bottom navigation around the current tab child.
class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Watch badge count from Events ViewModel — non-blocking
    final badge = context.watch<EventsViewModel>().state.totalBadgeCount;
    return Scaffold(
      body: child,
      bottomNavigationBar: BwBottomNav(badgeCount: badge),
    );
  }
}