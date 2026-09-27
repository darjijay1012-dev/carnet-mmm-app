# Building the Carnet MMM APK

_Last updated: 2026-09-26_

## TL;DR

```bash
cd carnet_mmm_app
flutter build apk --release
```

Output:

```
carnet_mmm_app/build/app/outputs/flutter-apk/app-release.apk     (~57 MB)
```

That APK points at the **live production backend** and is ready to sideload.
No `--dart-define` needed.

---

## Before your first build

| Requirement | Notes |
|---|---|
| Flutter 3.41.7+ | `flutter --version` |
| JDK 17 | Bundled with Android Studio at `C:\Program Files\Android\Android Studio\jbr` |
| `android/app/google-services.json` | **Required — the build fails without it.** Not in the repo by default. See below. |
| `android/key.properties` | Optional. Without it you get a debug-signed APK. See `RELEASE_SIGNING.md`. |

### Getting `google-services.json`

Firebase Console → project **carnet-mmm** → ⚙️ Project settings → Your apps →
Android app `com.carnetmmm.app` → download `google-services.json`, and place it
at exactly:

```
carnet_mmm_app/android/app/google-services.json
```

Not `android/google-services.json`, not `lib/`. The Google Services Gradle
plugin fails the build if it is missing — deliberately, so a build can never
silently succeed with push misconfigured.

---

## Build variants

```bash
# Standard release APK — one file, all architectures
flutter build apk --release

# Smaller per-architecture APKs (~3 files, roughly half the size each)
flutter build apk --release --split-per-abi

# Android App Bundle — the format Google Play requires
flutter build appbundle --release
# -> build/app/outputs/bundle/release/app-release.aab

# Debug build — larger and slower, for development only
flutter build apk --debug
```

## Pointing at a different backend

The default is the hosted production backend, baked into
`lib/core/network/api_endpoints.dart`. Override at build time:

```bash
# Local backend, physical device on the same Wi-Fi (use your machine's LAN IP)
flutter build apk --release --dart-define=BASE_URL=http://10.173.120.157:4000

# Local backend, Android emulator
flutter build apk --release --dart-define=BASE_URL=http://10.0.2.2:4000
```

`10.0.2.2` works **only** on the emulator. On a real phone it routes nowhere
and every request times out.

## Installing

```bash
# Over USB, with USB debugging enabled
flutter install --release

# Or copy the .apk to the phone and tap it
# (requires "install from unknown sources")
```

---

## Troubleshooting

### `File google-services.json is missing`

```
Execution failed for task ':app:processReleaseGoogleServices'.
> File google-services.json is missing.
```

You skipped the prerequisite above. Download it from Firebase and place it at
`android/app/google-services.json`.

### `WARNING: release build is signed with the DEBUG key`

Expected when `android/key.properties` is absent. The APK installs and runs
normally and is fine for testing — but **Google Play will reject it**, and an
app published under one key can never be updated with a different one. See
`RELEASE_SIGNING.md` to set up a real keystore.

Check what actually signed an APK — use `apksigner`, from the Android SDK
build-tools. (`keytool -printcert -jarfile` reports "Not a signed jar file": it
only reads v1/JAR signatures, and modern APKs use APK Signature Scheme v2/v3.)

```bash
# Path varies by build-tools version; pick the newest you have installed.
"$LOCALAPPDATA/Android/Sdk/build-tools/37.0.0/apksigner.bat"   verify --print-certs build/app/outputs/flutter-apk/app-release.apk
```

A debug-signed APK reports:

```
V2 Signer: certificate DN: C=US, O=Android, CN=Android Debug
```

A properly signed one shows the name you entered when creating the keystore.

### `JAVA_HOME is not set`

Only affects direct `./gradlew` invocations; `flutter build` finds its own JDK.

```bash
export JAVA_HOME="/c/Program Files/Android/Android Studio/jbr"   # Git Bash
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"   # PowerShell
```

### Stale or inexplicable build errors

```bash
flutter clean && flutter pub get && flutter build apk --release
```

Expect a full rebuild to take ~5 minutes; incremental builds are far quicker.

### App runs but shows no data

The APK is reaching the backend but getting nothing. Usually the backend is
cold — the host spins down when idle and the first request can take 30–60s
while both HTTP clients time out at 20s. Open the backend's `/health` in a
browser, wait for it to respond, then retry.

### Push notifications never arrive

Check `flutter logs` while signing in. A boxed
`PUSH NOTIFICATIONS ARE DISABLED` banner means the Firebase config is missing
or does not match the app id. If the token registers but nothing arrives, the
backend side is likely unset — see `PUSH_SETUP.md`. Device push also needs
Google Play **Services** on the device, so test on a physical phone; most
emulator images lack it.

---

## Facts worth knowing

- **Package id:** `com.carnetmmm.app` — permanent, and must match the package
  registered in Firebase. Do not change it.
- **Never commit** `android/key.properties`, `*.jks`, or `*.keystore`. Already
  gitignored.
- `google-services.json` is safe to commit — it ships inside every APK anyway.
  The Firebase **service-account** key is the opposite: a real secret that
  belongs only in the backend host's environment variables.

## Related docs

| Doc | Covers |
|---|---|
| `PUSH_SETUP.md` | Firebase / FCM setup, both app and backend sides |
| `RELEASE_SIGNING.md` | Keystore creation, Play Store signing |
