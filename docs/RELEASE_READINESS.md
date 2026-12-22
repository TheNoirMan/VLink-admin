# Release readiness

Date: 2026-12-22

## Security scan

The repository scan found no literal Supabase service-role key, Razorpay live secret, Mapbox `sk.` token, private key, or tracked `google-services.json`. Matches were safe identifiers/comments such as `flutter_foreground_task` and documentation describing prohibited secrets.

Configuration remains supplied through `--dart-define` and the public Supabase/Mapbox values only.

## Assets and fonts

- `apps/mobile/assets/` does not currently exist.
- No custom fonts are bundled.
- No video or heavy animation assets were found under the mobile app.
- Material Icons and dependency-provided assets remain enabled through the normal Flutter configuration.

## Size check

Command attempted:

```powershell
cd C:\Users\parvi\VLink\VLink-frontend\apps\mobile
flutter build appbundle --release --analyze-size --no-pub
```

Result: **Not verified**. The command stalled in the current terminal before emitting build output. The captured file `docs/release_size_output.txt` is empty, so no AAB or estimated arm64 download size is claimed.

Owner rerun command:

```powershell
flutter build appbundle --release --analyze-size --dart-define-from-file=..\..\env\dev.json
```

Record the generated AAB size and estimated arm64 download size here after completion. The 20 MB download budget remains unverified until that measurement exists.

## Remaining release gates

- Android device/emulator verification for GPS, Mapbox, push, payments, and background location.
- Supabase dev-project verification for auth, RLS, Realtime, and role transitions.
- A successful release size analysis.
