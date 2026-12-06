# NailFree — Stop Nail Biting

NailFree is an iOS-first Flutter app for adults to notice nail biting, practice
comfortable alternatives and privately record their progress. It uses a
five-language questionnaire, an offline personalized plan, StoreKit 2 access,
and a protected local photo journal.

## Set up and verify

In the managed Linux workspace, run `bash scripts/setup_cloud_env.sh` from the
repository. It installs or reuses the workspace Flutter SDK, fetches packages,
generates localizations and Drift code, then runs the quality gate. Set
`NAILFREE_TOOLCHAIN_ROOT` to reuse an SDK directory on another cloud machine.

With Flutter already available:

```sh
flutter pub get
flutter gen-l10n
dart run build_runner build
bash scripts/verify.sh
```

For iOS, use macOS with Xcode 26 and CocoaPods. Fetch packages, then open
`ios/Runner.xcworkspace`. The `NailFreeStoreKit` scheme uses a local fixture
that can be exercised without real purchases. See
[Monetization](docs/MONETIZATION.md) for SDK settings, fixture IDs and
production configuration. Runner and its widget extension need matching
signing configuration.

## Product and verification records

- [Build log](docs/BUILD_LOG.md)
- [Product research](docs/PRODUCT_RESEARCH.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Personalization and evidence](docs/PERSONALIZATION_AND_EVIDENCE.md)
- [Photo processing and privacy](docs/PHOTO_PROCESSING.md)
- [Growth configuration](docs/GROWTH_CONFIGURATION.md)
- [App Store metadata draft](docs/APP_STORE_METADATA.md)
- [Mac and device checklist](docs/MAC_SIMULATOR_CHECKLIST.md)
