# VLink UI Gallery

The debug-only route `/__ui_gallery` showcases the ported reference design
system without repositories, Supabase calls, or production data. It is excluded
from release builds by `kDebugMode`.

## Included review states

- Customer, Mechanic, and Shared role direction selector.
- Status chips with icon + label, including mechanic en route and pending admin review.
- Tracking card with verified mechanic avatar, distance, ETA, and live-location affordance.
- Address field with autocomplete/reverse-geocoding helper copy.
- Mechanic availability toggle with explanatory status.
- Primary and outline actions with 48dp-plus touch targets.
- Offline/empty recovery card and retry action.
- Bottom navigation with labelled icons and selected-state indicator.

## Evidence status

The gallery source is committed, but light/dark, Tamil, and 200% text-scale
screenshots still require a running Flutter target. No visual state is marked
Pass until those screenshots are captured and reviewed.

Launch a debug build and open `/__ui_gallery` to capture the evidence set.
