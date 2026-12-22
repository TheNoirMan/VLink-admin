# VLink UI reference asset audit

Reference folder: `D:\SkiiT\VLink\VLink-UI`

## Asset decisions

| Asset group | Contents | Decision |
|---|---|---|
| `VLink Mobile UI Design System.html` | Customer/mechanic layout system, tokens, map/request/home compositions | Implemented as shared presentation reference for both roles |
| `client_ui/*.jpg` | Full-screen customer UI screenshots/mockups | Reference only; do not bundle screenshots as app UI |
| `mechanic_ui/*.jpg` | Full-screen mechanic job-request screenshots/mockups | Reference only; mechanic request layout adapted into native Flutter widgets |
| `login_page_ui/*.jpg` | Login/signup screenshot mockups | Reference only; native auth UI retained so validation, account type, and routing remain functional |
| `71011c...jpg` | Unrelated event checkout/payment mockup | Excluded; not VLink v1 UI |
| `9bd...jpg` | Generic payment-denied mockup | Excluded; native payment error state is safer and server-authoritative |
| `bd458...jpg` | Generic payment-success mockup | Excluded; native payment confirmation waits for the server/webhook |
| `IMG_20261025_110531.png` | Green V mark/logo artwork | Not bundled yet; current app uses native/vector branding and Aqua Splash tokens |
| `VLink_LOGO.jpeg` | Raster logo | Not bundled yet; raster quality/background does not improve current native header |
| `SkiiT_LOGO.jpeg` | Partner/company logo | Excluded from customer/mechanic v1 surfaces |
| `VID-20261025-WA0002.mp4` | Reference video | Not bundled; the approved backup road video is already used on welcome/auth |

## Implemented native adaptations

- Customer home: map-first panel, location pill, recenter affordance, primary assistance action, status overlays, and bottom navigation.
- Mechanic home: Job Requests hierarchy, Online/Offline toggle, Nearby/Available control, rounded request cards, and existing Accept flow.
- Welcome/auth: backup composition and car-running video with static fallback.
- Tracking/payment/chat/history: backup-inspired cards and status hierarchy without copying mock data or bypassing backend authority.

Screenshots are treated as design references, not production assets. This avoids shipping text baked into images, fake locations/prices, inaccessible controls, and stale mock data.
