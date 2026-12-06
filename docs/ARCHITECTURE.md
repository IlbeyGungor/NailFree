# NailFree architecture

NailFree targets iOS 17 and later. The Flutter quiz, scoring, activities and
tracking layers are platform-independent. iOS supplies purchases, reminders,
camera and photo selection, exports and the WidgetKit shortcut. Android has a
Flutter application scaffold. It has no production purchase or media bridge.

## Startup and access

`NailFreeApp` loads preferences before showing the app. A local quiz draft
stores a stable step ID and answer IDs. Completing the plan preview opens
`NailFreeAccessGate`. The gate checks verified StoreKit 2 entitlements before
mounting the premium dashboard and closes premium routes if access is lost.
Care guidance, settings, restore and subscription management remain reachable
without premium access. A widget link requests the brief practice route and
still passes through access checks.

## Local data

- SharedPreferences holds quiz answers, preferences, reminder time, the review
  request marker, and aggregate event counts.
- Drift schema version 2 adds `HabitEvents` alongside the starter alarms
  table. Events retain the user's calendar day at entry so travel cannot
  silently reclassify past entries. Unknown and missing days do not confirm a
  streak.
- Photos and their index live in a protected Application Support directory
  excluded from backup. Exported media is generated locally and explicitly
  shared by the user. Photo paths and observations do not enter event counters.
- The data settings route exports user records via the system share sheet. It
  deletes the photo journal, habit-event rows, reminder and preferences on
  request. App Store subscriptions are managed separately.

## Content and locale

Flutter's device locale negotiation resolves the supported ARB locale for
System mode. Features use the resolved `Localizations.localeOf(context)`
language for bundled educational content and localized formatting. Questionnaire
IDs and database values stay locale-independent. Review prompts are best
effort after a completed Day 3 or later guided activity and are capped per
local installation state.

## Native integration

The Xcode workspace contains Runner and a WidgetKit extension. Plugin
registration uses Flutter's implicit engine bridge. A daily system alarm uses
AlarmKit on iOS 26, with local notifications on iOS 17–25. The reminder
copy is neutral when shown outside the application. The practice timer inside
Urge SOS runs in Flutter and can be completed without notification permission.

- [Personalization and evidence](PERSONALIZATION_AND_EVIDENCE.md)
- [Monetization](MONETIZATION.md)
- [Growth configuration](GROWTH_CONFIGURATION.md)
- [Device verification](MAC_SIMULATOR_CHECKLIST.md)
