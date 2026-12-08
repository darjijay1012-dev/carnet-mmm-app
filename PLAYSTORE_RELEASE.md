# Publishing Carnet to the Google Play Store

**Who this is for:** anyone doing the Play Store submission, technical or not.
Every command is copy-paste. Every value you need is written out below.

**Last updated:** 27 September 2026

---

## Your app's details (copy these when asked)

| Thing | Value |
|---|---|
| App name on the phone | **Carnet** |
| Package / Application ID | **com.carnetmmm.app** |
| Version | **1.0.0** (build 1) |
| Minimum Android | 7.0 (API 24) |
| Targets Android | 16 (API 36) — meets Google's current rule |
| Backend server | https://carnet-mmm-backend-production-2e048566.up.railway.app |
| Firebase project | carnet-mmm |
| Payments | Razorpay, **TEST mode** |
| Business address | Pinjarwad, M.G. Road, Godhra — 389001, Gujarat |

The Application ID **can never be changed** once published. Changing it later
means a brand-new listing with zero users, reviews or installs.

---

# Current status — what is done, what is left

Updated 27 September 2026.

| | Status |
|---|---|
| Signing key created | **DONE** — see below |
| Signed `.aab` built | **DONE** — ready to upload |
| Login works in production | **DONE** — Brevo key is set on Render |
| Push notifications on server | not set — app works, notifications don't arrive |
| **Privacy Policy** | **MISSING — blocks submission** |
| Reviewer test account | not created |
| Icon, graphic, screenshots, descriptions | not created |
| Manual test on a real phone | not done |

## Already done for you

**The signing key exists.** `android\upload-keystore.jks` was created on
27 Sep 2026, valid about 27 years, and `android\key.properties` holds its
passwords. Both are excluded from Git.

> ### Back these two files up today
>
> `carnet_mmm_app\android\upload-keystore.jks`
> `carnet_mmm_app\android\key.properties`
>
> Open `key.properties` in Notepad to see the password. Copy both into a
> password manager, and give a copy to the business owner.
>
> **If you lose them, the app can never be updated again** — not "difficult",
> impossible. The only route would be a new listing under a new package name,
> abandoning every install, rating and review. A copy on the same laptop is not
> a backup.

**A signed bundle is built and ready.** Verified with `jarsigner`:

```
jar verified.
Signed by "CN=Carnet MMM, OU=Carnet, O=Huseni Stationery, L=Godhra, ST=Gujarat, C=IN"
```

Upload this file:

```
Desktop\Projects\Clinet Project\playstore-release\carnet-v1.0.0-build1.aab
```

You can therefore **skip Part 1 Steps 1, 2 and 4** below — they are kept as
reference for future releases.

---

# STOP — one thing still blocks submission

### Privacy Policy is missing

`https://carnet.app/privacy` returns **404 (page not found)**.

Google **requires** a working public privacy policy web page. The Play Console
form cannot be completed without one, and there is no way around it. See
**Part 2, Step 1**.

### Also do before submitting

- **Push notifications** — set `FCM_SERVICE_ACCOUNT_JSON` on Render, or
  notifications silently never arrive.
- **A reviewer account** (Part 2, Step 4) — your login needs an emailed code,
  and a reviewer who cannot get in **will reject the app**.
- **Test on a real phone** (Part 1, Step 5) — nobody has done this yet.

---

# PART 1 — Prepare the app

## Step 1 — Create your signing key — ALREADY DONE

> **Skip this.** The key was created on 27 Sep 2026. These instructions are kept
> for reference only. Running them again would create a **different** key, which
> would break your ability to update the app once it is published.

Think of this as the app's permanent signature. Google uses it to confirm that
an update really came from you.

Open **PowerShell**, then:

```powershell
cd "C:\Users\Dell G15\Desktop\Projects\Clinet Project\mobile-app-repo\carnet_mmm_app\android"
keytool -genkeypair -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

If it says `keytool is not recognized`, use the full path instead:

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

It asks you questions:

| Question | What to type |
|---|---|
| Enter keystore password | Invent a strong password. **Write it down.** |
| Re-enter new password | The same one |
| First and last name | `Carnet MMM` |
| Organizational unit | `Carnet` |
| Organization | `Huseni Stationery` |
| City or Locality | `Godhra` |
| State or Province | `Gujarat` |
| Two-letter country code | `IN` |
| Is CN=... correct? | `yes` |
| Key password for &lt;upload&gt; | Press **Enter** to reuse the keystore password |

### Back this up right now

Copy `upload-keystore.jks` and the passwords somewhere safe and private — a
password manager, plus a copy the business owner keeps.

**If you lose this file or its password, you can never update the app again.**
Not "it's difficult" — it is genuinely impossible. You would have to publish a
new app under a new package name and abandon all existing users and reviews.

Never put it in Git, email it, or paste it into a chat.

## Step 2 — Tell the app about the key — ALREADY DONE

> **Skip this.** `android\key.properties` already exists and is filled in.

In `carnet_mmm_app\android\`, there is a file called `key.properties.example`.
Make a copy of it named exactly **`key.properties`** (no `.example`), open it in
Notepad, and fill in:

```properties
storeFile=upload-keystore.jks
storePassword=THE_KEYSTORE_PASSWORD_YOU_CHOSE
keyAlias=upload
keyPassword=THE_KEY_PASSWORD_YOU_CHOSE
```

Save. Both files are already excluded from Git, so they cannot be uploaded by
accident.

## Step 3 — Turn on login and notifications on the live server

Open the **Render dashboard** → service **carnet-mmm-backend** → **Environment**.
Check that all of these exist. Add any that are missing, then **Save**:

| Variable | Value |
|---|---|
| `BREVO_API_KEY` | **Already set** — signup and login confirmed working |
| `RAZORPAY_KEY_ID` | `rzp_test_Tggbrp1jzZUSjX` |
| `RAZORPAY_KEY_SECRET` | `8U72FB5SiHzAXi8gehNP50YQ` |
| `FCM_SERVICE_ACCOUNT_JSON` | The whole Firebase service-account JSON, pasted as one value |

Render restarts the server by itself. Wait for the deploy to finish.

**Then actually test it:** open the app, sign up with a real email, confirm the
6-digit code arrives. If it doesn't, stop and fix this before going further.

## Step 4 — Build the file you upload to Google — ALREADY DONE

> A signed bundle is ready at `playstore-release\carnet-v1.0.0-build1.aab`.
> Use the commands below only for a *future* release.

```powershell
cd "C:\Users\Dell G15\Desktop\Projects\Clinet Project\mobile-app-repo\carnet_mmm_app"
flutter clean
flutter pub get
flutter build appbundle --release
```

Takes about 5 minutes. When it finishes you will have:

```
build\app\outputs\bundle\release\app-release.aab
```

That `.aab` file is what you upload to Google.

**If the output mentions "signed with the DEBUG key", stop.** Step 2 didn't
work — check that `key.properties` is spelled correctly and sits in the
`android` folder.

A message about *"failed to strip debug symbols"* is **harmless** — ignore it.

## Step 5 — Test the app properly

Install the release build on a real Android phone:

```powershell
flutter install --release
```

Then go through every one of these and tick them off. A reviewer will do the
same, and anything broken means rejection:

- [ ] App opens without crashing
- [ ] Create a new account (OTP email arrives)
- [ ] Log out, then log back in
- [ ] Home screen shows products
- [ ] Browse categories
- [ ] Search for a product
- [ ] Open a product's details
- [ ] Add to cart, change quantity, remove
- [ ] Add a delivery address
- [ ] Checkout with **Cash on Delivery**
- [ ] Checkout with **Online payment** (see test card below)
- [ ] Cancel a payment halfway — the app recovers cleanly
- [ ] Order appears in Orders
- [ ] Order details and tracking open
- [ ] Profile screen works
- [ ] Turn off Wi-Fi and mobile data — app shows a sensible message, not a crash
- [ ] Close and reopen the app — still logged in

**Razorpay test card** (no real money moves):

```
Card:   4111 1111 1111 1111
Expiry: any future date, e.g. 12/30
CVV:    any 3 digits, e.g. 123
OTP:    any, or press Success on the test screen
```

---

# PART 2 — Things you must create

These are not code. Budget a few hours.

## Step 1 — Privacy Policy (BLOCKER)

A public web page explaining what data you collect. It must be reachable by
anyone, without logging in.

**Easiest free option:** create a Google Doc, write the policy, then
**Share → Anyone with the link → Viewer**, and use that link. Google accepts it.

Your policy must honestly cover what Carnet actually collects:

- **Email address** — used to create the account and send login codes
- **Name** — shown on orders
- **Phone number** — so the courier can reach the customer
- **Delivery address** — to deliver orders
- **Order history** — to show past orders
- **Device notification token** — to send order updates

And it must state:

- Data is stored on secure servers (MongoDB Atlas) and sent over encrypted HTTPS
- Payments are handled by **Razorpay**; Carnet never stores card details
- Email delivery uses **Brevo**; notifications use **Google Firebase**
- Customers can request deletion of their account and data
- A contact email for privacy questions

Do **not** copy a generic template from the internet. Google checks that the
policy matches the app, and mismatches get rejected.

Also publish a Terms page and a Refund policy if you can — your app already
links to `carnet.app/tos` and `carnet.app/refund`, and both are currently dead.

## Step 2 — Pictures

| Item | Size | Notes |
|---|---|---|
| App icon | 512 x 512 PNG | Your Carnet logo, square, no rounded corners |
| Feature graphic | 1024 x 500 PNG/JPG | Banner at the top of your store page |
| Phone screenshots | at least 2, ideally 6-8 | Take them on a real phone |

Good screenshots to capture: Home, Categories, a Product page, Cart, Checkout,
Orders, Profile.

**Before screenshotting, make sure no OTP code, password, real customer name,
phone number or address is visible.**

## Step 3 — Descriptions

**Short description** (max 80 characters), for example:

```
Stationery, school and office supplies delivered from Carnet MMM, Godhra.
```

**Full description** (max 4000 characters) — cover what the shop sells, that
customers can browse and order, payment options (online and cash on delivery),
order tracking, and that you are based in Godhra. Write plainly, and don't
promise features the app doesn't have.

## Step 4 — A test account for Google's reviewer

The reviewer must be able to log in. Your app emails a login code — **the
reviewer cannot receive your email**, so you must hand them a working account.

Create a dedicated account, for example `playreview@...`, and verify you can log
into it. You will paste its details into Play Console later.

> **Important:** because login needs an emailed code, this needs care. If the
> reviewer cannot get in, the app **will** be rejected. If your team cannot
> supply an inbox the reviewer can use, ask your developer to add a fixed test
> account that skips the OTP step — a normal and accepted practice.

---

# PART 3 — Google Play Console

## Step 1 — Account

Go to **https://play.google.com/console** and sign in.

If you don't have a developer account yet: one-time **$25** fee, and identity
verification that can take a few days. Start this early.

> **Important:** for *personal* developer accounts created after 13 Nov 2023,
> Google requires a **closed test with at least 12 testers, opted in for 14
> continuous days**, before you may publish publicly. A *company/organisation*
> account does not have this rule. Check which you have — it changes your
> timeline by two weeks.

## Step 2 — Create the app

**All apps → Create app**

- App name: **Carnet**
- Default language: **English (India)**
- App or game: **App**
- Free or paid: **Free**
- Tick the declarations → **Create app**

## Step 3 — Work through the setup list

Play Console shows a checklist. Take it top to bottom.

| Task | What to answer for Carnet |
|---|---|
| App access | **All functionality is restricted** → add the reviewer login from Part 2 Step 4 |
| Ads | **No, my app does not contain ads** |
| Content rating | Fill the questionnaire — it's a shopping app, no objectionable content |
| Target audience | **18 and over** (simplest for a shop with payments) |
| News app | **No** |
| Data safety | See the table below |
| Government apps | **No** |
| Financial features | **No** — you sell goods; you're not a lending/banking app |
| Privacy policy | Paste your URL from Part 2 Step 1 |

### Data safety answers for Carnet

This form is long and confusing. Here is exactly what your app does.

**Does your app collect or share user data?** → **Yes**

| Data type | Collected | Shared | Required | Why |
|---|---|---|---|---|
| Name | Yes | No | Yes | Order and delivery |
| Email address | Yes | No | Yes | Account creation and login |
| Phone number | Yes | No | Yes | Delivery contact |
| Address | Yes | No | Yes | Delivering the order |
| Purchase history | Yes | No | Yes | Showing past orders |
| App interactions | Yes | No | No | App functionality |

For every item also tick:

- **Is this data encrypted in transit?** → **Yes**
- **Can users request data deletion?** → **Yes**

Payment information: **not collected by your app** — Razorpay handles it, and
card details never touch your servers.

## Step 4 — Store listing

**Grow → Store presence → Main store listing.** Paste your descriptions, upload
the icon, feature graphic and screenshots from Part 2, and add a contact email.

## Step 5 — Upload the app

Start with **Testing → Internal testing** (safer than going straight to public):

1. **Create new release**
2. Upload `app-release.aab`
3. If asked about **Play App Signing**, **accept** — Google keeps a backup of your
   signing key, which protects you
4. Release name: `1.0.0 (1)`
5. Release notes:
   ```
   Initial release.

   - Create an account and sign in
   - Browse stationery and office supplies
   - Search and filter products
   - Shopping cart and checkout
   - Online payment and cash on delivery
   - Order history and tracking
   ```
6. **Next → Save → Publish**

Add your own email as an internal tester, install from the link Google gives
you, and run the Part 1 Step 5 checklist again on that build.

## Step 6 — Go public

When the internal test looks good: **Production → Create new release** → same
`.aab` → **Send for review**.

Review usually takes a few days, and can take up to a week or two for a first
submission. Watch your developer email.

**If Google rejects it:** read the exact reason they give. Fix that specific
thing. If you change any code, increase the version in `pubspec.yaml`
(`1.0.0+1` becomes `1.0.1+2`) and rebuild — Google refuses a repeat of the same
build number.

---

# PART 4 — After the app is live

## Step 1 — Get your public link

```
https://play.google.com/store/apps/details?id=com.carnetmmm.app
```

Open it in a **private/incognito window** to confirm the public can see it.

## Step 2 — Send it to Razorpay

1. Log in to the **Razorpay Dashboard**
2. **Account & Settings → Website and app settings**
3. **Add website/app** → choose **App**
4. Paste the Play Store link
5. Say that login is required, and give them the reviewer account
6. Submit for verification

Razorpay reviews it and then enables your **Live** API keys.

## Step 3 — Switch Razorpay to Live (only after they approve)

On **Render → Environment**, replace:

```
RAZORPAY_KEY_ID      = your LIVE key id
RAZORPAY_KEY_SECRET  = your LIVE key secret
```

**Nothing in the app changes** — it receives the key from the server. No new
build, no new Play Store upload.

Then make **one small real purchase yourself** and confirm the money arrives,
the order is created, and the status updates correctly.

---

# Releasing an update later

1. Make the changes
2. Open `pubspec.yaml` and raise the version: `1.0.0+1` becomes `1.0.1+2`
   (the number after `+` **must** increase every single time)
3. `flutter build appbundle --release`
4. Play Console → Production → Create new release → upload → write notes → submit

---

# Quick word list

| Word | Means |
|---|---|
| **AAB** | The app file you upload to Google (`.aab`) |
| **APK** | The installable app file, for testing outside the Play Store |
| **Keystore** | Your permanent signing key — guard it carefully |
| **Package / Application ID** | The app's permanent internal name, `com.carnetmmm.app` |
| **targetSdk** | Which Android version the app is built for (36 = Android 16) |
| **OTP** | The 6-digit code emailed when signing in |
| **Environment variable** | A setting stored on the server, not in the code |

# Related documents

| File | Covers |
|---|---|
| `BUILD_APK.md` | Building and installing test APKs |
| `RELEASE_SIGNING.md` | The signing key in more technical detail |
| `PUSH_SETUP.md` | Firebase notification setup |
