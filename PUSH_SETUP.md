# Push Notifications — Activation Guide

_Last updated: 2026-07-04_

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
2. Add an **Android app** with package `com.example.carnet`
   (see `android/app/build.gradle` → `applicationId`; change both if you rebrand).
3. (iOS) Add an **iOS app** with your bundle id.

## Step 2 — Wire the app with FlutterFire

Easiest path (generates config for all platforms):

```bash
dart pub global activate flutterfire_cli
cd huseni_hub
flutterfire configure
```

This creates `lib/firebase_options.dart` and drops
`android/app/google-services.json` (+ iOS `GoogleService-Info.plist`).

Then point init at the generated options:

```dart
// push_service.dart → init()
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

(Currently it calls `Firebase.initializeApp()` with no options, which reads the
native config; either form works once the config files exist.)

## Step 3 — Android Gradle (FlutterFire usually does this for you)

- `android/build.gradle` → `dependencies { classpath 'com.google.gms:google-services:4.4.2' }`
- `android/app/build.gradle` → `apply plugin: 'com.google.gms.google-services'`
  (or add to the `plugins { }` block).
- Ensure `minSdkVersion >= 21`.

## Step 4 — Backend service account

Firebase Console → Project Settings → **Service accounts** → *Generate new
private key*. Set on the backend host (Railway → Variables):

```
FCM_SERVICE_ACCOUNT_JSON=<paste the JSON string, or an absolute path to the file>
```

Restart the backend; logs should show `Firebase Admin initialised for FCM push.`

## Step 5 — Test end to end

1. Run the app on a **physical device** (emulators need Play Services).
2. Sign in → the app registers its token (`POST /users/me/push-tokens`).
   Backend log: `device token registered` on the app side.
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
