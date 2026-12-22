# VLink Phase 4 Manual Test Sheet

Status rule: every item below starts as **Not verified**. Change to **Pass** only after recording the date, device/account IDs, exact evidence, and result in `VERIFICATION_REPORT.md`.

## Test setup

- Two physical Android phones or two emulators: Customer A and Mechanic B. Use separate dev Supabase accounts.
- A third mechanic account for race/cancel reassignment tests.
- Dev Supabase project with migrations/RPCs/Realtime enabled.
- Razorpay **test** credentials and webhook configured; Firebase/FCM configured; Mapbox public token and style URL supplied with `--dart-define`.
- Capture screenshots and relevant logs for every result. Never paste secrets into this sheet.
- Reset test data or use unique accounts/jobs per scenario.

## Already evidenced

| ID | Check | Status | Evidence |
|---|---|---|---|
| V-01 | Flutter analyzer | Pass | `No issues found! (ran in 6.9s)` supplied by owner |
| V-02 | Mobile widget tests | Pass | 3 tests passed: welcome flow, profile phone validation, role routing |
| V-03 | Core package tests | Pass | 10 tests passed in supplied output |

## Auth, profile, and role routing

### M-01 Customer email sign-up

1. Launch with dev defines and choose Customer.
2. Select Create account.
3. Enter a new email, full name, password of at least six characters, and matching confirmation.
4. Submit once and wait for the button to finish.

Expected: `supabase.auth.signUp` creates the account with `full_name` metadata. If email confirmation is enabled, the app shows a clear check-email state and does not pretend the user is signed in. Status: **Not verified**.

### M-02 Email confirmation and later login

1. Complete M-01 and open the confirmation email.
2. Return to the app and sign in with the confirmed credentials.

Expected: session restores, profile is fetched, and incomplete name/phone routes to Complete Profile. Status: **Not verified**.

### M-03 Customer email sign-in/sign-out

1. Sign in with a confirmed customer account.
2. Confirm the customer home appears.
3. Sign out.

Expected: session clears, push token is removed, and any mechanic foreground service is stopped if running. Status: **Not verified**.

### M-04 Auth validation and errors

Run each separately: malformed email, password under six characters, mismatched confirmation, wrong password, already-registered email, weak server-rejected password, airplane mode.

Expected: inline/loading state is safe, duplicate taps do not create duplicate requests, and each case shows a friendly mapped message without raw exception details. Status: **Not verified**.

### M-05 Forgot password

1. Enter a registered email.
2. Tap Forgot password.
3. Open the reset email and complete the provider flow.

Expected: `resetPasswordForEmail` is called, a confirmation message appears, and the new password can sign in. Status: **Not verified**.

### M-06 Complete profile and routing

1. Sign in with a profile missing name or phone.
2. Enter a valid 10-digit Indian mobile number and save.
3. Repeat with invalid phone values: letters, nine digits, eleven digits, and invalid prefix.

Expected: incomplete users cannot enter the home; valid data routes by role; invalid data remains on the form with a friendly message. Status: **Not verified**.

### M-07 Google sign-in configuration gate

1. Run without `GOOGLE_WEB_CLIENT_ID`.
2. Confirm the Google button is absent.
3. Run with a valid dev `GOOGLE_WEB_CLIENT_ID` and configured SHA-1/SHA-256.

Expected: button is absent without the define and available only with it; successful Google sign-in routes by profile role. Status: **Not verified**.

### M-08 Role routing and admin guard

1. Sign in as customer, approved mechanic, pending mechanic, rejected mechanic, suspended mechanic, and admin.
2. Restart the app after each login.

Expected: customer → customer shell; approved mechanic → mechanic home; pending/rejected/suspended → matching status screen; admin → admin web-panel notice; no account can open another role’s routes. Status: **Not verified**.

## Mechanic onboarding and presence

### M-09 Mechanic application

1. Start from a new account and choose Mechanic.
2. Complete shop name, experience, bike/car types, phone, radius, ID/shop documents, profile photo, and shop photo.
3. Submit once.

Expected: account has a session before `become_mechanic` is called; documents/photos upload to the specified buckets; the app routes to pending approval. Status: **Not verified**.

### M-10 Mechanic status transitions

1. Change the mechanic status in the approved dev admin workflow to pending, rejected, suspended, and approved.
2. Reopen/resume the mechanic app.

Expected: status is read from `mechanics.status`, updates live or after safe refetch, and each status has the correct screen/action. Status: **Not verified**.

### M-11 Online/offline and location service

1. Grant location permission and turn GPS on.
2. Toggle Online.
3. Observe foreground notification and Supabase location updates for at least two minutes.
4. Toggle Offline, revoke permission, turn GPS off, and enable battery saver in separate runs.

Expected: `set_online(true)` starts the foreground service; `update_my_location` runs every 15–20 seconds; GPS/permission warnings are clear; Offline calls `set_online(false)` and stops the service. Status: **Not verified; needs manual device test**.

## Customer request and dispatch

### M-12 Customer vehicle and request

1. Add a bike and a car, then edit and delete one.
2. Choose a service and drag the pin.
3. Search an address and submit a request with optional photo.

Expected: address is reverse/forward geocoded, required vehicle validation works, and the exact `request_job` contract is used. Status: **Not verified**.

### M-13 Searching and expiry

1. Submit a request with no available mechanic.
2. Cancel during searching.
3. Allow a request to expire and retry.

Expected: radar/countdown appears; cancel calls `cancel_job`; expiry shows no-mechanic state and Try again; no stale active job remains. Status: **Not verified**.

### M-14 Accept race and confirm window

1. Put two mechanics online near the customer.
2. Accept the same offer on both devices as close together as possible.
3. Confirm the winner on the customer device; repeat and cancel within 60 seconds.

Expected: exactly one mechanic wins; loser receives `job_already_taken`; customer sees the 60-second ring, price/profile, Confirm, Cancel, Call, and Message; free cancellation has no fee. Status: **Not verified**.

## Tracking and service lifecycle

### M-15 Live tracking and arrival

1. Confirm a job.
2. Move the mechanic toward the customer with both screens open.
3. Verify marker, route, ETA, distance, instruction banner, reconnect behavior, and recentre.
4. Attempt arrival outside 100 m, then inside 100 m.

Expected: private `job:<job_id>` broadcast updates every 3–5 seconds during the job; route is visible; arrival is disabled outside the geofence and succeeds inside it. Status: **Not verified; needs manual device/GPS test**.

### M-16 Fixed-price completion and online payment

1. Start a fixed-price job, complete it, and open payment.
2. Pay through Razorpay test UPI.
3. Cancel or fail checkout once, then retry.

Expected: client never marks paid; it waits for server/webhook `payment_status = paid`; retry is safe; both users see paid only after server confirmation. Status: **Not verified; needs Razorpay test setup**.

### M-17 Quote, extra items, and cash

1. Start a quote service and submit a multi-line quote.
2. Approve it as customer.
3. Add an extra item and decline it.
4. Complete, choose cash, confirm cash as mechanic, and declare the amount as customer.

Expected: quote/extra-item approval gates work, cash becomes paid only through the mechanic/server flow, customer declaration is bounded by the server window, and ledger commission is correct. Status: **Not verified**.

### M-18 Arrival cancellation and unpaid fee

1. Cancel after GPS-verified arrival.
2. Confirm the fee dialog.
3. Try to create a new request.
4. Pay the fee through the payment flow and retry.

Expected: fee is shown before cancellation, open fee blocks new requests, payment clears the block, and mechanic credit/ledger update is server-derived. Status: **Not verified**.

## Cross-cutting acceptance scenarios

### M-19 App-kill recovery

Kill both apps at `requested`, `accepted`, `en_route`, `arrived`, `inspecting`, `quoted`, `in_service`, `completed`, and `paid`; relaunch each.

Expected: each user lands on the correct status screen with current server data; no duplicate action or stale route. Status: **Not verified**.

### M-20 Poor network and reconnect

Enable airplane mode during tracking, quote submission, payment, and chat; restore network.

Expected: offline banner and last-updated time appear, network-only actions are disabled, reconnect refetches truth, and no duplicate payment/action occurs. Status: **Not verified**.

### M-21 Chat and call

1. Open chat after accept, send messages from both devices, mark read, then complete the job.
2. Tap Call before and after completion.

Expected: messages/realtime/read receipts work only in the allowed lifecycle; completed chat becomes read-only; phone number is available only after accept. Status: **Not verified**.

### M-22 Push notification routing

Send/test each notification type from the dev backend while app is foreground, background, and terminated.

Expected: token registers and is deleted on sign-out; taps route to the correct job/screen for offer, accepted, en-route, quote, payment, chat, review, mechanic status, and payout. Status: **Not verified; needs physical Android test**.

### M-23 Security checks

Use customer/mechanic/admin accounts to attempt: mechanic exact pin before accept, reading another customer’s jobs, opening admin routes, updating protected jobs/payments/ledger directly.

Expected: RLS/RPC rejects unauthorized access and the client shows a generic friendly error. Status: **Not verified; needs dev Supabase test**.

### M-24 Tamil, accessibility, and visual states

Switch to Tamil and complete a request at 200% text scale; use TalkBack to complete the request. Also test location-off, no-internet, loading, empty, and recoverable-error states.

Expected: all visible strings translate, controls remain usable, icons have labels, status is not colour-only, and the location/offline screens use the required messages. Status: **Not verified**.

### M-25 Size and release checks

Run `flutter build appbundle --release --analyze-size` with release defines and record AAB size plus estimated arm64 download size.

Expected: Play Store download remains under 20 MB; no videos/heavy animation assets or prohibited secrets are bundled. Status: **Not verified**.

## Evidence record template

### M-15a Mapbox style fallback

1. Run with a valid Mapbox token and an intentionally invalid custom `MAPBOX_STYLE_URL`.
2. Open live tracking for a job with a pickup coordinate.
3. Capture the Mapbox load error and observe the map after retry.

Expected: the configured style is attempted once, then `mapbox://styles/mapbox/navigation-day-v1` loads and the map is not blank. Status: **Not verified; needs device/emulator test**.

### M-15b Road route and ETA

1. Keep both apps online with a valid Mapbox token while the mechanic moves.
2. Observe route geometry, ETA, and distance as Broadcast locations arrive.
3. Repeat with Directions unavailable.

Expected: road geometry and ETA refresh during movement; unavailable Directions falls back to a direct line without crashing. Status: **Not verified; needs device/network test**.

For each test, record:

```text
ID:
Date/time:
Build/commit:
Device(s)/Android version:
Account IDs (redacted where appropriate):
Result: Pass / Fail / Not verified
Evidence: screenshot path, log line, RPC/Realtime observation, or test output
Issue/report:
```
