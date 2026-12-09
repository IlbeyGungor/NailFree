# NailFree growth configuration

Start with user-initiated exports and resources that are useful outside the app. A user’s choice to share never controls access to their purchased features or eligibility to review the app.

## Campaign gates

| Capability | Default and placement | Requirements before activation |
| --- | --- | --- |
| Photo comparison and collage | User opens the photo journal and selects photos and a layout. | Use only selected, real dated photos. Preview the actual export before invoking the share sheet. Support 9:16, 1:1, and 4:5 where the renderer supports those sizes. Display actual capture dates. User-authored captions and NailFree branding are opt-in. Exclude private notes and habit data. |
| Photo timelapse | User opens the photo journal and selects dated photos. | Device acceptance must confirm native export, chronological order, share-sheet handling, and cleanup. Avoid writing to the system gallery unless explicitly requested. Default to silent output. Licensed audio, if added, requires verified rights for exported content. |
| Practice milestone | User opens progress or sharing after earning a milestone. | Generate from actual confirmed records, distinguish practice from a bite-free streak, and include a photo-free version. Reachable counts include 7 practice days or 50 alternative responses only once the measured criterion is met. |
| Seven-day awareness challenge | User explicitly shares an educational challenge from settings or the journey. | Send the whole guide in readable form. Recipients can use it without downloading the app. Collaborative mode is off until consent, verified invitations, and private participation boundaries are implemented. |
| Trusted support partner | User explicitly shares an educational guide from settings. | Include encouragement, consent, and privacy boundaries. Keep the person’s photos, hand map, history, and raw answers out of the default payload. |
| Guest pass | Off. | Supply approved, real StoreKit Offer Codes or a verified existing entitlement mechanism. Confirm duration, recipient eligibility, storefronts, expiration, redemption and verified entitlement before offering a pass. Local coupon codes cannot grant access. [Apple offer code setup](https://developer.apple.com/help/app-store-connect/manage-subscriptions/set-up-subscription-offer-codes/) |
| Referrals | Off. | Confirm reliable attribution, actual entitlement delivery, eligibility, and a mechanism to detect duplicate claims. Keep this independent of reviews, installs and share-sheet callbacks. |
| Contextual cross-promotion and More from us | Off until a catalog of approved apps and verified links is provided. | Show in settings or another neutral surface. Require an explicitly selected relevant interest for contextual placement, allow dismissal, and enforce locally recorded impression caps. Exclude SOS, care guidance and setback flows. |
| Store review request | Use a calm journey milestone as the eligible placement. | Invoke the native App Store review request on a supported iOS scene. Avoid onboarding, paywall, SOS, care guidance, setback logging and share flows. Track eligibility locally and let Apple control prompt presentation. [Apple App Store guidelines](https://developer.apple.com/app-store/review/guidelines/#performance) |

Store links require the verified NailFree App Store URL. Until available, standalone educational text and image exports can carry optional NailFree branding without a URL. Guest pass, referral and cross-promotion credentials are unnecessary for local development.

## Promotion frequency when a catalog is available

Use a one-impression-per-seven-days app-wide ceiling and suppress dismissed campaigns for at least 30 days. Retain the ability to disable or reset rollout locally. Do not have a background or network fetch introduce promotions into an active session. User-initiated exports and resource shares are not promotional impressions.

## Measurement

Use only fixed event names and aggregate counts. Record offer exposure, purchase, verified entitlement changes, voluntarily initiated shares and optional promotions separately. A native share request is an intent signal unless the platform reports actionable completion. Keep photos, filenames, EXIF, selected fingers, private notes, injury information and raw quiz answers out of analytics. Review first meaningful practice, retained use, voluntary sharing, successful restoration and refunds before making decisions about onboarding or paywall variants.

Suggested single-variable trials are evidence-card order, usable onboarding length, optional photo positioning, SOS preview timing, plan-preview framing, and which concrete features appear first on the paywall. Wait for an approved privacy-conscious measurement route or conduct moderated usability observations. Local aggregates alone cannot support cross-user conversion claims.

## Onboarding experiment flags

The default build uses seven questions and an optional hand map. Users can take a baseline photo from the photo journal. Flags are deterministic per build and can be set independently using
Flutter’s `--dart-define=KEY=true` option.

| Flag | Variant |
| --- | --- |
| `NAILFREE_QUIZ_SHORT=false` | Restores the full questionnaire and optional pre-paywall photo step for testing. |
| `NAILFREE_QUIZ_GROWTH_FIRST` | Swaps the prevalence and growth-reference cards in the full flow. |
| `NAILFREE_QUIZ_LATE_PHOTO` | Keeps photos out of the full onboarding flow. Users can take or import a first photo from the entitled journal. |

Saved steps use stable IDs and unavailable steps are bypassed. Progress
indicators reflect the active path. Configure a separate build or release cohort
for each variant and compare outcomes using aggregate events. A flag never
changes purchase requirements or adds any analytics payload fields.

| Additional flag | Variant |
| --- | --- |
| `NAILFREE_QUIZ_EARLY_SOS` | Offers a guided SOS preview directly after triggers. |
| `NAILFREE_PLAN_ACTIVITY_FIRST` | Starts the plan preview with the complete Day 1 activity. |
| `NAILFREE_PAYWALL_PRACTICE_FIRST` | Leads the paywall benefits copy with practical urge support. |
