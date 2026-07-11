# Flutter App Changelog — 2026-07-04

Carnet mobile app (`huseni_hub`). Flutter + Riverpod + Dio + go_router.

Theme of this round: **remove leftover static/demo data, fix the broken
add-to-cart flow, fix the sign-in sheet and header, and add FCM push**.

All changes pass `flutter analyze` with **no new errors** (only pre-existing
info-level lints remain).

---

## 1. Add to Cart — was completely non-functional, now works everywhere

**Problem:** Nothing actually added items to the cart. `addItem` /
`addGuestItem` / `GuestCartItem(...)` were never called from any screen:
- Product detail **"Add to Cart"** opened a sheet whose button just popped.
- Product detail **"Buy Now"** jumped to address select without adding anything.
- **Home** quick-add only showed a "added to cart" snackbar (a lie).
- **Product listing** cards had no add handler at all.
- The Add-to-Cart sheet showed a **hardcoded** `A4 / A5 / A6` size selector and
  `qty = 2`, unrelated to the real product.

**Fix:**
- Added a single entry point `CartNotifier.addProduct(Product, {variantId,
  variantLabel, unitPrice, qty})` (`cart_provider.dart`) that routes to the
  server cart when signed in or the local Hive guest cart otherwise.
- Rewrote `add_to_cart_sheet.dart` as a `ConsumerStatefulWidget`: removed the
  fake size selector, shows the real product image + (optional) selected
  variant, a stock-clamped quantity stepper, a loading state, error snackbar,
  and calls `addProduct`.
- Product detail: "Add to Cart" now passes the **actually selected variant**
  (resolved to its real `variantId`/price) and quantity into the sheet;
  "Buy Now" adds then navigates to the cart.
- Home + product listing quick-add buttons now call `addProduct` and surface
  real success/error.

**Files:** `features/cart/presentation/providers/cart_provider.dart`,
`features/products/presentation/widgets/add_to_cart_sheet.dart`,
`features/products/presentation/screens/product_detail_screen.dart`,
`features/products/presentation/screens/product_listing_screen.dart`,
`features/home/presentation/screens/home_screen.dart`.

---

## 2. Product sort enum crash

**File:** backend (see backend changelog). The app already sent `popular`; the
backend now accepts it. The `_sortOptions` map in `product_listing_screen.dart`
is unchanged and now works end-to-end.

---

## 3. Removed "Godhra" location chip from the home header

**File:** `features/home/presentation/screens/home_screen.dart`

Removed the location pill (`📍 Godhra ⌄`) next to the Carnet wordmark. The app
is single-location, so the picker was misleading. Icons remain right-aligned.

---

## 4. Sign-in bottom sheet — duplicate title + input polish

**File:** `features/auth/presentation/widgets/auth_intercept_sheet.dart`

**Problem:** The sheet rendered **"Sign in to continue" twice** — once as the
optional `heading` (passed by the home caller) and again as the hardcoded step
title.

**Fix:** The `heading` is now used **as** the title (`heading ?? 'Sign in to
continue'`); the redundant secondary line was removed. Other callers ("Sign in
to checkout", "Sign in to view your profile") now render as a single clean
title. Also added `textInputAction: done` + telephone autofill hint to the
phone field.

---

## 5. Removed static / demo data → bound to the real API

The app's `CLAUDE.md` history described it as "presentation-layer only with
in-memory demo data". Leftover static content was replaced with live backend
data (all these repos/providers already existed — the screens just weren't using
them):

| Screen | Was | Now |
|---|---|---|
| Home "Shop by Category" rail | 8 hardcoded categories, all navigating to one dead `/sub-category` route | `categoriesListProvider` (live `/categories`), each opens its real category listing |
| Product detail "Customer Reviews" | 2 hardcoded reviews + fake 4.2/124 summary | `productReviewsProvider` (live `/products/:id/reviews`) with real summary, breakdown, verified-buyer flag, empty/loading/error states |
| Offers "Active Coupons" | 4 hardcoded coupon cards, dead "Apply" | `availableCouponsProvider` (live `/coupons/available`); "Apply" applies the coupon to the cart and opens the cart |
| Search: Recent / Trending / Popular categories | hardcoded lists; search box didn't even pass the query | `/search/recent` (auth), `/search/trending`, live categories; the search box now passes `?q=` so results actually search |
| `DemoProducts` static catalogue (`core/models/product.dart`) | 8 hardcoded products (dead code) | **Deleted** |

New file: `features/home/data/search_repository.dart` (+ `trendingSearchesProvider`,
`recentSearchesProvider`).

---

## 6. Push notifications (FCM) — app side

**New:** `core/notifications/push_service.dart`, wired in `app.dart`.

- Initialises Firebase + FCM **defensively**: if the Firebase config files are
  not present yet, init is caught and push is simply disabled — **the app still
  runs and the in-app notification bell still works** (it polls
  `GET /notifications`).
- On sign-in, registers the device token via `POST /v1/users/me/push-tokens`;
  on sign-out, removes it (`DELETE …/push-tokens/:token`). Refreshes on token
  rotation.
- Foreground / tapped push refreshes the in-app notifications feed.

⚠️ **OS-level push requires a one-time Firebase project setup** (google-services.json
etc.) — this is the owner's Google account to create. See **`PUSH_SETUP.md`**.
Until then, admin broadcasts still reach users via the in-app bell (the backend
now fans broadcasts into the per-user feed — see backend changelog).

**Dependency note:** added `firebase_core` + `firebase_messaging`; bumped
`share_plus 9 → 12` (it was unused in code) to resolve a `web` package version
conflict. `flutter pub get` succeeds.

---

## Deferred on request

- **Twilio SMS OTP** — unchanged (pending).
- **Shiprocket** — unchanged (pending).

## Known intentionally-static (not data-driven by design)

- Order cancel/return **reason** lists and the Help **FAQ** list — these are
  fixed UI option sets, acceptable to keep local. Can be moved to the backend
  FAQ module later if desired.
- The legacy `/sub-category` screen still has hardcoded tabs, but it is now
  **unreachable** (home routes to the real category listing instead). Left in
  place to avoid touching the router; safe to delete later.
- Offers "Flash Sale" countdown banner is decorative chrome, not backed by data.

---

## How to verify

```
flutter pub get
flutter analyze          # no errors (info-level lints only)
flutter run --dart-define=BASE_URL=https://carnet-mmm-backend-production.up.railway.app
```
Then: browse a category (no enum crash) → add to cart from a card and from the
detail sheet → open cart (item present) → open a product's reviews (live) →
Offers (live coupons) → Search (type + submit → real results; recent/trending
chips) → Notifications bell shows admin broadcasts.
