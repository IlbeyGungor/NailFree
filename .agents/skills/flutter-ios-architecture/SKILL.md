---
name: flutter-ios-architecture
description: Offline-first Flutter iOS app architecture using Riverpod, Drift (SQLite), SharedPreferences, and GoRouter with 120Hz ProMotion performance best practices. Use when scaffolding a new Flutter app, designing features, setting up local persistence, or reviewing state management and performance.
---
# Flutter iOS Offline-First Architecture

## Core Stack
- **State Management:** `flutter_riverpod` (with `AsyncNotifier` / `Notifier` patterns; avoid legacy `StateProvider` for complex state).
- **Relational Local Storage:** `drift` + `sqlite3_flutter_libs` + `path_provider` (single source of truth, reactive `watch()` streams, schema migrations).
- **Key-Value Preferences:** `shared_preferences` (onboarding flags, theme preference, selected locale override, lightweight settings).
- **Navigation:** `go_router` with `CupertinoPage` transitions and stateful shell routes for iOS tab bars.
- **Immutability & Models:** Prefer `const` constructors, immutable value classes, and clean domain/data separation.

## Feature-First Directory Structure
```text
lib/
├── app/
│   ├── app.dart                 # Material/CupertinoApp.router, l10n, theme
│   ├── router.dart              # GoRouter configuration
│   └── theme.dart               # iOS 26 Cupertino + Material adaptive theme
├── core/
│   ├── alarm/                   # AlarmKit + iOS 17+ fallback bridge
│   ├── database/                # Drift AppDatabase, DAOs, migrations
│   ├── iap/                     # StoreKit 2 bridge & entitlement state
│   ├── preferences/             # SharedPreferences wrapper & providers
│   └── utils/                   # Date/time, haptics, logger
├── features/
│   └── <feature_name>/
│       ├── data/                # Repositories, Drift queries
│       ├── domain/              # Pure Dart models & business logic
│       └── presentation/        # Screens, widgets, Riverpod controllers
└── l10n/                        # app_en.arb, app_de.arb, app_es.arb, app_fr.arb, app_tr.arb
```

## Offline-First & 120Hz Performance Rules
1. **No blocking on main isolate:** Run heavy JSON parsing, CSV exports, or crypto in `Isolate.run()`.
2. **Database reactivity:** Expose Drift `Stream`s via Riverpod `StreamProvider` so UI updates automatically without manual refresh calls.
3. **Widget rebuild hygiene:**
   - Use `const` widgets wherever possible.
   - Scope `ref.watch` with `.select(...)` to avoid full-screen rebuilds.
   - Use `ListView.builder` / `SliverList` for dynamic lists; wrap complex animated subtrees in `RepaintBoundary`.
4. **Error & Loading States:** Always handle `AsyncValue.when(data:, loading:, error:)` gracefully with iOS-native `CupertinoActivityIndicator` and retry actions.
5. **Zero-server assumption:** All core features must work 100% offline. Never require network connectivity for app startup or primary flows.