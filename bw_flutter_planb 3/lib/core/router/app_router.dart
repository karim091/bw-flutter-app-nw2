// ─────────────────────────────────────────────────────────────────
// AppRouter — GoRouter configuration
// Per Flutter guide: use named routes, never push() directly
// Initial redirect checks if a business exists
// ─────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../ui/onboarding/view/welcome_screen.dart';
import '../../ui/onboarding/view/wizard_screen.dart';
import '../../ui/onboarding/view/ceremony_screen.dart';
import '../../ui/home/view/main_shell.dart';
import '../../ui/home/view/home_screen.dart';
import '../../ui/events/view/events_screen.dart';
import '../../ui/journal/view/journal_screen.dart';
import '../../ui/journal/view/journal_detail_screen.dart';
import '../../ui/market/view/market_screen.dart';
import '../../ui/market/view/checkout_screen.dart';
import '../../ui/operation/view/operation_screen.dart';
import '../../ui/operation/view/hiring_screen.dart';
import '../../ui/operation/view/menu_screen.dart';
import '../../domain/repositories/business_repository.dart';

abstract class AppRoutes {
  static const welcome    = '/';
  static const wizard     = '/wizard';
  static const ceremony   = '/ceremony';
  static const home       = '/app/home';
  static const events     = '/app/events';
  static const journal    = '/app/journal';
  static const journalId  = '/app/journal/:id';
  static const market     = '/app/market';
  static const checkout   = '/app/market/checkout';
  static const operation  = '/app/operation';
  static const hiring     = '/app/operation/hiring';
  static const menu       = '/app/operation/menu';
}

final _rootKey   = GlobalKey<NavigatorState>();
final _shellKey  = GlobalKey<NavigatorState>();

GoRouter buildRouter(BuildContext context) {
  final bizRepo = context.read<BusinessRepository>();

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: AppRoutes.welcome,
    debugLogDiagnostics: false,

    // ── Redirect: skip welcome if business exists ──────────────
    redirect: (ctx, state) async {
      if (state.matchedLocation == AppRoutes.welcome) {
        final has = await bizRepo.hasExistingBusiness();
        if (has) return AppRoutes.home;
      }
      return null;
    },

    routes: [
      // ── Onboarding ──────────────────────────────────────────
      GoRoute(
        path: AppRoutes.welcome,
        pageBuilder: (_, s) => _fade(const WelcomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.wizard,
        pageBuilder: (_, s) => _slide(const WizardScreen()),
      ),
      GoRoute(
        path: AppRoutes.ceremony,
        pageBuilder: (_, s) => _fade(const CeremonyScreen()),
      ),

      // ── Main shell (bottom nav) ──────────────────────────────
      ShellRoute(
        navigatorKey: _shellKey,
        pageBuilder: (ctx, state, child) => NoTransitionPage(
          child: MainShell(child: child),
        ),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (_, s) => _fade(const HomeScreen()),
          ),
          GoRoute(
            path: AppRoutes.events,
            pageBuilder: (_, s) => _fade(const EventsScreen()),
          ),
          GoRoute(
            path: AppRoutes.journal,
            pageBuilder: (_, s) => _fade(const JournalScreen()),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, s) =>
                    JournalDetailScreen(id: int.parse(s.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.market,
            pageBuilder: (_, s) => _fade(const MarketScreen()),
            routes: [
              GoRoute(
                path: 'checkout',
                builder: (_, s) => const CheckoutScreen(),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.operation,
            pageBuilder: (_, s) => _fade(const OperationScreen()),
            routes: [
              GoRoute(path: 'hiring', builder: (_, __) => const HiringScreen()),
              GoRoute(path: 'menu',   builder: (_, __) => const MenuScreen()),
            ],
          ),
        ],
      ),
    ],
  );
}

CustomTransitionPage<void> _fade(Widget child) => CustomTransitionPage(
  child: child,
  transitionDuration: const Duration(milliseconds: 180),
  transitionsBuilder: (_, anim, __, c) =>
      FadeTransition(opacity: anim, child: c),
);

CustomTransitionPage<void> _slide(Widget child) => CustomTransitionPage(
  child: child,
  transitionDuration: const Duration(milliseconds: 260),
  transitionsBuilder: (_, anim, __, c) {
    final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
    return SlideTransition(
      position: Tween(begin: const Offset(0, 0.04), end: Offset.zero)
          .animate(curved),
      child: FadeTransition(opacity: curved, child: c),
    );
  },
);