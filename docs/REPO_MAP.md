# Compact Code & Symbol Map

> Auto-generated via `python3 scripts/gen_repo_map.py` (0 LLM tokens). Read this before scanning raw files.

- **L10n & Content:** 372 ARB keys (`en/de/es/fr/tr`), 0 content packs (``)

## `lib/` Modules
- `lib/app/local_events.dart` — types: LocalEvents
- `lib/app/nailfree_logo.dart` — types: NailFreeLogo
- `lib/app/nailfree_native.dart` — types: NailFreeNative
- `lib/app/nailfree_settings.dart` — types: NailFreeSettings, _NailFreeSettingsState
- `lib/app/router.dart` — providers: appRouterProvider
- `lib/app/theme.dart` — types: AppTheme
- `lib/core/alarm/alarm_service.dart` — types: AlarmCapabilities, AlarmService; providers: alarmServiceProvider, alarmCapabilitiesProvider
- `lib/core/database/app_database.dart` — types: Alarms, HabitEvents, AppDatabase; providers: appDatabaseProvider, alarmsStreamProvider
- `lib/core/iap/storekit_service.dart` — types: StorePurchaseStatus, StoreProductInfo, StoreKitService; providers: storeKitServiceProvider
- `lib/core/preferences/preferences_service.dart` — types: PreferencesService; providers: sharedPreferencesProvider, preferencesServiceProvider, brightnessOverrideProvider, localeOverrideProvider
- `lib/features/growth/milestone_share.dart` — types: _Metric, _MilestonePreview, _MilestonePreviewState
- `lib/features/home/presentation/home_screen.dart` — types: HomeScreen
- `lib/features/journey/journey_dashboard.dart` — types: JourneyDashboard, _Tab, _JourneyDashboardState, _SosButton, _ActivityScreen, _ActivityScreenState
- `lib/features/journey/journey_log.dart` — types: HabitEventKind, HabitLogging, HabitProgress, TriggerWindow
- `lib/features/journey/journey_progress.dart` — types: JourneyProgressSections, _TriggerInsights, _CountBar
- `lib/features/journey/journey_sos.dart` — types: JourneySosScreen, _Phase, _JourneySosScreenState
- `lib/features/journey/journey_toolkit.dart` — types: JourneyToolkitSections, _JourneyToolkitSectionsState, _FingerNoteScreen, _FingerNoteScreenState
- `lib/features/journey/journey_ui.dart` — types: JourneyLocalizations, JourneySection, JourneyCard, JourneyTile, JourneyRing, _RingPainter
- `lib/features/onboarding/domain/quiz.dart` — types: NailFreeQuiz, QuizQuestion
- `lib/features/onboarding/domain/quiz_copy.dart` — fns: quizText
- `lib/features/onboarding/presentation/hand_map.dart` — types: HandMap, _Hand, _HandPainter
- `lib/features/onboarding/presentation/onboarding_screen.dart` — types: NailFreeOnboardingScreen, _NailFreeOnboardingScreenState, _InfoPanel, _EvidenceCard, _EvidenceCardState, _PrevalenceDots …
- `lib/features/paywall/nailfree_paywall.dart` — types: NailFreeAccessGate, _StoreMessage, _NailFreeAccessGateState
- `lib/features/photos/photo_journal.dart` — types: _Photo, PhotoJournalScreen, _PhotoJournalScreenState, _LinkPhotoScreen, _PhotoTile, _PhotoImage …
- `lib/features/program/program.dart` — types: ProgramFocus, ProgramProfile, ProgramActivity, ProgramEvidence
- `lib/features/program/program_content.dart`
- `lib/main.dart` — types: NailFreeApp, _NailFreeHome, _NailFreeHomeState

## `ios/Runner/` Bridges & Config
- `ios/Runner/AlarmKitBridge.swift` — types: AlarmKitBridge; channels: com.app.alarmkit/events, com.app.alarmkit/methods
- `ios/Runner/AppDelegate.swift` — types: AppDelegate
- `ios/Runner/NailFreePhotoBridge.swift` — types: NailFreePhotoBridge; channels: com.nailfree.photos.storage, com.nailfree/photos
- `ios/Runner/NailFreeShortcutBridge.swift` — types: NailFreeShortcutBridge
- `ios/Runner/SceneDelegate.swift` — types: SceneDelegate
- `ios/Runner/StoreKit2Bridge.swift` — types: StoreKit2Bridge; channels: com.app.storekit2/methods

## `test/` Suites
- `test/alarm_service_test.dart`
- `test/app_database_test.dart`
- `test/home_screen_test.dart`
- `test/journey_test.dart`
- `test/milestone_share_test.dart`
- `test/nailfree_app_test.dart`
- `test/onboarding_test.dart`
- `test/photo_journal_test.dart`
- `test/preferences_service_test.dart`
- `test/program_test.dart`
- `test/storekit_service_test.dart`
