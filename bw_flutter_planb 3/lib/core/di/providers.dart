// ─────────────────────────────────────────────────────────────────
// providers.dart — Dependency injection setup
// Per Flutter guide architecture case study on DI:
// "Provide dependencies at the top of the widget tree"
// Uses Provider package (ChangeNotifierProvider + Provider)
// ─────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/theme_provider.dart';
import '../../data/services/local/database_service.dart';
import '../../data/services/remote/api_service.dart';
import '../../data/repositories/business_repository_impl.dart';
import '../../data/repositories/journal_repository_impl.dart';
import '../../data/repositories/inventory_repository_impl.dart';
import '../../domain/repositories/business_repository.dart';
import '../../domain/repositories/journal_repository.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../ui/home/viewmodel/home_viewmodel.dart';
import '../../ui/events/viewmodel/events_viewmodel.dart';
import '../../ui/journal/viewmodel/journal_viewmodel.dart';
import '../../ui/market/viewmodel/market_viewmodel.dart';
import '../../ui/operation/viewmodel/operation_viewmodel.dart';
import '../../ui/onboarding/viewmodel/onboarding_viewmodel.dart';

/// Wraps the entire app in all required providers.
/// Construction order matters: services → repositories → viewmodels.
Widget buildProviderTree(Widget child) {
  // ── Singletons (services) ─────────────────────────────────────
  final dbService  = DatabaseService();
  final apiService = ApiService();

  // ── Repositories (constructed with service dependencies) ──────
  final bizRepo = BusinessRepositoryImpl(dbService);
  final jrnRepo = JournalRepositoryImpl(dbService);
  final invRepo = InventoryRepositoryImpl(dbService);

  return MultiProvider(
    providers: [
      // ── Theme ──────────────────────────────────────────────────
      ChangeNotifierProvider<ThemeProvider>(
        create: (_) => ThemeProvider(),
      ),

      // ── Repository singletons (provided as interfaces) ─────────
      Provider<BusinessRepository>.value(value: bizRepo),
      Provider<JournalRepository>.value(value: jrnRepo),
      Provider<InventoryRepository>.value(value: invRepo),

      // ── ViewModels ─────────────────────────────────────────────
      // Created lazily — only instantiated when first read.
      // Each ViewModel gets its dependencies via constructor injection.
      ChangeNotifierProvider<OnboardingViewModel>(
        create: (ctx) => OnboardingViewModel(
          businessRepo: ctx.read<BusinessRepository>(),
        ),
      ),
      ChangeNotifierProvider<HomeViewModel>(
        create: (ctx) => HomeViewModel(
          businessRepo: ctx.read<BusinessRepository>(),
          inventoryRepo: ctx.read<InventoryRepository>(),
        ),
      ),
      ChangeNotifierProvider<EventsViewModel>(
        create: (ctx) => EventsViewModel(
          businessRepo: ctx.read<BusinessRepository>(),
          apiService: apiService,
        ),
      ),
      ChangeNotifierProvider<JournalViewModel>(
        create: (ctx) => JournalViewModel(
          journalRepo: ctx.read<JournalRepository>(),
        ),
      ),
      ChangeNotifierProvider<MarketViewModel>(
        create: (ctx) => MarketViewModel(
          inventoryRepo: ctx.read<InventoryRepository>(),
          businessRepo: ctx.read<BusinessRepository>(),
          apiService: apiService,
        ),
      ),
      ChangeNotifierProvider<OperationViewModel>(
        create: (ctx) => OperationViewModel(
          businessRepo: ctx.read<BusinessRepository>(),
        ),
      ),
    ],
    child: child,
  );
}