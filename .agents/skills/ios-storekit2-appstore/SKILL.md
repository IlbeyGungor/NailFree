---
name: ios-storekit2-appstore
description: StoreKit 2 in-app purchases and subscriptions for Flutter iOS apps plus App Store Connect readiness (PrivacyInfo.xcprivacy, entitlements, restore purchases, TestFlight, and Review Guidelines). Use when adding monetization, pro features, paywalls, or preparing an iOS app for App Store submission.
---
# iOS StoreKit 2 & App Store Connect Readiness

## StoreKit 2 Integration (iOS 17+)
Since our minimum target is **iOS 17+**, native **StoreKit 2** (`import StoreKit`) is available everywhere without legacy StoreKit 1 workarounds.

### Recommended Architecture
- **Native Swift Bridge (`StoreKit2Bridge.swift`)** or `in_app_purchase` (StoreKit 2 backed):
  - `fetchProducts(List<String> productIds)` -> localized title, description, `displayPrice`, subscription period.
  - `purchase(String productId)` -> handles `Product.purchase()`, `Transaction.verify()`, `transaction.finish()`, and returns entitlement status.
  - `restorePurchases()` -> `try await AppStore.sync()` + iterates `Transaction.currentEntitlements`.
  - `getActiveEntitlements()` -> returns active non-consumable / subscription product IDs.
  - Listen to `Transaction.updates` at app launch so renewals, family sharing, and Ask-to-Buy completions are processed immediately.
- **Offline Entitlement Caching:** Cache active entitlement state locally (e.g., `SharedPreferences` / secure flag) and re-verify via `Transaction.currentEntitlements` on launch so offline users keep their Pro access.

## App Store Connect Readiness Checklist
1. **Paywall & Legal Compliance (Apple Review Guideline 3.1.2):**
   - Clearly display subscription price, billing period, auto-renewal terms, and **Restore Purchases** button.
   - Include clickable links to **Privacy Policy** and **Terms of Use (EULA)**.
2. **Privacy Manifest (`ios/Runner/PrivacyInfo.xcprivacy`):**
   - Declare Required Reason APIs (e.g., `UserDefaults` -> `CA92.1`).
   - Declare data collection (for offline-first apps with no analytics/server, declare "Data Not Collected" in App Store Connect).
3. **Capabilities & Signing:**
   - Enable `In-App Purchase` capability in Xcode (`Runner.entitlements`).
   - Provide a local `.storekit` configuration file (`Products.storekit`) for testing purchases in Xcode / iOS Simulator without App Store Connect network calls.
4. **Metadata & Assets:**
   - App Icon (1024x1024, no alpha/transparency).
   - Localized App Store descriptions & screenshots for `en`, `de`, `es`, `fr`, `tr`.