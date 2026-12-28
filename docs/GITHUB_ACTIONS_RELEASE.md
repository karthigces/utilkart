# Automatic GitHub releases

`.github/workflows/main-release.yml` builds a signed Android APK and creates a prerelease for each push to `main`. You can also start it manually from the repository's Actions tab. If any signing secret is missing, the workflow skips the release build instead of failing; add the secrets and start a manual run from `main` to publish.

## Required repository secrets

In GitHub, open **Settings → Secrets and variables → Actions** and add these repository secrets. Make sure Actions can use a `GITHUB_TOKEN` with repository contents write permission.

| Secret | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Base64 text of `android/upload-keystore.jks` |
| `ANDROID_STORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_PASSWORD` | Key password |
| `ANDROID_KEY_ALIAS` | Key alias |

On macOS, create the Base64 value locally with:

```sh
base64 -i android/upload-keystore.jks | tr -d '\n'
```

Paste that output directly into the GitHub secret field. Keep the keystore and signing values out of Git and out of workflow logs. The workflow writes a temporary `android/key.properties` on the runner, builds `utilkart-release.apk`, and attaches it to a prerelease named for that run.

The workflow currently publishes Android APKs. Creating an installable iOS IPA needs an Ad Hoc signing certificate and provisioning profile configured separately. For a manual run, select the `main` branch.
