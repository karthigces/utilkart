# UtilKart

**Everyday tools, all in one place.** UtilKart is an offline-first Flutter app with practical calculators and simple decision-making tools. It has a colorful dark interface, and it saves supported inputs on your device so you can pick up where you left off.

## 🧰 Utilities

| Icon | Utility | What it does |
| --- | --- | --- |
| 📅 | **Days calculator** | Count the days between two dates. |
| 🌙 | **Chandrashtama day** | Choose your rasi to check whether today is a Chandrashtama day and see upcoming dates. The current calendar data covers 2027. |
| ⚖️ | **BMI calculator** | Estimate BMI from your height and weight. |
| 🥗 | **Daily nutrition** | Estimate daily energy needs and suggested macronutrient targets from your details and goals. |
| 🎲 | **Dice roller** | Roll a six-sided die. |
| 🪙 | **Coin toss** | Flip a coin to get heads or tails. |
| 🎡 | **Name wheel** | Add names and spin to choose one at random. |

## ✨ App details

- Works offline; no account or backend is required.
- Saves supported calculator inputs, selected dates, and name-wheel entries on the device.
- Includes a privacy screen where saved app data can be cleared.
- Built with Flutter, Dart, Riverpod, GoRouter, and Material 3.

## 📲 Get UtilKart

Download the latest Android APK from [GitHub Releases](https://github.com/karthigces/utilkart/releases). On your Android device, open the downloaded APK and follow the installation prompts. Android may ask you to allow installs from your browser or file manager.

## 🚀 Run from source

### Requirements

- Flutter SDK on the stable channel
- Android Studio or Android SDK for Android builds
- Xcode for iOS builds on macOS

### Start the app

```sh
flutter pub get
flutter devices
flutter run -d <device-id>
```

To build a release APK locally:

```sh
flutter build apk --release
```

## 🤖 GitHub releases

The workflow in `.github/workflows/main-release.yml` can build a signed Android APK and publish a prerelease when changes reach `main`. It can also be started manually from the repository’s **Actions** tab. Android signing secrets must be configured first; see [the release setup guide](docs/GITHUB_ACTIONS_RELEASE.md).

## 🗂️ Project layout

```text
lib/
  app/          App setup, routing, and theme
  core/         Shared widgets and utilities
  features/     Individual app tools and screens
assets/
  data/         Utility data, including the 2027 Chandrashtama calendar
  icons/        SVG icons
docs/           Release and privacy documentation
```

## 🔒 Privacy

UtilKart’s current utilities run on-device. Calculator inputs and saved tool entries use local storage; there is no account or cloud sync. See [the privacy policy](docs/PRIVACY_POLICY.md) for details.

## 🩺 Nutrition estimate note

The nutrition calculator provides estimates for general informational use. It is not a medical diagnosis or a treatment plan. Do not rely on it for medical nutrition care without guidance from a qualified clinician.
