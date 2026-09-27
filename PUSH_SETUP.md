# Push Notifications — Activation Guide

_Last updated: 2026-07-20_

The **in-app notification bell already works today** with zero setup: admin
broadcasts are written to each user's feed on the backend and the app shows them
(`GET /v1/notifications`). This document is only for enabling **OS-level device
push** (notifications when the app is backgrounded/closed) via Firebase Cloud
Messaging (FCM).

The code is already in place and defensive — until these steps are done, the app
runs normally with device push disabled.

---

## What's already done (no action needed)

- **Backend**: FCM sender (`services/fcm.service.js`), device-token endpoints,
  admin broadcast + scheduler, and in-app feed fan-out. Just set one env var
  (below).
- **App**: `core/notifications/push_service.dart` — token registration on
  sign-in, message handlers, graceful disable when unconfigured. Deps
  `firebase_core` + `firebase_messaging` are in `pubspec.yaml`.

---

## Step 1 — Create/choose a Firebase project (owner's Google account)

1. https://console.firebase.google.com → Add project (or reuse one).
2. Add an **Android app**. The package name must match `applicationId` in
   `android/app/build.gradle.kts`, which is **`com.carnetmmm.app`**.
3. (iOS) Add an **iOS app** with the bundle id from
   `ios/Runner.xcodeproj/project.pbxproj` (`PRODUCT_BUNDLE_IDENTIFIER`).

### Package id — settled 2026-09-26

The Flutter scaffold default `com.example.carnet` was replaced with
**`com.carnetmmm.app`** (Google Play permanently rejects `com.example.*`).
Verified to compile via `./gradlew :app:compileReleaseKotlin`.

Register the Firebase Android app under exactly this name — `google-services.json`
is bound to it, and a mismatch fails the build. Do not change it again after the
first Play Store upload: the id is frozen at that point, and a new id means a new
listing with no carry-over of users, installs or reviews.

It lives in four places that must stay in agreement — `namespace` and
`applicationId` in `android/app/build.gradle.kts`, the source directory
`android/app/src/main/kotlin/com/carnetmmm/app/`, and the `package` declaration
at the top of `MainActivity.kt`.

iOS still carries the pre-rebrand `com.example.huseniHub` in
`ios/Runner.xcodeproj/project.pbxproj` — unaddressed, since iOS push also needs a
paid Apple Developer account.

## Step 2 — Drop in the config files

Place the files downloaded from the Firebase console at exactly:

| Platform | Path |
|---|---|
| Android | `carnet_mmm_app/android/app/google-services.json` |
| iOS | `carnet_mmm_app/ios/Runner/GoogleService-Info.plist` |

The iOS plist must also be added to the Xcode project (drag into `Runner` in
Xcode with "Copy items if needed" ticked) — dropping it on disk alone does not
put it in the app bundle, and `Firebase.initializeApp()` will fail at runtime.

`PushService.init()` calls `Firebase.initializeApp()` with no arguments, which
reads these native config files directly. **No `lib/firebase_options.dart` is
required.** If you prefer the generated-options route instead:

```bash
dart pub global activate flutterfire_cli
cd carnet_mmm_app
flutterfire configure
```

…then pass `options: DefaultFirebaseOptions.currentPlatform` in
`push_service.dart`. Either form works; do not do both half-way.

## Step 3 — Android Gradle

Already wired (2026-07-20), no action needed:

- `android/settings.gradle.kts` → `id("com.google.gms.google-services") version "4.4.2" apply false`
- `android/app/build.gradle.kts` → `id("com.google.gms.google-services")` in the `plugins` block
- Core library desugaring enabled (required by `flutter_local_notifications`)

Note the Gradle plugin **fails the build** if `google-services.json` is absent.
That is intentional — a build that silently succeeds without push config is
exactly how this bug stayed hidden.

## Step 4 — Backend service account

Firebase Console → Project Settings → **Service accounts** → *Generate new
private key*. Set on the backend host (Render → the service → Environment):

```
FCM_SERVICE_ACCOUNT_JSON=<paste the JSON string, or an absolute path to the file>
```

Restart the backend; logs should show `Firebase Admin initialised for FCM push.`

## Step 5 — Test end to end

1. Run the app on a **physical device** (emulators need Play Services).
2. Sign in → the app registers its token (`POST /v1/users/me/push-tokens`).
   App log: `PushService: device token registered`.
   If instead you see the boxed `PUSH NOTIFICATIONS ARE DISABLED` banner, stop
   — the config files are wrong or missing, and nothing downstream will work.
   Confirm with: `User.pushTokens[]` is non-empty for that account in Mongo.
3. Admin site → Notifications → **Send now** → target All.
4. Background the app → the OS notification should arrive, **and** the in-app
   bell shows it either way.

---

## Notes / decisions

- We deliberately kept **JWT auth** and **R2/S3 image uploads** non-Firebase;
  FCM is used **only** for push (the backend already depends on `firebase-admin`).
- If you never configure Firebase, everything else keeps working and admin push
  is still delivered via the in-app feed. No crashes, no hard dependency.
- iOS additionally requires an **APNs key** uploaded to Firebase (Cloud
  Messaging settings) and Push Notifications capability in Xcode.
