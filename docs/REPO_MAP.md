# Compact Code & Symbol Map

> Auto-generated via `python3 scripts/gen_repo_map.py` (0 LLM tokens). Read this before scanning raw files.

- **L10n & Content:** 7 ARB keys (`en/de/es/fr/tr`), 0 content packs (``)

## `lib/` Modules
- `lib/app/router.dart` — providers: appRouterProvider
- `lib/app/theme.dart` — types: AppTheme
- `lib/core/alarm/alarm_service.dart` — types: AlarmCapabilities, AlarmService; providers: alarmServiceProvider, alarmCapabilitiesProvider
- `lib/core/database/app_database.dart` — types: Alarms, AppDatabase; providers: appDatabaseProvider, alarmsStreamProvider
- `lib/core/iap/storekit_service.dart` — types: StorePurchaseStatus, StoreProductInfo, StoreKitService; providers: storeKitServiceProvider
- `lib/core/preferences/preferences_service.dart` — types: PreferencesService; providers: sharedPreferencesProvider, preferencesServiceProvider, brightnessOverrideProvider, localeOverrideProvider
- `lib/features/home/presentation/home_screen.dart` — types: HomeScreen
- `lib/main.dart` — types: StarterApp

## `ios/Runner/` Bridges & Config
- `ios/Runner/AlarmKitBridge.swift` — types: AlarmKitBridge; channels: com.app.alarmkit/events, com.app.alarmkit/methods
- `ios/Runner/AppDelegate.swift` — types: AppDelegate
- `ios/Runner/StoreKit2Bridge.swift` — types: StoreKit2Bridge; channels: com.app.storekit2/methods

## `test/` Suites
- `test/alarm_service_test.dart`
- `test/app_database_test.dart`
- `test/home_screen_test.dart`
- `test/preferences_service_test.dart`
- `test/storekit_service_test.dart`
