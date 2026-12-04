---
name: app-store-connect-api
description: Provision and maintain an iOS app in App Store Connect via the ES256 JWT REST API (localizations, ASO metadata, categories, 4+ age rating, App Review contact details, Free pricing, StoreKit 2 subscriptions/IAPs with territory price equalization, and territory availability excluding China Mainland / CHN). Use whenever automating App Store Connect setup or updates with a .p8 API key.
---
# App Store Connect API Provisioning Skill

Use this workflow when configuring or updating a specific iOS app in App Store Connect using an App Store Connect API `.p8` key (`Key ID`, `Issuer ID`, numeric `App ID`).

## Hard Safety & Scope Guardrails

1. **Strict Single-App Scope (MANDATORY):**
   - **NEVER** inspect, list (`GET /v1/apps` without explicit user approval), or modify any other app in the developer's App Store Connect account.
   - Always operate **exclusively** on the user-approved `APP_ID` and its child resource IDs (`appInfoId`, `appStoreVersionId`, `subscriptionGroupId`, `subscriptionId`, `inAppPurchaseId`, `reviewDetailId`).
2. **Protect Private Keys (`.p8`):**
   - Never print, log, echo, or commit the `.p8` file contents into any git repository, artifact, or chat output. Keep `.p8` outside git working trees.
   - Remind the user to **Revoke / Rotate** the `.p8` API key in App Store Connect (`Users and Access -> Integrations`) once setup and uploads are complete.
3. **Exclude China Mainland (`CHN`) from Availability by Default:**
   - Unless the user explicitly requests China Mainland distribution, **always exclude territory ID `CHN`** from App Availability, Subscription Availability, and In-App Purchase Availability (174 territories instead of 175). China Mainland requires separate ICP/regulatory filing and can block release or cause compliance issues if left enabled unintentionally.

## Authentication (ES256 JWT)

Use Python via `uv` (`uv run --with pyjwt --with cryptography python3`) — no global system packages needed:

```python
import time, jwt

now = int(time.time())
token = jwt.encode(
    {"iss": ISSUER_ID, "iat": now, "exp": now + 900, "aud": "appstoreconnect-v1"},
    private_key_pem,
    algorithm="ES256",
    headers={"kid": KEY_ID, "typ": "JWT"},
)
```

Base URL: `https://api.appstoreconnect.apple.com`  
Headers: `Authorization: Bearer <token>`, `Accept: application/json`, `Content-Type: application/json`.

## End-to-End Provisioning Checklist

### 1. Pre-Flight Legal & Support URL Verification
- Verify `privacyPolicyUrl`, `supportUrl`, and `termsOfUseUrl` are live HTTPS `200 OK` **before** submitting them to App Store Connect.
- Always test with a browser `User-Agent` `GET` request (some hosting WAFs return `403` on bare `HEAD` requests while returning `200` to real browsers).

### 2. Discover Child IDs (Scoped Strictly to `APP_ID`)
- `GET /v1/apps/{APP_ID}?include=appInfos,appStoreVersions` -> extract `appInfoId` and draft `versionId` (e.g., `1.0` / `1.0.0`).
- Never call `/v1/apps` without `{APP_ID}`.

### 3. App & App Info Configuration
- **Content Rights:** `PATCH /v1/apps/{APP_ID}` -> `contentRightsDeclaration: "DOES_NOT_USE_THIRD_PARTY_CONTENT"` (when no third-party licensed content is used).
- **Categories:** `PATCH /v1/appInfos/{appInfoId}` -> set `primaryCategory` (e.g., `HEALTH_AND_FITNESS`) and `secondaryCategory` (e.g., `MEDICAL`).
- **App Info Localizations (`appInfoLocalizations`):**
  - `POST /v1/appInfoLocalizations` (or `PATCH /v1/appInfoLocalizations/{id}` if locale exists).
  - Fields: `locale` (`en-US`, `tr`, `de-DE`, `es-ES`, `fr-FR`, ...), `name` (**`<= 30` chars**), `subtitle` (**`<= 30` chars**), `privacyPolicyUrl` (with optional `?lang=xx`).

### 4. App Store Version & Storefront Metadata
- **Copyright:** `PATCH /v1/appStoreVersions/{versionId}` -> `copyright: "2026 <Developer Name>"`.
- **Version Localizations (`appStoreVersionLocalizations`):**
  - `POST` / `PATCH` per locale: `description`, `keywords` (**`<= 100` chars**, comma-separated, no spaces after commas to maximize keyword capacity), `promotionalText` (**`<= 170` chars**), `supportUrl`, `marketingUrl`.

### 5. Age Rating Declaration (`4+`)
- `PATCH /v1/ageRatingDeclarations/{appInfoId}` (note: the ageRatingDeclaration ID matches `appInfoId` or is fetched via `GET /v1/appInfos/{appInfoId}/ageRatingDeclaration`).
- Set all content descriptors to `"NONE"` and booleans (`gambling`, `unrestrictedWebAccess`, `kidsAgeBand` / `seventeenPlus`, and `socialMedia` / modern fields required by App Store Connect) to `false` / `null` as appropriate for a `4+` rating.

### 6. App Store Review Details
- Check existing via `GET /v1/appStoreVersions/{versionId}/appStoreReviewDetail`.
- `POST /v1/appStoreReviewDetails` (or `PATCH /v1/appStoreReviewDetails/{reviewDetailId}`):
  - `contactFirstName`, `contactLastName`, `contactEmail`, `contactPhone` (E.164 format, e.g., `+905437871209` — never leave a fake placeholder phone before submission).
  - `demoAccountRequired: false` (for account-free offline apps), plus clear `notes` explaining core features, StoreKit 2 paywall location, and trial behavior (e.g., AlarmKit 24h free trial).

### 7. Territory Availability (Excluding China Mainland `CHN`)
- Fetch all App Store territories: `GET /v1/territories?limit=200`.
- Filter out `CHN`:
  ```python
  territories_no_chn = [
      {"type": "territories", "id": t["id"]}
      for t in resp["data"]
      if t["id"] != "CHN"
  ]
  ```
- **App Availability (`v2`):**
  - When setting initially: `POST /v2/appAvailabilities` with `availableInNewTerritories: true` and `territoryAvailabilities` built for only those 174 territories (or explicitly setting `CHN` to `available: false`).
  - To remove `CHN` from an already-created app availability:
    - Fetch `GET /v2/appAvailabilities/{APP_ID}/territoryAvailabilities?limit=200` and find the entry whose `territory.data.id == "CHN"` (ID is base64 of `{"s":"<APP_ID>","t":"CHN"}`), then:
    - `PATCH /v1/territoryAvailabilities/{chn_ta_id}` with `{"attributes": {"available": False}}`.
  - Verify `len(available == True) == 174` and `CHN` has `available == False`.

### 8. Free App Pricing Schedule
- Lookup base `USA` `$0` price point via `GET /v1/apps/{APP_ID}/appPricePoints?filter[territory]=USA&limit=50` (`customerPrice == "0.0"` or `"0"`).
- `POST /v1/appPriceSchedules` with `baseTerritory: "USA"` and `manualPrices` inline resource referencing that `0.00` price point.

### 9. Subscription Group, Auto-Renewable Subscriptions & In-App Purchases
- **Subscription Group:**
  - `POST /v1/subscriptionGroups` (`referenceName`) + `POST /v1/subscriptionGroupLocalizations` for each locale (`name`, `customAppName`).
- **Auto-Renewable Subscriptions (`POST /v1/subscriptions`):**
  - `productId`, `name` (reference name), `subscriptionPeriod` (`ONE_MONTH`, `ONE_YEAR`, etc.), `familySharable: true`, `reviewNote`.
  - **Localizations (`POST /v1/subscriptionLocalizations`):**
    - `name`: `<= 30` chars
    - `description`: **STRICTLY `<= 55` chars!** Validate `len(desc) <= 55` before sending; Apple rejects 56+ chars with `409 ENTITY_ERROR.ATTRIBUTE.INVALID`.
  - **Availability FIRST (Excluding `CHN`):**
    - `POST /v1/subscriptionAvailabilities` with `availableInNewTerritories: true` and `availableTerritories: territories_no_chn` (174 territories, **no `CHN`**).
    - **Note:** Must be created *before* `POST /v1/subscriptionPrices`.
  - **Pricing & Territory Equalization:**
    - Fetch `USA` target price point: `GET /v1/subscriptions/{subId}/pricePoints?filter[territory]=USA&limit=200`.
    - Fetch equalized price points for all other territories: `GET /v1/subscriptionPricePoints/{usa_pp_id}/equalizations?limit=200`.
    - Post `POST /v1/subscriptionPrices` for `USA` and each equalized territory (`preserveCurrentPrice: false`, `startDate: null`).
- **Non-Consumable / Consumable IAPs (`POST /v2/inAppPurchases`):**
  - `productId`, `name`, `inAppPurchaseType` (`NON_CONSUMABLE`, etc.), `familySharable: true`, `reviewNote`.
  - **Localizations (`POST /v1/inAppPurchaseLocalizations`):** same **STRICT `<= 55` chars** description rule!
  - **Availability (Excluding `CHN`):**
    - `POST /v1/inAppPurchaseAvailabilities` with `availableInNewTerritories: true` and `availableTerritories: territories_no_chn` (`174` territories, **no `CHN`**).
  - **Pricing (`POST /v1/inAppPurchasePriceSchedules`):**
    - Lookup `USA` target `inAppPurchasePricePoints` (e.g., `$19.99`), set `baseTerritory: "USA"` and `manualPrices`.
- **Verification:** Re-query `/v1/subscriptionAvailabilities/{subId}/availableTerritories?limit=200` and `/v1/inAppPurchaseAvailabilities/{iapId}/availableTerritories?limit=200` to confirm `count == 174` and `"CHN" not in ids`.

## Hard App Store Connect API Limitations (Manual / Build Steps Required)
1. **Creating a brand-new App record** (`Bundle ID` -> `+ New App`) has no public REST API endpoint and must be created once in App Store Connect UI.
2. **App Privacy Questionnaire ("Nutrition Label")** has no public API endpoints and must be completed once in the App Store Connect web UI.
   - Note: Apps that run 100% offline on-device with no analytics SDK, no tracking, and payments handled exclusively via Apple's native StoreKit (`Product.purchase()` / `Transaction.currentEntitlements`) without forwarding transaction/purchase data to external servers qualify for **Data Not Collected** under Apple's App Privacy rules (`Payment Info` and on-device data are not collected by the developer).
3. **IAP / Subscription Review Screenshots:** Newly created IAPs/Subscriptions remain in `MISSING_METADATA` state until a Paywall review screenshot (`appStoreReviewScreenshot`) is attached (after running the app in Simulator/Device).
4. **App Screenshots & First `.ipa` Build:** Archive and upload via Xcode / `xcodebuild` / Transporter and upload localized device screenshots before clicking **Add for Review**.