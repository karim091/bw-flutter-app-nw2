# Business World Flutter App — Architecture

Strictly follows [docs.flutter.dev/app-architecture/guide](https://docs.flutter.dev/app-architecture/guide)

---

## Layer diagram

```
┌─────────────────────────────────────────────────────────────────┐
│  UI LAYER                                                       │
│  View (Widgets)  ←reads state─  ViewModel (ChangeNotifier)     │
│  Screens in lib/ui/*/view/       lib/ui/*/viewmodel/            │
│  Shared widgets lib/ui/shared/   Calls commands on user input   │
└────────────────────────────┬────────────────────────────────────┘
                             │ repository interfaces (abstractions)
┌────────────────────────────▼────────────────────────────────────┐
│  DOMAIN LAYER (pure Dart — zero Flutter/package imports)        │
│  Entities: lib/domain/entities/   (Business, GameEvent, etc.)   │
│  Repository interfaces: lib/domain/repositories/                │
└────────────────────────────┬────────────────────────────────────┘
                             │ repository implementations
┌────────────────────────────▼────────────────────────────────────┐
│  DATA LAYER                                                     │
│  Repositories: lib/data/repositories/ (orchestrate local+remote)│
│  Local:  lib/data/services/local/database_service.dart (SQLite) │
│  Remote: lib/data/services/remote/api_service.dart  (HTTP)      │
└─────────────────────────────────────────────────────────────────┘
```

---

## File map

```
lib/
├── main.dart                         ← App entry. buildProviderTree(). GoRouter.
│
├── core/
│   ├── theme/
│   │   ├── app_colors.dart           ← ALL Color values. Night + Day palettes.
│   │   ├── app_text_styles.dart      ← BebasNeue / SpaceGrotesk / JetBrainsMono
│   │   ├── app_theme.dart            ← ThemeData + BwThemeExtension (custom tokens)
│   │   └── theme_provider.dart       ← ChangeNotifier: polls clock every 30s
│   ├── router/app_router.dart        ← GoRouter: all routes, redirect guard
│   ├── di/providers.dart             ← MultiProvider tree (DI root)
│   └── utils/formatters.dart         ← Fmt.cash(), Fmt.delta(), etc.
│
├── domain/                           ← PURE DART. No Flutter. No packages.
│   ├── entities/
│   │   ├── business.dart             ← Business, BusinessType, TimeBlock
│   │   ├── game_event.dart           ← GameEvent, EventChoice, EventOutcome
│   │   ├── journal_entry.dart        ← JournalEntry
│   │   ├── inventory_item.dart       ← InventoryItem
│   │   ├── supplier.dart             ← Supplier, SupplierItem
│   │   └── transaction.dart          ← AppTransaction
│   └── repositories/                 ← Abstract interfaces (contracts)
│       ├── business_repository.dart
│       ├── event_repository.dart
│       ├── journal_repository.dart
│       └── inventory_repository.dart
│
├── data/
│   ├── services/
│   │   ├── local/database_service.dart   ← SQLite via sqflite
│   │   └── remote/api_service.dart       ← HTTP via dart:http → FastAPI
│   └── repositories/                     ← Implementations (local-first)
│       ├── business_repository_impl.dart
│       ├── journal_repository_impl.dart
│       └── inventory_repository_impl.dart
│
└── ui/
    ├── shared/widgets/               ← Reused across features
    │   ├── bw_glass_card.dart        ← Primary surface (reads BwThemeExtension)
    │   ├── bw_cta_button.dart        ← 3-style CTA (primary/ghost/danger)
    │   ├── bw_stat_block.dart        ← KPI stat tile
    │   ├── bw_bottom_nav.dart        ← 5-tab bar with badge
    │   ├── bw_learn_card.dart        ← 💡 LEARN — always at top of scroll
    │   └── bw_inventory_bar.dart     ← Progress bar with color thresholds
    │
    ├── home/
    │   ├── view/
    │   │   ├── main_shell.dart       ← Persistent shell with bottom nav
    │   │   └── home_screen.dart      ← Dashboard (HUD, stats, chart, inventory)
    │   ├── viewmodel/home_viewmodel.dart
    │   └── widgets/
    │       ├── hud_header.dart
    │       ├── time_blocks_strip.dart
    │       └── biz_visualizer.dart   ← Animated CustomPainter scene
    │
    ├── events/{view,viewmodel,widgets}/
    ├── journal/{view,viewmodel,widgets}/
    ├── market/{view,viewmodel,widgets}/
    ├── operation/{view,viewmodel,widgets}/
    └── onboarding/{view,viewmodel,widgets}/

test/
├── unit/
│   ├── domain/business_test.dart     ← Entity logic (pure Dart, no mocks needed)
│   └── viewmodel/home_viewmodel_test.dart  ← VM tests with mocktail mocks
├── widget/home_screen_test.dart      ← Widget tests with Provider injection
└── integration/                      ← Full app flow tests
```

---

## Key architecture decisions (per Flutter guide)

### 1. ViewModel = ChangeNotifier
The guide recommends ChangeNotifier for ViewModels.
Each ViewModel exposes:
- **State** (read-only getters the View consumes via `context.watch<VM>()`)
- **Commands** (async methods the View calls on user input)

```dart
// View reads state:
final vm = context.watch<HomeViewModel>();
Text(vm.state.business?.name ?? '');

// View calls command:
ElevatedButton(onPressed: vm.advanceTimeBlock, child: Text('Next'));
```

### 2. Repository = bridge between UI and data
Views never call `DatabaseService` or `ApiService` directly.
Only `Repository` implementations do.

```
View → ViewModel → Repository → {DatabaseService, ApiService}
```

### 3. Dependency injection via Provider
Services and repositories are constructed once at the app root,
then provided to ViewModels via constructor injection in `providers.dart`.
ViewModels never use service locators.

### 4. Domain layer = pure Dart
`lib/domain/` has zero Flutter, sqflite, or http imports.
This lets you test every business rule with plain `dart test`, no widget pump needed.

### 5. Local-first, API-enriched
`DatabaseService` (SQLite) is always the source of truth.
`ApiService` (HTTP) is called in background; game never blocks on it.
If offline, the local outcome stands.

---

## Run

```bash
flutter pub get
flutter run

# With backend:
flutter run --dart-define=API_BASE_URL=https://api.businessworld.app

# Tests:
flutter test
flutter test test/unit/
flutter test test/widget/
```