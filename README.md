# UtilKart

A Flutter starter for an offline-first utilities app. The project uses a feature-first modular structure and keeps business logic separate from presentation.

## Included in this starter

- Flutter + Dart
- Riverpod for state management and dependency injection
- GoRouter for navigation
- Material 3 themes with Premium Neon dark-mode home experience
- Home screen with utility catalogue
- Days calculator
- BMI calculator
- Daily Nutrition Calculator MVP (estimated energy and macronutrient targets)
- Dice roller and coin toss with local result persistence
- Name wheel with locally saved entries
- Device-local persistence for calculator inputs and selected dates
- Unit tests for calculation logic
- No backend, account system, ads SDK, or billing SDK included yet

## Requirements

- Flutter SDK (stable)
- Dart SDK compatible with `pubspec.yaml`
- Android toolchain for Android builds

## Run locally

```bash
flutter pub get
dart format .
flutter analyze
flutter test
flutter run
```

## Project structure

```text
lib/
  app/                 App composition, router and theme
  core/                Shared UI and cross-cutting primitives
  features/
    home/
    days_calculator/
      domain/
      presentation/
    bmi_calculator/
      domain/
      presentation/
    nutrition_calculator/
      domain/
      presentation/
  main.dart

test/
  features/
    days_calculator/
    bmi_calculator/
    nutrition_calculator/
```

## Adding a new utility

1. Create `lib/features/<feature_name>/`.
2. Put pure calculation rules and models in `domain/`.
3. Put screens and widgets in `presentation/`.
4. Add a route in `lib/app/app_router.dart`.
5. Add a catalogue entry in `lib/features/home/presentation/home_screen.dart`.
6. Add unit tests for domain logic before wiring the UI.

Keep calculation code independent of Flutter wherever possible. Do not call advertising, billing, storage, or network SDKs directly from feature screens.

## Architecture decisions

- **Feature-first modular monolith:** one app, independently organized features. No microservices.
- **Riverpod:** used for state and dependency injection; avoid service locators unless a concrete need appears.
- **GoRouter:** central route definitions.
- **Offline-first:** current utilities run locally. Add remote services only when a user-facing requirement needs them.
- **Storage:** `shared_preferences` keeps the last-used calculator inputs, dates, name wheel entries, and random tool results on-device. There is no account or cloud sync. A privacy screen lets the user clear saved values.

## Security baseline

- Never put private API keys, signing keys, or service credentials in the Flutter client.
- Minimize permissions and collected data.
- Validate all user inputs and bound numeric ranges.
- Keep dependencies current and review package changes.
- Use HTTPS for any future network communication.
- Do not treat a locally stored premium flag as proof of purchase.
- Add purchase verification and restore flows before releasing paid entitlements.
- Review AdMob consent, child-directed audience settings, and applicable privacy requirements before enabling ads.
- Run `flutter analyze`, tests, and dependency audits in CI.

## Nutrition calculator scope and safety

The included nutrition calculator estimates BMR using the Mifflin–St Jeor equation, estimates daily energy expenditure using an activity multiplier, and provides a configurable macro split. It is an educational estimate, not a diagnosis or medical prescription. It does not yet calculate micronutrient RDAs. Those values need a carefully sourced, age/sex/life-stage-specific reference dataset and review before release.

The calorie target applies a conservative goal adjustment for weight gain/loss. Do not use this calculator for children, pregnancy, lactation, eating-disorder treatment, or medical nutrition therapy without a clinician-reviewed design.

## Before production

This is a starter scaffold, not a production-certified release. Before publishing:
- Confirm dependency versions against the then-current stable Flutter ecosystem.
- Add CI workflows, accessibility review, localization, crash reporting/privacy review.
- Add golden/widget/integration tests as the UI grows.
- Complete security and store-policy reviews.
- Validate nutrition formulas and reference data with qualified sources.

See [docs/PLAY_STORE_RELEASE.md](docs/PLAY_STORE_RELEASE.md) for Android signing and Play Console preparation. The privacy policy draft is in [docs/PRIVACY_POLICY.md](docs/PRIVACY_POLICY.md).

## UI direction

The app uses midnight navy surfaces with violet, cyan, teal, and amber accents. The home screen presents the calculators and random choice tools as distinct cards. Dark mode is the current default.
