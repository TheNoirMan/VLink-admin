# VLink mobile

## Supabase configuration

The app connects to Supabase at startup when both public values are supplied.
Never commit these values, and never use a service-role key in the app.

Copy `env/dev.example.json` to `env/dev.json`, fill in the public values, and
run:

```powershell
flutter run --flavor dev --dart-define-from-file=../../env/dev.json
```

Run that command from `VLink-frontend/apps/mobile`. From the repository root,
use:

```powershell
Push-Location VLink-frontend/apps/mobile
flutter run --flavor dev --dart-define-from-file=../../env/dev.json
Pop-Location
```

`env/dev.json` is ignored by git. Only the example file is committed.

Email sign-in/sign-up also requires Supabase Dashboard → Authentication →
Providers → Email to be enabled. Configure the confirmation redirect URL for
the mobile app before testing confirmed accounts. Google requires its provider
configuration and Android SHA fingerprints in the same dashboard/project.

The app exposes the configured client through `supabaseClientProvider`; when
the public values are absent, it stays null so widget tests can run without a
backend.

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
