# Backup UI comparison

Reference: `C:\Users\parvi\VLink-backup` (read-only)
Target: `apps/mobile`
Brand decision: preserve the backup layout/component language and use Aqua Splash colours with dark text.
Additional reference: `D:\SkiiT\VLink\VLink-UI\VLink Mobile UI Design System.html`.

## UI Design System HTML mapping

The HTML reference is now the shared composition guide for both roles:

- 390 × 844 mobile rhythm with 24 px side margins.
- Light/dark surface hierarchy, rounded 24 px map panels, 18 px cards, and 40–48 px controls.
- Green accent active-state pills are adapted to the approved Aqua Splash token.
- Customer: greeting/header, map panel, mechanic markers, recenter affordance, primary help action, and bottom navigation.
- Mechanic: Job Requests header, Online toggle, Nearby/Available segmented control, request cards with distance/time/location, and job-focused bottom navigation.
- Shared: one primary action per surface, icon-plus-label controls, status dot/banners, pressed-state feedback, and skeleton handoff.

The reference’s sample mechanics, prices, locations, and mock actions are visual-only and are not copied into the app.

## Shared surfaces

| Surface | Backup reference | Current app | Gap | Action |
|---|---|---|---|---|
| Theme | `lib/core/theme/app_theme.dart`, `vlink_typography.dart` | `packages/vlink_core/lib/src/theme/vlink_theme.dart` | Current app has Aqua tokens; backup has stronger type scale, card borders, 52dp controls, and persisted dark mode | Keep Aqua brand; align shared spacing, radii, type hierarchy, and dark surfaces |
| Customer home | `customer_home_screen.dart` | `customer_shell.dart` | Both are map-first, but backup has richer location-off, nearby, recent-service, and action-card hierarchy | Rebuild layout components without copying old data logic |
| Auth | `features/auth/presentation/auth_screen.dart`, `welcome_screen.dart` | `sign_in_screen.dart`, `welcome_screen.dart` | Current app has separate customer/mechanic account logic; backup has the desired entry visual language | Preserve current auth contracts; adopt backup card, segmented choice, and CTA hierarchy |
| Mechanic home | `mechanic_dashboard_screen.dart`, `workshop_dashboard_screen.dart` | `mechanic_shell.dart` | Backup has stronger availability card, earnings/requests hierarchy | Port visual composition only; keep current RPC/provider logic |
| Tracking | `active_job_screen.dart`, `request_tracking_screen.dart` | `tracking_screen.dart` | Current app now has live marker, road route, ETA, and fallback; backup has richer status/action sheet | Align status sheet, sticky primary action, and map overlay hierarchy |
| Forms/uploads | `mechanic_verification_screen.dart` | `become_mechanic_screen.dart` | Current app has real compression/limits and sticky submit; backup has more polished upload tiles | Port tile styling and affordances, not old upload/backend code |
| Offline/location states | `no_internet_view.dart`, `location_off_view.dart` | banners and status widgets | Backup has dedicated illustrations/screens | Keep current safe behavior; add visual treatment only after asset licensing/size check |

## Explicit exclusions

Old wallet/shop/subscription/referral/ads/social/hardware-tracker/demo and legacy backend surfaces remain excluded because they are outside v1.

## Build order

1. Shared theme/components and auth/welcome.
2. Customer home, request, search, and tracking.
3. Mechanic onboarding, pending, home, job, rates, and earnings.
4. History, profile, chat, reviews, payment, and empty/error states.

Each slice must preserve current routes, providers, RPC names, server-authoritative status/payment rules, and localization.
