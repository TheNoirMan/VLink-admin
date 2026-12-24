# VLink Phase 1 Audit Report

Date: 2026-12-21  
Scope: `VLink-frontend` only; no UI porting or cleanup performed.  
References: `D:\SkiiT\VLink\VLINK_FRONTEND_BUILD_SPEC.md` and `VLINK_BACKEND_BUILD_SPEC.md`.

## Root cause in plain words

The new app is an incomplete scaffold with many feature files present, but it is not yet a verified implementation of the contract. Its most concrete risks are contract drift (email/password auth and a `verify-payment` function not defined by the backend spec), incomplete screen/state coverage, hard-coded strings, and an environment where Flutter commands currently stall before producing diagnostics. The old UI has not yet been compared because that is Phase 2 and requires the owner’s keep/remove approval.

## Phase 0 evidence

| Check | Result | Evidence |
|---|---|---|
| New app identified | Pass | `C:\Users\parvi\VLink\VLink-frontend`; workspace contains `apps/mobile`, `apps/admin`, `packages/vlink_core` |
| Old UI reference identified | Pass | `C:\Users\parvi\VLink-backup` exists and was not modified |
| Specs identified | Pass | `D:\SkiiT\VLink\VLINK_FRONTEND_BUILD_SPEC.md`, `VLINK_BACKEND_BUILD_SPEC.md` |
| Git branch | Pass | Created `fix/audit-and-ui-restore` from `master`; pre-existing dirty changes preserved |
| `flutter --version` | Not verified | Process stalled without output; command was interrupted |
| `flutter pub get` | Not verified | Process stalled without output; command was interrupted |
| `flutter analyze` | Not verified | Process stalled without output; command was interrupted |
| `flutter test` | Not run | Analyze/get did not return diagnostics; no test result claimed |
| Emulator/device run | Not run | No device/config values were supplied in Appendix D |

## Findings

| Area | Problem | Evidence | Severity | Proposed fix |
|---|---|---|---|---|
| Authentication | Email/password methods remain in an app whose spec requires Google-only sign-in. | `apps/mobile/lib/core/auth/auth_service.dart:72-88`; `session_controller.dart:264-272` | Major | Remove email/password UI and methods after owner gate; retain Google flow and profile phone completion. |
| Payments | Client invokes `verify-payment`, but backend spec section 9 defines `create-payment-order`, `razorpay-webhook`, and `send-push`; payment confirmation must be webhook/server driven. | `apps/mobile/lib/features/customer_payment/data/payment_repository.dart:15`; backend spec §9/§11 | Blocker | Confirm exact deployed contract; remove client verification if not explicitly supported, and poll/realtime server `payment_status`. |
| Mapbox | Startup sets token, but no evidence yet of style URL loading, map error callback, stock fallback, or custom-style diagnosis. | `apps/mobile/lib/main.dart:49`; map files; no verified device log | Major | Add load-error instrumentation and stock-style fallback; test with stock and custom URL on device. |
| Realtime | Notification realtime exists, but job channel lifecycle/reconnect/refetch could not be proven from static presence alone. | `apps/mobile/lib/features/notifications/presentation/notifications_screen.dart`; no completed runtime test | Major | Audit job channel service and add lifecycle/reconnect tests. |
| Location | Foreground service and `update_my_location` exist, but required 15–20s server update and 3–5s broadcast/job-only behavior are unverified. | `apps/mobile/lib/core/location/mechanic_foreground_service.dart:217-220` | Major | Verify timers, permissions, offline stop, job scoping, and physical-device behavior. |
| Active-job recovery | Routes exist, but full status-to-screen recovery for every lifecycle state is not verified. | `apps/mobile/lib/core/router/app_router.dart:99-169`; spec §5.3 | Major | Add explicit status mapping tests and kill/relaunch integration scenarios. |
| Localisation | Many visible strings are directly embedded in widgets; full English/Tamil coverage is not established. | `rg` static scan; e.g. `apps/mobile/lib/features/chat/presentation/chat_screen.dart:35`, mechanic profile, admin files | Major | Move all user-visible strings to shared ARB/localisation and test Tamil flow. |
| Architecture | Feature-first monorepo and shared package exist, but several repositories/widgets are compressed into very large single-line files and direct table writes are widespread. | `apps/mobile`, `packages/vlink_core`; direct writes in chat, tokens, onboarding, notifications, vehicles | Major | Compare each direct write against backend §11 allowlist; split files only where safe after approval. |
| Error handling | Many catches intentionally hide errors, but there is no evidence every Appendix A code maps to localised text. | `rg` scan; multiple `catch (_)`, `catch {}` | Major | Build an Appendix A mapping matrix and tests; preserve generic client messages and server-side diagnostics. |
| Screen coverage | Routes/screens are present for many flows, but C1–C20 and M1–M18 have not been individually proven present/correct. | `app_router.dart`; static screen inventory | Major | Complete the screen-by-screen matrix before implementation changes. |
| Security/config | Main startup uses `EnvConfig`, but secrets/config hygiene and history scan are not yet complete. | `apps/mobile/lib/main.dart:42-50`; Phase 5 not run | Major | Scan tracked files/history for prohibited keys and verify all config paths. |

## Spec conformance snapshot

| Requirement | Status |
|---|---|
| Monorepo / feature-first / Riverpod / GoRouter | Present, static only |
| Google sign-in and role routing | Present but buggy: email/password remains; runtime unverified |
| RPC/repository layer | Present but contract audit incomplete |
| C1–C20 | Not verified screen-by-screen |
| M1–M18 | Not verified screen-by-screen |
| Mapbox stock/custom fallback | Missing evidence; likely missing implementation |
| Realtime job lifecycle | Not verified |
| Foreground mechanic location | Present but not verified |
| Server-authoritative payments | At risk: `verify-payment` mismatch |
| English + Tamil localisation | Present but incomplete based on static scan |
| Offline banner/recovery | Not verified |
| Acceptance scenarios 1–12 | Not run |

## Decisions and blockers

- `VLink-frontend` is treated as `NEW_APP_DIR`; `VLink-backup` is treated as `OLD_APP_DIR`.
- Existing uncommitted work was preserved; no files outside the new app were edited.
- The owner must clarify whether the intended Flutter command root is the workspace root (current choice) or `apps/mobile`; the repository uses a Dart workspace, so root is the correct first choice.
- Phase 2 is blocked at the requested gate until the owner approves the old-UI keep/remove inventory.
