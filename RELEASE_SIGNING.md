# Release Signing — Android

_Last updated: 2026-09-26_

Every Android app must be cryptographically signed. Google Play ties the app's
identity to the **signing key**, not to your account: whoever holds this key can
publish an update that Play accepts as genuinely yours, and if you lose it you
can never update the app again — only publish a new listing under a new package
id, with no carry-over of users, installs or reviews.

Gradle is already wired for this (`android/app/build.gradle.kts`). Until you
create the keystore, release builds fall back to the **debug** key and print a
loud warning. Such an APK sideloads fine for testing; Play rejects it.

---

## Step 1 — Generate the keystore (once, ever)

From the `carnet_mmm_app/android/` directory:

```bash
keytool -genkey -v -keystore carnet-release.jks -keyalg RSA \
  -keysize 2048 -validity 10000 -alias carnet
```

`keytool` ships with the JDK — if it is not on PATH, use the one bundled with
Android Studio:

```
"C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"
```

It prompts for a keystore password, a key password, and a name/organisation
(the name fields are cosmetic — they never appear to users). `-validity 10000`
is ~27 years; a key that expires before your last update makes that update
impossible, so do not shorten it.

## Step 2 — Point Gradle at it

Copy `android/key.properties.example` to `android/key.properties` and fill in
the two passwords you just chose:

```properties
storeFile=carnet-release.jks
storePassword=<the keystore password>
keyAlias=carnet
keyPassword=<the key password>
```

`storeFile` is resolved relative to `android/`.

## Step 3 — Build

```bash
flutter build apk --release          # sideload / direct download
flutter build appbundle --release    # .aab — the format Play Store requires
```

The debug-key warning disappears once `key.properties` is found. Confirm what
actually signed the APK with `apksigner` (from the Android SDK build-tools —
`keytool -printcert -jarfile` does NOT work here, as it only reads v1/JAR
signatures while modern APKs use APK Signature Scheme v2/v3):

```bash
"$LOCALAPPDATA/Android/Sdk/build-tools/37.0.0/apksigner.bat"   verify --print-certs build/app/outputs/flutter-apk/app-release.apk
```

A debug-signed APK shows `V2 Signer: certificate DN: C=US, O=Android,
CN=Android Debug`. Yours will show the name you entered in Step 1.

---

## Back these up — offline, today

Losing either of these ends your ability to update the app on Play:

| File | Risk |
|---|---|
| `android/carnet-release.jks` | Irreplaceable. No recovery, no reissue. |
| `android/key.properties` | Holds both passwords in plaintext. |

Both are **gitignored on purpose** (`android/.gitignore` covers
`key.properties`, `**/*.keystore`, `**/*.jks`) and must never be committed — a
public repo with a keystore in it means anyone can ship updates as you.

Store a copy somewhere durable and private: a password manager, or an encrypted
backup held by the business owner rather than only on this laptop. A keystore
that exists on exactly one machine is one disk failure away from being lost.

> Google Play App Signing (opt-in at first upload) has Google hold the final
> signing key and re-sign your uploads, which protects you from losing *this*
> key. It is worth enabling — but you still need this key to make that first
> upload, and to authenticate later uploads.
