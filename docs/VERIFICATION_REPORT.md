# Verification Report

Phase 0/1 results are recorded in `AUDIT_REPORT.md`.

## Latest local validation evidence

| Feature/check | Test performed | Result | Evidence |
|---|---|---|---|
| Workspace dependency resolution | `flutter analyze --no-color` from workspace root | Pass | `Got dependencies!`; analyzer completed in 6.9s |
| Static analysis | `flutter analyze --no-color` | Pass | `No issues found! (ran in 6.9s)` |
| Mobile welcome/auth routing tests | `flutter test apps/mobile/test --no-color` | Pass | Owner supplied `All tests passed!`; includes role routing and pending mechanic fixture |
| Core package tests | `flutter test packages/vlink_core/test --no-color` | Pass | Owner supplied `00:06 +11: All tests passed!` |
| Mobile widget tests (latest run) | `flutter test apps/mobile/test --no-color` | Pass | Owner supplied `00:10 +3: All tests passed!` |
| Live location data layer | Private `job:<job_id>` Broadcast subscription and parser review | Implemented; not device verified | Commits `3ca410e`, `5d63eb8`; mechanic producer sends `loc` every 3 seconds while active |
| Tracking route and ETA | Mapbox Directions road geometry with direct-line fallback | Implemented; not device verified | Commit `5d63eb8`; requires a real Mapbox token and active mechanic location |
| Mapbox style fallback | Custom style load error retries stock navigation style | Implemented; not device verified | Commit `946f063`; requires a device/emulator Mapbox run |

Still not verified: real Supabase email confirmation, Google sign-in, role/profile persistence against the dev project, Mapbox/GPS, push, payments, and Android device/emulator flows. These remain manual tests, not Pass claims.
