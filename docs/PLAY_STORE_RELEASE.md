# Google Play release checklist

## Project setup completed

- Android application ID: `com.karthigces.utilkart`.
- Target SDK: Android 16 / API 36, required for new apps and updates submitted from August 31, 2026.
- Release builds use a dedicated release signing config. They do not fall back to the debug key.
- Android backup is disabled for the app's locally stored calculator values.
- The app has no account system, ads, or analytics SDKs.
- A privacy page is available in the app and the policy draft is in `docs/PRIVACY_POLICY.md`.

## Before the first upload

1. Choose Google Play App Signing in Play Console. Generate an upload key and keep the keystore and passwords in a secure place outside Git.
2. Copy `android/key.properties.example` to `android/key.properties`, then fill in the actual values. The real file is ignored by Git.
3. Confirm the Play Console app uses `com.karthigces.utilkart`. Application IDs are permanent after the app is created.
4. Increment the `+buildNumber` in `pubspec.yaml` for each upload. The first release can use the current `+1` if no bundle has been uploaded yet.
5. Build the signed Android App Bundle with `flutter build appbundle --release`. The bundle is written to `build/app/outputs/bundle/release/app-release.aab`.
6. Upload first to an internal or closed testing track and review the Play pre-launch report.

## Play Console declarations and listing

- Complete the Health apps declaration. UtilKart includes BMI and nutrition/weight-management estimates.
- Complete Data safety based on the release's actual behavior. The current app stores inputs locally and does not transmit them; review again if analytics, crash reporting, cloud sync, or other SDKs are added.
- Add the public URL for `docs/PRIVACY_POLICY.md` to the store listing and privacy policy field after the document is pushed to a public hosting location.
- Include the health disclaimer in the store description: estimates only; not a medical device and not for diagnosis, treatment, cure, or prevention.
- Add `store-assets/app-icon-512.png` and `store-assets/feature-graphic-1024x500.png` as Play listing artwork. Capture current phone screenshots for the store listing; the launcher icon is not a substitute for screenshots.
- Complete the content rating, target audience, app access, and other Play Console forms truthfully for the final app.

## Release signing file

`android/key.properties` is local-only. Never commit it, the upload keystore, passwords, or signing certificates containing private key material. If the upload key is lost, use the Play Console upload-key reset process; the Play app-signing key is managed separately by Google when Play App Signing is enabled.
