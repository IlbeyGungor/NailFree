# NailFree QA evidence

The four screenshots and six-second interaction recording show actual Flutter
widgets rendered in a browser test harness at a 390 × 844 phone viewport.
The harness renders onboarding with preset local step positions so each
visual state can be checked independently. The growth recording drags the
reference-growth slider. These captures are for engineering QA.

| Artifact | Verified view |
| --- | --- |
| [Onboarding light](onboarding-light.png) | English introduction and payment disclosure |
| [Hand map dark](hand-map-dark.png) | German hand selection in OLED theme |
| [Growth reference](growth-reference.png) | Turkish study card and localized decimal formatting |
| [Plan preview dark](personal-plan-dark.png) | English plan summary and first activity |
| [Growth slider recording](growth-interaction.mp4) | Reference calculation updates while dragging |

The Linux workspace supports Flutter tests and static inspection of the Xcode
project, property lists and icon files. Signed iOS builds, native SDK type
checking and simulator/device behavior require the
[Mac and device checklist](../MAC_SIMULATOR_CHECKLIST.md).

## Automated results

`bash scripts/verify.sh` passed with Flutter 3.50.2 and Dart 3.14.2. It checked
372 ARB keys in five languages, formatting, static analysis and all 39 Flutter
tests, then regenerated the repository map. The tests exercise locale
resolution, onboarding branching, study calculations, personalization,
Drift persistence and migration, the SOS timer, the paywall with mocked
StoreKit, and photo and milestone flows with mocked iOS channels.

## Release work requiring access or approval

1. Sign Runner and NailFreeWidgets on a Mac with Xcode 26 and run the simulator
   and physical-device checklist. Prioritize camera and picker permissions,
   private storage and export cleanup, StoreKit restore/expiry/refunds,
   AlarmKit versus local notifications, and the widget's premium shortcut.
2. Provide the approved bundle identifier, matching Apple signing team,
   production monthly/yearly product IDs and sandbox account. Supply the
   public privacy policy, support URLs and verified NailFree store link before
   submission or branded link distribution.
3. Enable guest passes, attribution-based referrals, cross-promotion and
   developer catalog only when approved links and genuine offer or attribution
   infrastructure are available. These campaigns are optional for launch.

No production purchase or App Store Connect action was performed.
