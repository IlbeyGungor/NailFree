# NailFree monetization

NailFree uses Apple's native StoreKit 2 for premium access on iOS. The paywall lists the personalized journey, Urge SOS, photo comparison, hand map, challenges, and insights. Restore, subscription management, the Apple standard EULA, app privacy controls, and care guidance stay available on the paywall.

## Product configuration

Supply the assigned product identifiers at build time with `NAILFREE_MONTHLY_PRODUCT_ID` and `NAILFREE_YEARLY_PRODUCT_ID` Dart defines. For example, with a Dart define JSON file holding the approved IDs, build with `flutter build ipa --dart-define-from-file=nailfree-products.json`. Release builds have no default identifiers. Configure the two auto-renewables in one subscription group. The product list displays the App Store's localized price and validates the actual period against the configured product slot.

Monthly access supports people who want a short period of guided practice. Yearly access suits ongoing photo check-ins, maintenance, and extended programs. Evaluate a non-consumable if purchase and retention data indicate demand from people who prefer permanent access. The app supports one through the optional `NAILFREE_LIFETIME_PRODUCT_ID` define. Product prices and offer availability come from Apple. No trial or promotional offer appears in the current paywall.

Apple requires an in-app restore mechanism, clear subscription information, and ongoing value for auto-renewing subscriptions. Publish the privacy policy at a stable URL in App Store Connect and include the accurate subscription terms in the app metadata before submitting. [App Store Review Guidelines, section 3.1](https://developer.apple.com/app-store/review/guidelines/#payments)

## Entitlement behavior

The Swift bridge grants access from verified `Transaction.currentEntitlements` records for configured product IDs. It filters revoked and superseded transactions and only uses auto-renewable or non-consumable products. StoreKit includes auto-renewable subscriptions in billing grace in this sequence. The bridge finishes verified purchases, observes transaction updates, and refreshes access on app resume and periodically while foregrounded and unlocked. Apple supplies the locally available entitlement information when offline. The premium gate does not trust a saved Flutter preference. Maintain access by querying StoreKit again after purchase, restore, or renewal. [StoreKit currentEntitlements](https://developer.apple.com/documentation/storekit/transaction/currententitlements)

## Verification on macOS and iOS

1. Select the shared `NailFreeStoreKit` scheme in Xcode. Its Run settings use `ios/Runner/Products.storekit`. Use a Debug build to select the isolated local identifiers `local.nailfree.monthly` and `local.nailfree.yearly`. Local prices are fixtures.
2. Run an app build with a signed identity on a supported iOS simulator or device. Confirm that StoreKit shows localized product data, that the displayed period matches the selected product, and that cancelling a payment leaves access locked.
3. In Xcode's StoreKit transaction manager, exercise an approved purchase, interrupted purchase, pending or approval flow, subscription renewal, refund, revocation, billing grace and expiration. Verify that only active, verified transactions grant access. Reopen offline after a successful purchase and verify the locally available verified entitlement.
4. Sign in with an Apple sandbox tester after the product records are approved for testing and an administrator provides the IDs. Disable the local StoreKit configuration. Test purchase, restore on a fresh install, subscription management and billing retry without a real charge. Verify the paywall and legal links in all five languages.

App Store Connect operations and production purchases are outside local verification. Guest passes and referral rewards require verified delivery infrastructure and an approved campaign. The `Products.storekit` fixtures can be used without production product records.
