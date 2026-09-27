# How to Publish the Carnet App to Google Play

**A complete, step-by-step guide for non-technical users.**

You do not need to understand programming to follow this. Everything technical
has already been done — the app is built, signed and ready. What remains is
account setup, filling in forms, and uploading one file.

**Expect to spend:** 2–3 hours of your own work, plus waiting time for Google
(a few days for identity checks, a few more for the app review).

**What it costs:** a one-time **$25 USD** (about ₹2,100) to Google. Nothing else.
There is no yearly fee.

---

## 1. What you need before you start

### 1.1 The app file

Already built and ready:

```
Desktop\Projects\Clinet Project\playstore-release\carnet-v1.0.0-build1.aab
```

This single `.aab` file is the app. You will upload it to Google in Step 5.
Do not rename it, open it, or edit it.

### 1.2 A Google account

Use a business Google account, not a personal one you might lose access to.
Whoever owns this account owns the app listing.

### 1.3 A payment card

A credit or debit card that works for international payments, for the $25 fee.
Most Indian bank cards work; some require international transactions to be
enabled first in your banking app.

### 1.4 Identity documents

Google verifies who you are. Keep ready:

- A government photo ID (Aadhaar, passport, or driving licence)
- Your legal name and address exactly as printed on that ID
- A working phone number

### 1.5 Your website

The policy pages must be live before you can finish the forms:

- Privacy Policy page
- Terms page
- Refund policy page

If the site is not yet published to Vercel, do that first. You cannot complete
the Play Console forms without a working privacy policy link.

### 1.6 Pictures and text

| Item | Requirement |
|---|---|
| App icon | 512 × 512 pixels, PNG |
| Feature graphic | 1024 × 500 pixels, PNG or JPG |
| Screenshots | At least 2, ideally 6–8, taken on a real phone |
| Short description | Maximum 80 characters |
| Full description | Maximum 4000 characters |

Before taking screenshots, make sure no OTP code, password, real customer name,
phone number or address is visible on screen.

### 1.7 A test account for Google's reviewer

A real person at Google will install the app and try to use it. Because Carnet
requires a login, you must give them an account that works.

This needs thought: signing in emails a 6-digit code, and the reviewer cannot
read your email. Either give them access to a mailbox, or ask your developer to
set up a test account that skips the code step. If the reviewer cannot get in,
the app is rejected.

---

## 2. Create your Google Play Developer account

**Do this first — the identity check can take several days, and nothing else
can proceed until it clears.**

### Step 2.1 — Open the Play Console

Go to **https://play.google.com/console** and sign in with your Google account.

### Step 2.2 — Choose your account type

Google asks whether you are an **organisation** or an **individual**.

| Choose | If |
|---|---|
| **Organisation** | You have a registered business. Requires a D-U-N-S number (free, but takes up to 30 days to obtain). |
| **Individual** | You are publishing as a person. Faster to set up. |

**This choice matters more than it looks.** Individual accounts created after
13 November 2023 must run a closed test with **at least 12 testers for 14
continuous days** before they are allowed to publish publicly. Organisation
accounts do not have this rule.

If two weeks of testing is acceptable, Individual is simpler. If you need to
publish sooner and have a registered business, Organisation is worth the setup.

### Step 2.3 — Fill in your details

Enter your name, address and phone number **exactly as they appear on your ID**.
A mismatch is the most common reason verification fails.

### Step 2.4 — Pay the $25 fee

Google asks for payment by card. This is charged **once, forever** — it is not
a subscription and there is no renewal.

If the payment is declined, it is usually because international transactions are
disabled on the card. Enable them in your banking app and try again.

### Step 2.5 — Verify your identity

Upload a photo of your ID when asked. Google reviews it and emails you the
result. This typically takes **2–3 days** and can take longer.

You cannot publish until this shows as verified. Continue with the sections
below while you wait — most of the work can be done in advance.

---

## 3. Create the app listing

Once your account is verified, sign in to the Play Console.

### Step 3.1 — Create the app

Click **All apps**, then **Create app**, and fill in:

| Field | Value |
|---|---|
| App name | `Carnet` |
| Default language | English (India) |
| App or game | App |
| Free or paid | Free |

Tick the declaration checkboxes and click **Create app**.

> **Free or paid cannot be changed later.** Choose **Free** — customers pay for
> goods inside the app, which is different from paying for the app itself.

### Step 3.2 — Understand the dashboard

Play Console shows a checklist of tasks. Work through it top to bottom. Some
tasks unlock only after others are finished, so the order matters.

---

## 4. Complete the required forms

These are under **Policy → App content** in the left-hand menu.

### 4.1 Privacy Policy

Paste the link to your live privacy page, for example:

```
https://your-site.vercel.app/privacy
```

Open the link in a private browser window first to confirm it loads for someone
who is not signed in. Google checks this.

### 4.2 App access

Choose **All or some functionality is restricted**, then add instructions for
the reviewer. For example:

```
The app requires an account to browse and order.

Email:    playreview@example.com
Password: (not applicable - login uses a 6-digit code emailed to the address)

Steps:
1. Open the app and tap Sign in.
2. Enter the email above.
3. The 6-digit code will be sent to that mailbox.
4. After signing in, all screens are accessible.
```

Replace with your real reviewer account details. **Test it yourself first.**

### 4.3 Ads

Choose **No, my app does not contain ads.**

### 4.4 Content rating

Answer the questionnaire honestly. Carnet is a shopping app with no violence,
gambling or adult content, so it will receive a low age rating. The
questionnaire takes about five minutes.

### 4.5 Target audience

Select **18 and over**. This is the simplest choice for an app that takes
payments, and avoids the extra rules that apply to apps aimed at children.

### 4.6 Data safety

This is the longest form. It asks exactly what information your app collects.

Start with: **Does your app collect or share any of the required user data
types?** → **Yes**

Then declare the following:

| Data type | Collected | Shared | Required | Purpose |
|---|---|---|---|---|
| Name | Yes | No | Yes | App functionality |
| Email address | Yes | No | Yes | App functionality, Account management |
| Phone number | Yes | No | Yes | App functionality |
| Address | Yes | No | Yes | App functionality |
| Purchase history | Yes | No | Yes | App functionality |
| App interactions | Yes | No | No | Analytics |

For every item, also answer:

- **Is this data encrypted in transit?** → **Yes**
- **Can users request that data be deleted?** → **Yes**

**Do not declare payment information.** Razorpay handles payments, and card
details never reach the Carnet servers.

> Your answers here must match your Privacy Policy. Google compares the two, and
> a mismatch is a common rejection reason.

### 4.7 Other declarations

| Question | Answer |
|---|---|
| Is this a news app? | No |
| Is this a government app? | No |
| Does it have financial features? | No — you sell goods, you are not a bank or lender |
| Does it use advertising ID? | No |

---

## 5. Build your store listing

Go to **Grow → Store presence → Main store listing**.

### 5.1 Text

- **App name:** Carnet
- **Short description:** one sentence, maximum 80 characters
- **Full description:** what the shop sells, how ordering works, payment options,
  delivery and tracking, and that you are based in Godhra

Write plainly. Do not promise features the app does not have — Google checks the
description against the app.

### 5.2 Pictures

Upload the app icon, feature graphic and screenshots prepared in Step 1.6.

### 5.3 Contact details

Add the email address and phone number customers should use. These appear
publicly on your Play Store page, so use business contacts, not personal ones.

Click **Save**.

---

## 6. Upload the app

### 6.1 Start with internal testing

Go to **Testing → Internal testing** rather than straight to Production. This
lets you install exactly what Google will publish and check it before the public
sees it.

Click **Create new release**.

### 6.2 Accept Play App Signing

Google offers to manage your app's signing key. **Accept this.** It means Google
keeps a secure backup of the key, which protects you if the original is ever
lost.

### 6.3 Upload the file

Drag in:

```
carnet-v1.0.0-build1.aab
```

Google checks the file, which takes a minute or two. If it reports errors, note
the exact wording and send it to your developer.

### 6.4 Name the release and add notes

**Release name:** `1.0.0 (1)`

**Release notes:**

```
Initial release.

- Create an account and sign in
- Browse stationery and office supplies
- Search and filter products
- Shopping cart and checkout
- Online payment and cash on delivery
- Order history and delivery tracking
```

Click **Next**, then **Save**, then **Publish release**.

### 6.5 Test it yourself

Add your own email under **Testers**, open the link Google provides, install the
app, and check everything works:

- Creating an account and receiving the code
- Browsing products
- Adding to cart and checking out
- Paying online and by cash on delivery
- Viewing orders

Anything broken here will also be broken for the reviewer.

---

## 7. Publish to the public

Once internal testing looks right, go to **Production → Create new release**,
upload the same `.aab`, add the same release notes, and click
**Send for review**.

### What happens next

| Stage | Typical time |
|---|---|
| In review | A few days, sometimes up to two weeks for a first app |
| Approved | The app appears on Google Play |
| Rejected | Google emails the exact reason |

Watch the email address on your Google account.

### If Google rejects the app

Do not resubmit the same file. Read the reason they give, fix that specific
issue, and submit again. If any code changed, your developer must build a new
file with a higher version number — Google refuses a repeat of the same build.

Common reasons for rejection:

- The privacy policy link does not load
- Data safety answers do not match the privacy policy
- The reviewer could not log in
- The app crashed during review

---

## 8. After the app is live

### 8.1 Get your public link

Your app's address will be:

```
https://play.google.com/store/apps/details?id=com.carnetmmm.app
```

Open it in a private browser window to confirm the public can see it.

### 8.2 Send the link to Razorpay

The app currently uses Razorpay **test mode**, which means no real money moves.
Razorpay needs to see the published app before enabling real payments.

1. Sign in to the Razorpay Dashboard
2. Go to **Account & Settings → Website and app settings**
3. Click **Add website/app** and choose **App**
4. Paste your Play Store link
5. Say that login is required and provide the reviewer account
6. Submit for verification

### 8.3 Switch on real payments

Once Razorpay approves, they give you live API credentials. Your developer
updates two settings on the server — **no new app version is needed**, because
the app receives the payment key from the server.

Then make one small real purchase yourself and confirm the money arrives, the
order is created, and the status updates.

---

## 9. Releasing updates later

For every future version:

1. Your developer makes the changes and increases the version number
2. They build a new `.aab` file
3. Play Console → **Production → Create new release**
4. Upload, write short release notes, and submit

Updates are usually reviewed faster than the first submission.

---

## 10. Words you will see

| Word | What it means |
|---|---|
| **AAB** | The app file you upload to Google |
| **APK** | An app file for installing directly on a phone, outside the Play Store |
| **Package name** | The app's permanent internal name — `com.carnetmmm.app` |
| **Keystore** | The signing key that proves updates come from you |
| **OTP** | The 6-digit code emailed when signing in |
| **Production** | The public version everyone can download |
| **Internal testing** | A private version only your chosen testers can install |
| **Play App Signing** | Google securely storing a backup of your signing key |

---

## 11. Important things to remember

- The **$25 fee is one time**, not yearly.
- The **package name can never change** once published. Changing it means a new
  listing with no users, ratings or reviews.
- The **signing key must never be lost.** Without it the app can never be
  updated. Your developer holds it — make sure it is backed up somewhere the
  business controls, not only on one laptop.
- **Answer every form honestly.** Google checks the app against what you declare.
- **Keep the privacy policy page online.** If it goes offline after approval,
  Google can remove the app.
