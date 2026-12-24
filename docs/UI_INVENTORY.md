# VLink Old-App UI Inventory — Phase 2

Date: 2026-12-21  
Old UI reference: `C:\Users\parvi\VLink-backup` (read-only)  
New app: `C:\Users\parvi\VLink\VLink-frontend`  
Spec: `D:\SkiiT\VLink\VLINK_FRONTEND_BUILD_SPEC.md`

No files were deleted, moved, or ported. This inventory is a visual reference and proposed keep/remove list only. The owner gate is open.

## Old-app catalogue

The old app contains customer, mechanic, admin, auth, trust, tracking, vehicle, review, payment, offline, and shared-widget surfaces. Key files include:

- Customer: `customer_home_screen.dart`, `create_request_screen.dart`, `nearby_providers_screen.dart`, `request_tracking_screen.dart`, `request_history_screen.dart`, `vehicles_screen.dart`, profile/settings, notifications, reviews, and payment screens.
- Mechanic: `mechanic_dashboard_screen.dart`, `active_job_screen.dart`, `mechanic_navigation_bar.dart`, verification/documents, workshop dashboard, shop profile, mechanic profile, job history, and payout.
- Shared visual states: skeleton, offline banner, no-internet, location-off, connectivity gate, generic state screen, launch flash, branded footer, and back button.
- Map visual: rounded map container, markers, route line, attribution, loading/error fallback, and satellite toggle.
- Assets: VLink logos/line art, launch/road videos, India mark, offline illustration, Baloo Thambi 2 display fonts, Hind Madurai text fonts, and Noto Sans Tamil fallback fonts.

## Visual language to preserve

- Professional dark navy/green roadside-assistance direction with pale mist backgrounds.
- Old theme tokens: primary `#12261A`, accent `#80DF81`, background `#F7F9F6`, border `#D9E5DC`, dark background `#0D1610`, error `#C62828`.
- Rounded cards/sheets around 18–28 dp, controls around 14–16 dp, outlined cards, modest elevation, and 12–20 dp content padding.
- `VLinkDisplay` (Baloo Thambi 2), `VLinkText` (Hind Madurai), and `VLinkFallback` (Noto Sans Tamil).
- Large map-first layouts, strong primary CTA, card-based forms, bottom navigation, and explicit loading/offline/error/empty states.

## KEEP proposal

| Item | Reason |
|---|---|
| Navy/green theme, mist background, rounded cards/sheets | Matches the wanted old-app look and can style spec screens |
| Typography and Tamil fallback | Supports the old identity and English/Tamil requirement, subject to size check |
| Customer map-first home/tracking composition | Maps to C4/C9 |
| Mechanic dashboard, online/offline emphasis, active-job cards | Maps to M4–M7 |
| Vehicle cards and add/edit form styling | Maps to C5 |
| Request/searching/mechanic card/progress compositions | Maps to C6–C10 |
| Profile/settings, history, notifications, review, and chat patterns | Maps to C15–C20 and M15–M18 |
| Loading, offline, location-off, empty, and error states | Required cross-cutting resilience |
| Small logo/line-art assets actually used by kept screens | Visual continuity, after size/reference check |

## REMOVE proposal

| Item | Reason |
|---|---|
| Wallet, coins, offers, parts shop, subscriptions, referrals, ads, social, delivery partners, hardware tracker | Outside v1 scope |
| Cashfree payment UI and old payment visuals | New spec requires Razorpay test checkout and server-confirmed status |
| OpenStreetMap/Google-style map implementation and external navigation | New spec requires Mapbox-only in-app maps |
| Offline maps, voice/VoIP calling, analytics SDKs | Explicitly excluded or not required by v1 |
| Fake/demo/mock login, placeholder/coming-soon, debug/demo screens | Not production functionality |
| Old backend repositories, API keys, dotenv secrets, conflicting pricing/payment logic | New app contract is authoritative; secrets are prohibited |
| Large unused videos/fonts, duplicate assets, dead routes/dependencies | Size and cleanup requirements |

## Old screen → spec map

| Old screen/file | Spec | Decision |
|---|---|---|
| `auth/welcome_screen.dart` | C1 | KEEP visual pattern |
| `auth/auth_screen.dart` | C2 | KEEP visual pattern; Google-only behavior, no email/password port |
| `auth/profile_screen.dart`, `settings_screen.dart` | C3, C19 | KEEP |
| `customer_requests/customer_home_screen.dart` | C4 | KEEP map-first composition |
| `vehicles/vehicles_screen.dart` | C5 | KEEP |
| `customer_requests/create_request_screen.dart` | C6 | KEEP visual pattern; new RPC contract |
| `customer_requests/request_tracking_screen.dart` | C7–C10 | KEEP selectively; reconcile status machine |
| `customer_requests/nearby_providers_screen.dart` | C8 | KEEP mechanic-card visual only |
| `customer_requests/request_history_screen.dart` | C16 | KEEP |
| `tracking/live_tracking_map.dart` | C9, M7 | KEEP visual pattern; replace map implementation with Mapbox |
| `mechanic_jobs/mechanic_dashboard_screen.dart` | M4, M5 | KEEP |
| `mechanic_jobs/active_job_screen.dart` | M6–M12 | KEEP selectively; remap every state |
| `mechanic_jobs/mechanic_navigation_bar.dart` | M4, M16–M18 | KEEP |
| verification/documents screens | M2, M3 | KEEP styling; new upload contract |
| `workshop_dashboard_screen.dart`, `payout_screen.dart` | M14 | KEEP only earnings/ledger/payout presentation |
| `shop_profile_screen.dart`, `mechanic_profile_screen.dart` | M15, M16 | KEEP selectively |
| `reviews/review_screen.dart` | C15, M15 | KEEP; add photo/report/reply requirements |
| `trust/notifications_screen.dart` | C20 | KEEP |
| `payments/wallet_screen.dart` | None | REMOVE |
| `payments/service_payment_screens.dart` | C13, C14, C18 | REDESIGN; keep layout ideas only, remove Cashfree/client confirmation |
| `admin/admin_dashboard_screen.dart` | Admin §9 | REDESIGN to exact admin spec |

## Spec screens without a clear old equivalent

Design in the same visual language: C8’s exact 60-second confirm ring, C11 quote review, C12 extra-item approval, C14 cash check, C18 unpaid-fee gate, M8 quote builder, M9 quote-approval wait, M10 in-service, M11 awaiting payment/cash receipt, M12 summary, M13 rate-card band editor, M14 exact ledger/payout view, and full active-job recovery states.

## Colour comparison and decision

| Purpose | Old app | Aqua Splash spec | Proposal |
|---|---|---|---|
| Primary brand | `#12261A` dark green/navy | `#85CED1` Aqua Splash | Keep old pending owner choice |
| Accent/success | `#80DF81` | Aqua Splash token family | Keep old pending owner choice |
| Background | `#F7F9F6` mist | Spec light tokens | Keep old |
| Border | `#D9E5DC` | Spec border tokens | Keep old |
| Dark surface/text | `#0D1610` family | Spec dark tokens | Keep old |
| Contrast | Dark primary supports light text | White on `#85CED1` fails contrast | Aqua Splash requires dark text/controls |

Recommendation: retain the old navy/green direction for continuity and contrast unless the owner explicitly selects Aqua Splash. If selected, apply its contrast rules rather than white text on `#85CED1`.

## Phase 2 gate

Approved gate decisions (owner, 2026-12-21):

1. KEEP/REMOVE proposal approved with all out-of-v1 features removed.
2. Colour decision **B**: retain old layout/components, apply Aqua Splash tokens with dark text on aqua controls; never white text on `#85CED1`.
3. Do not bundle custom fonts unless a kept screen demonstrably requires one; if required, use one family with minimal weights and measure size.
4. Remove all videos and heavy animation assets.

Phase 3 is now authorized. No porting or cleanup has been performed yet.

## Command evidence

| Command | Result |
|---|---|
| Workspace-root `flutter pub get` | **Not verified — timed out after 30 seconds** |
| `apps/mobile` `flutter run` | **Not verified — timed out after 30 seconds**; no device/config supplied |
| `apps/mobile` `flutter build apk --debug` | **Not verified — timed out after 30 seconds** |
