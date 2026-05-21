# Huseni Hub — Software Requirements Specification (SRS)
**Version:** 1.0.0 | **Date:** May 2026  
**Business:** Huseni Stationery & Paper Mart, Pinjarwad M.G. Road, Limdi Falia Nichawas Bazar, Godhra – 389001  
**App Name:** Huseni Hub  
**Platform:** Flutter (iOS + Android) + Web Admin Panel  
**Tagline:** *"Your Stationery, Delivered Smart."*

---

## Table of Contents

1. Project Overview
2. Stakeholders & Roles
3. System Architecture
4. Tech Stack
5. App Navigation Flow
6. Screen Inventory — Customer App (42 Screens)
7. Screen Inventory — Admin Panel (16 Screens)
8. Functional Requirements
9. Non-Functional Requirements
10. Third-Party Integrations
11. Database Schema Overview
12. Design System Specification
13. Security Requirements
14. Testing Requirements
15. Deployment & CI/CD
16. Appendices

---

## 1. Project Overview

### 1.1 Business Description

Huseni Stationery & Paper Mart is an established stationery and paper products retail store located in Godhra, Gujarat (Panchmahal district). Rated 3.9/5 on JustDial with 13 verified ratings, the store is operated by Murtuza Valikarimwala and carries a comprehensive range of school stationery, office supplies, paper products, art materials, printing accessories, stickers, and bulk stationery items.

Address: Pinjarwad M.G. Road, Near M.A. Art, Limdi Falia Nichawas Bazar, Godhra – 389001

### 1.2 Product Vision

**Huseni Hub** is a production-grade Flutter e-commerce application that digitalises Huseni Stationery's retail operations. Customers can browse a full product catalogue, place orders, pay via multiple methods, and receive doorstep delivery. The platform targets students, offices, schools, and bulk buyers across Godhra and Panchmahal.

### 1.3 Business Goals

- Extend customer reach beyond the physical store to entire Panchmahal district and pan-Gujarat
- Enable 24/7 ordering for repeat customers — especially bulk institutional buyers
- Build digital customer loyalty through order history, offers, and personalised notifications
- Automate delivery tracking and reduce manual operational effort
- Generate actionable business reports: revenue, inventory, customer lifetime value

---

## 2. Stakeholders & Roles

| Role | Permissions |
|---|---|
| Super Admin | Full access: products, orders, payments, reports, users, settings, notifications |
| Admin | Manage products, orders, categories, customers. No access to payment keys or settings |
| Delivery Agent | View assigned orders, update delivery status only |
| Customer | Browse, wishlist, cart, checkout, track orders, manage profile |
| Guest | Browse catalogue only; must log in at checkout |

---

## 3. System Architecture

```
┌──────────────────────────────────────────────────────────────────────┐
│                         HUSENI HUB PLATFORM                          │
├─────────────────────┬──────────────────────┬─────────────────────────┤
│  Flutter Mobile App │  React/Next.js Admin │  Node.js REST API       │
│  (Customer — iOS    │  Web Panel           │  (Backend)              │
│  & Android)         │                      │                         │
├─────────────────────┴──────────────────────┴─────────────────────────┤
│                        Cloud Infrastructure                           │
│  Firebase Auth   │  Firestore + PostgreSQL  │  Firebase Storage       │
│  Firebase FCM    │  Firebase Analytics      │  Firebase Crashlytics   │
├──────────────────────────────────────────────────────────────────────┤
│                        Third-Party Services                           │
│  Twilio Verify (OTP) │  Razorpay (Payments) │  Shiprocket (Delivery)  │
│  Google Maps API     │  Google Fonts (CDN)  │  Sentry (Error Monitor) │
└──────────────────────────────────────────────────────────────────────┘
```

### Architecture Pattern

- **Mobile:** Flutter + Clean Architecture (feature-first folder structure)
- **State Management:** Riverpod 2.x (AsyncNotifier pattern)
- **Navigation:** GoRouter with typed routes
- **Backend:** Node.js + Express REST API + Firebase Functions for webhooks
- **Realtime:** Firebase Firestore listeners for order status updates

---

## 4. Tech Stack

### Mobile App (Customer)

| Layer | Technology |
|---|---|
| Framework | Flutter 3.x (Dart) |
| State Management | Riverpod 2.x |
| Navigation | GoRouter |
| HTTP Client | Dio with interceptor + retry logic |
| Local Storage | Hive 2.x (cart, session, wishlist offline) |
| Push Notifications | Firebase Cloud Messaging (FCM) |
| Image Handling | cached_network_image + flutter_image_cropper |
| Payments | razorpay_flutter (official SDK) |
| Maps / Address | google_maps_flutter + places autocomplete |
| Animation | Lottie (order confirmation), flutter_animate |
| PDF | pdf + printing (invoice download) |
| Analytics | Firebase Analytics |
| Crash Reporting | Firebase Crashlytics |
| Fonts | google_fonts (Poppins — always loaded) |

### Authentication

| Service | Purpose |
|---|---|
| Twilio Verify API | OTP via SMS (Indian +91 numbers) |
| Firebase Auth | Token-based session management |
| JWT | API route authentication |

### Payments

| Gateway | Method |
|---|---|
| Razorpay | UPI, Net Banking, Credit/Debit Cards, Wallets |
| Cash on Delivery | Manual flow with confirmation screen |

### Shipping

| Service | Purpose |
|---|---|
| Shiprocket API | Order creation, AWB generation, live tracking, delivery webhooks |

### Admin Panel

| Layer | Technology |
|---|---|
| Framework | Next.js 14 (React 18) |
| UI Library | shadcn/ui + Tailwind CSS |
| Charts | Recharts |
| State | React Query + Zustand |
| Auth | Firebase Admin SDK + RBAC middleware |
| Export | SheetJS (Excel), jsPDF (invoice) |

---

## 5. App Navigation Flow

```
App Launch
    │
    ▼
[S01] Splash Screen (2.5s)
    │
    ├── First Time User
    │       ▼
    │   [S02–S04] Onboarding (3 slides)
    │       ▼
    │   [S05] Phone Number Entry
    │       ▼
    │   [S06] OTP Verification
    │       ▼
    │   [S07] Profile Setup (first login only)
    │       ▼
    │   [S08] Home Screen ◄────────────────────────┐
    │                                               │
    └── Returning User (valid session)              │
            ▼                                       │
        [S08] Home Screen                           │
                                                    │
Home Screen — Bottom Navigation:                    │
  [Home] [Categories] [Cart] [Orders] [Profile]     │
                                                    │
├── Search → [S09] → [S10] → [S16] Product Detail  │
├── Banner/Category tap → [S12] → [S13] → [S15]    │
├── Product tap → [S16] Product Detail              │
│       ├── [S18] Add to Cart Modal                 │
│       └── [S17] Image Gallery                     │
├── [S20] Cart → [S21] Coupon → [S22] Address       │
│       → [S24] Payment → [S25] Razorpay / COD      │
│       → [S26/S27] Order Confirmation              │
│       → [S30] Order Tracking                      │
├── [S28] My Orders → [S29] Order Detail            │
│       → [S30] Tracking | [S31] Return             │
└── [S33] Profile → Edit | Addresses | Wishlist     │
        → Help | About | Bulk Inquiry               │
        → Logout → [S05] Phone Entry ───────────────┘
```

---

## 6. Screen Inventory — Customer App (42 Screens)

### AUTHENTICATION (Screens S01–S07)

**S01 — Splash Screen**
Huseni Hub wordmark centred on deep navy (#1C2951) background. Animated gold stationery icon loads. Progress bar or pulsing dot animation. Auto-navigates after 2.5s based on auth state check.

**S02 — Onboarding Screen 1**
Headline: "Premium Stationery for Every Need". High-quality product flat-lay illustration (pens, notebooks, rulers on clean desk). Page dots, Skip (top right), Next button (gold CTA).

**S03 — Onboarding Screen 2**
Headline: "Fast Delivery Across Godhra & Panchmahal". Illustration: delivery scooter with Huseni Hub branded box on Gujarat map backdrop. Back/Next navigation.

**S04 — Onboarding Screen 3**
Headline: "Pay Your Way — UPI, Cards, or COD". Illustration: phone with payment icons. "Get Started" gold button full-width at bottom.

**S05 — Phone Number Entry Screen**
Header: "Enter Your Phone Number". Subtitle: "We'll send a 6-digit OTP to verify your identity." Indian flag + +91 prefix chip. 10-digit numeric input with auto-format. "Send OTP" gold CTA button. Terms & Privacy links below.

**S06 — OTP Verification Screen**
Header: "Verify Your Number". Subtitle: "OTP sent to +91 XXXXXX1234" with edit pencil icon. 6-box OTP input row (auto-focus, auto-advance). 60s countdown timer with "Resend OTP" link. Success triggers tick animation and navigation. Error shows "Incorrect OTP. X attempts left."

**S07 — Profile Setup Screen**
Header: "Let's Set Up Your Profile". Avatar placeholder with camera icon. Full name (required), Email (optional), Delivery pincode (for localised experience). "Save & Continue" gold CTA. "Skip for now" text link below.

---

### HOME & DISCOVERY (Screens S08–S14)

**S08 — Home Screen**
Top bar: Huseni Hub logo (left), location pin chip with city name (centre-left), notification bell (right), cart icon with badge (right). Hero banner carousel (auto-scrolling, 3–5 banners, aspect 16:7, rounded 16dp corners, dot indicators). "Shop by Category" horizontal scroll of 8 icon-label category chips. "Best Sellers" section: horizontal scroll of ProductCards. "New Arrivals" section: horizontal ProductCard scroll. "Bulk Order Zone" banner card with CTA. "Special Offers" grid (2-column). Bottom nav bar: Home (selected) | Categories | Cart | Orders | Profile.

**S09 — Search Screen**
Full-screen modal. Back arrow top-left. Search input auto-focused with magnifier icon and clear X. "Recent Searches" chip list with delete-all option. "Trending Now" horizontal chip scroll. "Browse Categories" 4-col icon grid. Keyboard always visible on entry.

**S10 — Search Results Screen**
Header: "Results for 'geometry box'" with count chip. Sort dropdown (Relevance / Price Low–High / Price High–Low / Rating / Newest). Filter icon button (opens S11). Grid/List view toggle. Product grid (2 columns). Pagination or infinite scroll. Empty state if no results.

**S11 — Filter Bottom Sheet (Modal)**
Handle bar at top. "Filters" title + "Reset All" text button. Sections: Category (multi-select chips), Price Range (dual-thumb slider ₹0–₹5000), Brand (checkbox list), Rating (5/4/3+ star chips), In Stock only (toggle switch). Sticky bottom: "Show X Results" gold button.

**S12 — Categories Screen**
App bar: "Categories". 8-category full grid (2-column). Each card: full-bleed illustrated category image, gradient overlay, category name in Poppins SemiBold white. Tapping navigates to S13.

**S13 — Sub-Category & Product Screen**
App bar: category name. Horizontal scrollable subcategory tab chips below app bar (e.g., Notebooks | Pens | Pencils). Product grid below tabs. Filter + sort available. Infinite scroll.

**S14 — Notifications Screen**
App bar: "Notifications" + "Mark All Read" text button. Chronological list: icon by type (order=box, offer=tag, system=bell), title, body snippet, time-ago label. Unread items have left gold accent border. Empty state illustration if no notifications.

---

### PRODUCT SCREENS (Screens S15–S19)

**S15 — Product Listing Screen**
App bar: breadcrumb (Category > Subcategory), filter/sort icons top-right. Toggle: Grid (2-col) / List view. Grid ProductCard: image, brand chip, name, MRP+sale price, rating stars, "Add" button. List ProductCard: 80dp image left, text right, wider detail. Infinite scroll with shimmer loading skeleton.

**S16 — Product Detail Screen**
SliverAppBar with back arrow and transparent-to-solid transition. Full-width image swipe gallery (dots indicator). Content: brand label, product name (Poppins SemiBold 20sp), SKU, rating row (stars + "X reviews" link). Price row: sale price large, MRP strikethrough, discount % chip. Variant selector (if applicable): labelled chips for size/type/colour. Quantity stepper (+/−) with stock validation. Description tab / Specifications tab toggle. "Add to Cart" + "Buy Now" sticky bottom bar (two columns). Related Products horizontal scroll. Reviews section with star breakdown bar chart + review cards.

**S17 — Product Image Gallery Screen**
Full-screen dark overlay. Swipe-enabled PageView. Pinch-to-zoom. Image count "2/5" top-right. Share icon. Back arrow to return to S16.

**S18 — Add to Cart Bottom Sheet (Modal)**
Drag handle. Product thumbnail + name at top. Variant re-selection (if needed). Quantity stepper. Price total (updates live). "Add to Cart" gold button. "Continue Shopping" secondary button.

**S19 — Write a Review Screen**
App bar: "Write a Review". Product info row at top. Star rating large tappable (1–5). "Tap to rate" label. Review text input (min 20 chars). Photo upload row (up to 4 images). "Submit Review" CTA. Validation feedback inline.

---

### CART & CHECKOUT (Screens S20–S27)

**S20 — Cart Screen**
App bar: "My Cart" + item count badge. CartItem rows: image (64dp), product name, variant, quantity stepper, item price, swipe-left to remove, "Move to Wishlist" swipe action. Price Summary card: subtotal, delivery charge, coupon discount, grand total in Poppins SemiBold. "Apply Coupon" row (navigates to S21). "Proceed to Checkout" gold CTA. Empty state: illustration + "Your cart is empty" + "Browse Products" CTA.

**S21 — Apply Coupon Screen**
App bar: "Apply Coupon". Coupon code text input + "Apply" button. "Available for You" section: coupon cards with code (bold), offer description, expiry date, copy icon. Tapping coupon auto-fills and validates. Applied state shows green tick + savings amount.

**S22 — Checkout — Select Address Screen**
App bar: "Delivery Address". Saved addresses list with radio buttons. Each address card: name, full address, pincode, phone, "Edit" link. Delivery estimate chip per address (e.g., "Delivers by Tomorrow"). "Add New Address" outlined button. "Deliver Here" gold CTA at bottom.

**S23 — Add / Edit Address Screen**
App bar: "Add Address" / "Edit Address". Fields: Full Name, Mobile Number (10-digit), Pincode (auto-fetches city+state), Address Line 1, Address Line 2, Landmark (optional). Address Type chips: Home | Office | Other. "Save Address" gold CTA.

**S24 — Checkout — Payment Screen**
App bar: "Payment". Address summary card at top (editable via pencil icon). Order Summary accordion: items, subtotal, delivery, coupon, total. Payment Method section: Razorpay tile (UPI/Cards/NetBanking/Wallets — opens SDK on select), COD tile (shows eligibility or restriction). Razorpay tile has official logo. COD tile shows expected delivery. "Place Order — ₹XXX" gold CTA.

**S25 — Payment Processing Screen**
Razorpay native SDK overlay handles this. App shows subtle loading screen behind SDK with "Completing your payment securely..." and lock icon while awaiting callback. Never navigates away manually.

**S26 — Order Confirmation Screen**
Full-screen. Lottie success animation (checkmark burst). "Order Placed!" headline. Order ID chip: HH-XXXXXX. Estimated delivery date row. Delivery address summary. CTA row: "Track Order" (primary gold) + "Continue Shopping" (outlined). Share order text button.

**S27 — COD Confirmation Screen**
Headline: "Confirm Cash on Delivery Order". Order summary card. COD checklist: "Keep ₹XXX ready at delivery", "Our agent will collect cash on arrival". Checkbox: "I agree to pay ₹XXX on delivery". "Confirm Order" gold CTA. Cancel text button.

---

### ORDER MANAGEMENT (Screens S28–S32)

**S28 — My Orders Screen**
App bar: "My Orders". Tabs: All | Active | Delivered | Cancelled | Returns. Order card: product image collage (up to 3 images), order ID, date, status chip (colour-coded), item count, total. "Track" or "View" CTA per card. Empty state per tab.

**S29 — Order Detail Screen**
App bar: "Order #HH-XXXXXX". Status timeline stepper (Placed > Confirmed > Packed > Dispatched > Out for Delivery > Delivered). Items list with images, names, quantities, prices. Delivery address card. Payment method + amount breakdown card. Shiprocket tracking row with AWB + "Track Shipment" link. Action buttons: "Cancel Order" (if eligible, pre-dispatch), "Return / Exchange" (if delivered, within 7 days), "Download Invoice" (PDF).

**S30 — Order Tracking Screen**
App bar: "Track Shipment". Visual animated progress stepper showing current status highlighted in gold. Each stage: icon, label, timestamp. Delivery agent row (name, contact icon) when out for delivery. Estimated delivery date chip at top. "Call Store" floating button.

**S31 — Return / Exchange Request Screen**
App bar: "Request Return". Select items to return (checkbox list with images). Return reason dropdown (wrong item, damaged, not as described, other). Additional notes text input. Upload photos row (up to 4). Return policy note card. "Submit Request" CTA.

**S32 — Cancel Order Modal**
Bottom sheet. "Cancel Order?" title. Order summary row. Cancellation reason dropdown (changed mind, ordered by mistake, delivery time too long, other). "Confirm Cancellation" destructive button. "Keep Order" secondary button.

---

### PROFILE & ACCOUNT (Screens S33–S39)

**S33 — Profile Screen**
Avatar (initials circle or uploaded photo) + name + phone number. Edit profile link. Menu list: My Orders (with active count badge), Wishlist (item count badge), Saved Addresses, My Coupons, Bulk Order Inquiry, Help & Support, About Huseni Hub, Rate the App, Share App. Version number at footer. Logout button (text link, destructive red).

**S34 — Edit Profile Screen**
App bar: "Edit Profile". Avatar with edit overlay (tap to change: camera / gallery). Name input, email input, date of birth (optional). "Save Changes" gold CTA.

**S35 — Manage Addresses Screen**
App bar: "My Addresses". Address cards with Edit / Delete icon buttons. Default address indicated by filled star + "Default" chip. "Add New Address" outlined card with + icon.

**S36 — Wishlist Screen**
App bar: "Wishlist". Product grid. Each card: image, name, price, "Add to Cart" button. Remove icon (X) top-right of each card. "Add All to Cart" header button. Empty state with "Start adding products you love" CTA.

**S37 — Help & Support Screen**
App bar: "Help & Support". Quick actions row: WhatsApp Chat icon, Call icon, Email icon. FAQ accordion: 8–10 common questions with expandable answers. "Raise a Ticket" form: subject, description, order ID (optional), submit.

**S38 — About Huseni Hub Screen**
App bar: "About". Store info card: Huseni Stationery & Paper Mart, address, phone, opening hours (Mon–Sat 10am–9pm). "Get Directions" button (Google Maps link). App version, terms of service link, privacy policy link, licenses link.

**S39 — Bulk Order Inquiry Screen**
App bar: "Bulk / Institutional Order". Header: "Schools, Offices & Businesses — Order in Bulk". Form: Your Name, Company/School Name, Products Needed (textarea), Estimated Quantity, Required by Date, Contact Number. "Submit Inquiry" gold CTA. Confirmation state shows "We'll contact you within 24 hours."

---

### UTILITY & EDGE CASES (Screens S40–S42)

**S40 — Offers & Deals Screen**
App bar: "Offers". Full-width promo banners carousel. "Active Coupons" section with coupon cards. "Combo Deals" product grid. "Flash Sale" countdown timer section (if active).

**S41 — No Internet Screen**
Full-screen. Wifi-off illustration. Headline: "You're Offline". Subtitle: "Check your internet connection and try again." "Retry" gold button. Shows cached content if available.

**S42 — Generic Error Screen**
Full-screen. Error illustration. Headline: "Something Went Wrong". Subtitle: "We're on it. Please try again." "Retry" and "Go to Home" buttons.

---

## 7. Screen Inventory — Admin Panel (16 Screens)

**A01 — Admin Login**
Email + password. Optional OTP-based 2FA. Role-based redirect post-login.

**A02 — Dashboard**
KPI cards (Today's Orders, Revenue, Pending, Low Stock). Revenue line chart (7/30/90 day toggle). Orders by category bar chart. Recent orders data table. Quick actions panel.

**A03 — Order Management**
Filterable data table. Columns: Order ID, Customer, Date, Items, Total, Payment, Status, Actions. Bulk status update. CSV/Excel export. Search by order ID or customer phone.

**A04 — Order Detail (Admin)**
Full order view with all customer, item, address, payment, and Shiprocket data. Status update dropdown. Assign AWB. Print invoice. Add internal note. Assign delivery agent.

**A05 — Product Management**
Data table with image thumbnail. Add, Edit, Delete, Duplicate, Toggle Active. Bulk CSV import. Search, filter by category, filter by stock status.

**A06 — Add / Edit Product**
Image uploader (drag-drop, up to 8 images, reorderable). Name, description (rich text editor), category, subcategory, brand, SKU, variants (dynamic add/remove), MRP, sale price, stock, tags, SEO slug, active toggle.

**A07 — Category Management**
Two-panel: parent categories list (left) and subcategories list (right, changes on parent select). CRUD for both. Icon upload. Drag-to-reorder.

**A08 — Customer Management**
Customer data table: name, phone, email, order count, total spend, last order, status. View profile (orders history, addresses). Block / Unblock toggle. Export.

**A09 — Delivery & Shipping Management**
Orders list filtered by shipment status. Shiprocket status sync button. Assign AWB manually. Zone-wise view. Delivery agent assignment.

**A10 — Payment & Transaction Reports**
Transaction table: order ID, customer, amount, payment method, Razorpay payment ID, status, date. Filter by date range, method, status. Chart: payment method breakdown pie. Export CSV.

**A11 — Revenue Analytics**
Charts: daily/weekly/monthly revenue line chart. AOV trend. Revenue by category stacked bar. Top 10 products table. Customer cohort retention. Date range picker.

**A12 — Inventory Management**
Product table with current stock level, low-stock threshold (editable inline), last restocked date. Low-stock alert list. Bulk stock update via CSV. Auto-disable out-of-stock toggle.

**A13 — Coupon Management**
Coupon cards/table. Create coupon: code (auto-generate or custom), type (flat ₹ / %), value, minimum order, max discount cap, usage limit, expiry, applicable scope. Edit, Delete, Toggle active.

**A14 — Push Notifications**
Compose form: title, body, image URL, deep link. Target selector: All Users / Segment (by city / last-order-days) / Single User (by phone). Schedule or Send Now. Notification history table with open rate stats.

**A15 — Delivery Charges & Zones**
Zone management: pincode range, zone name, delivery days, charge, free-delivery-above threshold. Add/Edit/Delete zones. Preview delivery charge calculator.

**A16 — Admin Settings**
Store info, GST number, Razorpay live/test keys, Twilio credentials, Shiprocket API key, FCM server key, COD limit (₹), free-delivery threshold, maintenance mode toggle, app version string.

---

## 8. Functional Requirements

### FR-01: Authentication

- System sends OTP via Twilio Verify API (backend-initiated only — never client-direct)
- OTP: 6 digits, expires in 10 minutes
- Resend allowed after 60s cooldown; max 3 resends per session
- Firebase Auth session created on OTP success (token valid 7 days)
- First-time users flow to Profile Setup (S07) before Home
- Returning users with valid token navigate directly to Home (S08)
- Guest mode: full catalogue browse; login gate at checkout initiation

### FR-02: Product Catalogue

- 2-level category hierarchy: Parent Category > Subcategory
- Product supports up to 8 images with reorderable gallery
- Variant support: size (A4/A5/A3), ruling, colour, packs
- Out-of-stock products display "Out of Stock" badge; Add to Cart disabled
- Product search: fuzzy match on name, brand, category, tags, SKU
- Search debounce: 300ms, min 2 characters to trigger

### FR-03: Cart & Wishlist

- Cart persists locally via Hive; syncs to Firestore on login
- Cart allows max 20 unique line items; quantity capped by available stock
- Wishlist syncs to server; accessible across devices on same account
- Merge guest cart with user cart on login (priority: higher quantity wins)

### FR-04: Checkout & Payments

- User must have at least one saved address to reach payment screen
- Razorpay SDK: UPI, credit/debit cards, net banking, wallets, EMI
- COD available for orders up to ₹5,000 (configurable in admin settings)
- Coupon applied at checkout reduces total; one coupon per order
- Razorpay payment success/failure handled via server webhook (HMAC verified)
- Order confirmation SMS (Twilio) + push notification (FCM) sent on payment success
- Invoice PDF auto-generated and stored in Firebase Storage; accessible from Order Detail

### FR-05: Orders & Delivery

- Order ID format: HH-XXXXXX (sequential, padded)
- Status flow: Placed → Confirmed → Packed → Dispatched → Out for Delivery → Delivered
- Customer notified by push + SMS at each status transition
- Shiprocket order created by admin on confirmation; AWB stored in order document
- Customer can cancel up to "Packed" status; no cancellation after dispatch
- Return request window: 7 days post-delivery; refund credited within 5–7 business days

### FR-06: Admin

- Full CRUD for products, categories, coupons via admin panel
- Admin receives FCM + email notification on each new order
- Shiprocket AWB assignment and tracking sync from admin
- Push notifications: broadcast to all, segment, or single user
- Low-stock FCM alert to admin when product stock < configured threshold
- Order and payment reports exportable as .xlsx
- Customer account block/unblock with immediate effect

---

## 9. Non-Functional Requirements

**Performance**
- App cold start: < 3s (including fonts and auth check)
- Product listing load: < 1.5s (with shimmer skeleton while loading)
- Search results: < 1s
- Checkout to confirmation: < 5s (excluding Razorpay gateway time)

**Reliability**
- Backend API uptime SLA: 99.5%
- Graceful offline: cart and wishlist accessible from Hive cache
- API retry logic: exponential backoff, 3 attempts

**Scalability**
- Support 10,000 concurrent users
- Handle 100,000 products, 1,000,000 orders in database

**Accessibility**
- WCAG AA minimum contrast ratio: 4.5:1
- Minimum tap target: 48×48dp
- All images tagged with semantic labels

---

## 10. Third-Party Integrations

### 10.1 Twilio Verify API

- Endpoint: `/v2/Services/{serviceSid}/Verifications` (start) and `/v2/Services/{serviceSid}/VerificationCheck` (check)
- Called exclusively from backend Node.js — never from Flutter directly
- SMS template: "Your Huseni Hub OTP is {code}. Valid 10 minutes. Do not share."
- DLT Sender ID: HUSENI (registered with TRAI)

### 10.2 Razorpay

- Flutter SDK: `razorpay_flutter` package
- Flow: backend creates Razorpay order → returns `order_id` and `key_id` → client opens Razorpay SDK → on success/fail, server webhook updates order status
- Webhook events handled: `payment.captured`, `payment.failed`, `order.paid`
- Signature validation: HMAC-SHA256 on every webhook

### 10.3 Shiprocket

- API integration via backend; credentials stored in environment variables
- Flow: Admin confirms order → backend POSTs to Shiprocket `/v1/external/orders/create/adhoc` → AWB generated → webhooks update order status in Firestore
- Tracking URL embedded in Order Detail and Tracking screens
- Supports all Gujarat pincodes; COD supported on Shiprocket

### 10.4 Firebase Stack

| Service | Use |
|---|---|
| Firebase Auth | Phone number auth + custom token session |
| Cloud Firestore | Products, orders, users, coupons, notifications |
| Firebase Storage | Product images, invoice PDFs, review photos |
| Cloud Messaging (FCM) | Push notifications to customers and admin |
| Firebase Analytics | Screen views, conversion funnel, retention |
| Crashlytics | Crash and ANR reporting for production builds |

### 10.5 Google Maps / Places API

- Address autocomplete in Add/Edit Address screen (S23)
- Pincode-based auto-fill for city and state
- Delivery zone pincode validation against Firestore zone config

---

## 11. Database Schema Overview

### Firestore Collections

**users**
```
userId, name, phone, email, profilePhotoUrl, fcmToken, defaultAddressId,
addresses: [{ id, name, line1, line2, landmark, city, state, pincode, phone, type }],
createdAt, lastActiveAt, isBlocked, totalOrders, totalSpent
```

**products**
```
productId, name, description, brand, sku, categoryId, subcategoryId,
images: [url], variants: [{ label, value, stock, priceOffset }],
mrp, salePrice, stock, rating, reviewCount, tags,
isActive, isFeatured, isBestSeller, isNewArrival,
createdAt, updatedAt
```

**categories**
```
categoryId, name, slug, iconUrl, parentId (null = root), sortOrder, isActive
```

**orders**
```
orderId, userId, items: [{ productId, name, image, variant, qty, unitPrice }],
shippingAddress, paymentMethod, paymentStatus,
razorpayOrderId, razorpayPaymentId, razorpaySignature,
orderStatus, statusHistory: [{ status, timestamp, note }],
shiprocketOrderId, awbCode, trackingUrl,
couponCode, subtotal, deliveryCharge, discount, total,
invoiceUrl, deliveryAgentId, cancelReason,
createdAt, updatedAt
```

**coupons**
```
couponId, code, discountType (flat|percent), discountValue,
minOrderValue, maxDiscount, usageLimit, usedCount,
expiryDate, isActive, applicableCategories, applicableProducts
```

**reviews**
```
reviewId, productId, userId, orderId, rating (1–5), comment,
imageUrls, isVerifiedPurchase, createdAt, isApproved
```

**notifications**
```
notificationId, userId (null = broadcast), title, body, type,
deepLink, imageUrl, createdAt, readBy: [userId]
```

**bulkInquiries**
```
inquiryId, name, company, products, quantity, deliveryDate,
phone, status (new|contacted|completed), adminNote, createdAt
```

---

## 12. Design System Specification

### 12.1 Typography — Google Poppins (Exclusive)

Poppins is the only font used throughout the entire application. No italic variants are used anywhere. All weights come from Google Fonts CDN.

| Token | Weight | Size (sp) | Use Case |
|---|---|---|---|
| display-xl | SemiBold 600 | 28 | Onboarding headlines, splash |
| display-lg | SemiBold 600 | 24 | Screen titles (app bars) |
| display-md | SemiBold 600 | 20 | Product names, section headers |
| title-lg | Medium 500 | 18 | Card titles, modal headers |
| title-md | Medium 500 | 16 | List item primary text |
| body-lg | Regular 400 | 15 | Descriptions, body copy |
| body-md | Regular 400 | 14 | Secondary labels, captions |
| body-sm | Regular 400 | 12 | Helper text, timestamps |
| label-lg | SemiBold 600 | 14 | Button labels, CTAs |
| label-md | Medium 500 | 12 | Chips, badges, tags |

Rules:
- No italic — never
- No system fonts in any UI element
- Line height: body × 1.5; headings × 1.3
- No letter-spacing except `label-md` in CAPS-only contexts (+0.5sp)

### 12.2 Color Palette

| Token | Hex | Usage |
|---|---|---|
| primary | #1C2951 | Deep navy — brand primary, app bars, nav |
| primary-light | #2D4070 | Hover, secondary active states |
| primary-surface | #EBF0FF | Light navy tint backgrounds |
| accent | #E8A020 | Gold — all CTA buttons, highlights, active states |
| accent-light | #FFF3D6 | Accent chip backgrounds, promo cards |
| accent-dark | #C47E10 | Pressed state for gold buttons |
| surface | #FFFFFF | Cards, modals, bottom sheets |
| background | #F5F3EF | App-level background (warm off-white) |
| surface-variant | #EEEDF0 | Input fields, dividers, skeleton base |
| text-primary | #1A1A2E | Headings, primary body text |
| text-secondary | #4F5369 | Subtitles, descriptions |
| text-tertiary | #9298A8 | Placeholders, hints, captions |
| text-on-primary | #FFFFFF | Text on navy backgrounds |
| text-on-accent | #1A1A2E | Text on gold buttons |
| success | #2D9B4E | Delivered badge, in-stock, success state |
| success-surface | #E8F5EE | Success card backgrounds |
| warning | #F59E0B | Low stock, pending status |
| warning-surface | #FFF8E6 | Warning card backgrounds |
| error | #E63946 | Error, cancelled, out-of-stock |
| error-surface | #FDECEE | Error card backgrounds |
| divider | #E8E9ED | Borders, separators, rule lines |
| overlay | rgba(0,0,0,0.50) | Modal/sheet background overlay |
| shimmer-base | #ECEDF0 | Skeleton loading base |
| shimmer-highlight | #F5F5F6 | Skeleton loading highlight |

### 12.3 Spacing Scale (8dp base grid)

4 · 8 · 12 · 16 · 20 · 24 · 32 · 40 · 48 · 64 · 80 · 96

Standard page horizontal padding: 16dp
Card internal padding: 12dp
Section vertical spacing: 24dp
Component gap: 8–12dp

### 12.4 Border Radius Scale

| Component | Radius |
|---|---|
| Product card | 16dp |
| Large button (CTA) | 12dp |
| Small / icon button | 8dp |
| Input field | 10dp |
| Bottom sheet (top corners) | 24dp |
| Modal / dialog | 20dp |
| Chip / pill | 100dp |
| Product image | 12dp |
| Avatar | 100dp (circle) |
| Category icon card | 14dp |
| Banner carousel | 16dp |
| Badge / notification dot | 100dp |

### 12.5 Elevation

| Level | CSS-equivalent Shadow |
|---|---|
| Level 0 (flat) | none |
| Level 1 (cards) | 0 2px 8px rgba(0,0,0,0.08) |
| Level 2 (FAB, dropdowns) | 0 4px 16px rgba(0,0,0,0.12) |
| Level 3 (modals, sheets) | 0 8px 32px rgba(0,0,0,0.18) |

### 12.6 Component Standards

**Primary CTA Button**
- Background: `accent` (#E8A020); pressed: `accent-dark`
- Label: Poppins SemiBold 14sp, `text-on-accent` (#1A1A2E)
- Height: 52dp; full-width; radius: 12dp
- Icon: optional leading icon, 20dp, same colour as label

**Secondary Button**
- Background: transparent; border: 1.5dp `primary`
- Label: Poppins Medium 14sp, `primary`
- Height: 52dp; full-width; radius: 12dp

**Ghost / Text Button**
- No background, no border
- Label: Poppins Medium 14sp, `text-secondary`

**Icon Button**
- Background: `surface-variant`; radius: 10dp; size: 40×40dp
- Icon: 20dp, `text-secondary`

**Product Card**
- White card, radius 16dp, Level 1 shadow
- Image: 160dp height, full width, radius 12dp top only
- Discount badge: top-left, `accent` pill chip, SemiBold 11sp
- Wishlist heart: top-right, 32dp icon button; filled gold = active
- Brand label: `text-tertiary` 11sp; Product name: `text-primary` 13sp Medium
- Price row: sale price `text-primary` SemiBold; MRP `text-tertiary` 12sp strikethrough
- "Add" button: compact, `primary` filled, 28dp height

**Input Field**
- Background: `surface-variant`; radius: 10dp; padding: 14dp horizontal
- Label: Poppins Medium 12sp `text-secondary` (floating)
- Value: Poppins Regular 14sp `text-primary`
- Error state: `error` border + helper text
- Focus state: `primary` border 2dp

**Status Chip**
- Placed: `primary-surface` bg, `primary` text
- Confirmed: `warning-surface` bg, `warning` text
- Packed: `accent-light` bg, `accent-dark` text
- Dispatched: `primary-light` bg, white text
- Out for Delivery: #FFF0E6 bg, #E8650A text
- Delivered: `success-surface` bg, `success` text
- Cancelled: `error-surface` bg, `error` text

**Bottom Navigation Bar**
- Background: `surface`; top border: 1dp `divider`
- Active icon + label: `accent` (#E8A020), Poppins SemiBold 10sp
- Inactive icon + label: `text-tertiary`, Poppins Regular 10sp
- Cart icon shows red badge with count

---

## 13. Security Requirements

- All API traffic over HTTPS (TLS 1.3 minimum)
- JWT access token: 7-day expiry with refresh token mechanism
- Twilio OTP: backend-only API calls; keys never exposed to client
- Razorpay webhook: HMAC-SHA256 signature verified on every event
- Firebase Security Rules: Firestore write restricted by auth role; users can only read/write own documents
- Admin panel: RBAC — delivery agents blocked from financial and settings routes
- API rate limiting: 100 req/min per IP (nginx or middleware)
- OTP brute-force protection: max 5 attempts → 15-minute lockout
- Image uploads: type validation (JPEG/PNG/WEBP only), 5MB max per image
- All API keys and secrets stored in environment variables; never committed to source control
- DPDP Act (India 2023) compliance: explicit consent on sign-up, data deletion on user request

---

## 14. Testing Requirements

### Unit Tests (Dart / Jest)

- All cart calculation logic (price, discount, delivery charge)
- Coupon validation (expiry, min order, usage limit)
- Price formatting utilities
- Riverpod providers with mocked repositories
- Node.js API route handlers with mocked Firestore

### Widget Tests (Flutter)

- ProductCard rendering with all states (in-stock, out-of-stock, sale, new)
- CartItem component (quantity update, swipe actions)
- AddressCard, OTP input box, FilterBottomSheet
- Form validation: phone, address, coupon code

### Integration / E2E Tests (Patrol / Flutter Driver)

- Complete auth flow: phone entry → OTP → home
- Cart flow: add product → update quantity → apply coupon → checkout
- Payment flow: Razorpay mock success → order confirmation
- Order cancellation flow
- Push notification deep-link navigation

### Manual QA Checklist (Pre-Release)

- OTP received on real Indian SIM via Twilio
- Razorpay payment success (UPI sandbox)
- Razorpay payment failure and retry
- COD order placement and admin notification
- Shiprocket order creation and AWB retrieval
- Push notification foreground and background behaviour
- Deep link from notification to correct screen
- Offline mode: cart persists, graceful error screens shown
- Low-stock badge auto-shows when stock ≤ threshold

---

## 15. Deployment & CI/CD

### Mobile App

- Android: GitHub Actions → build APK → upload to Play Console internal track → promote to production
- iOS: Codemagic → build IPA → upload to TestFlight → App Store Connect submission
- Environment configs: `.env.dev`, `.env.staging`, `.env.prod` (never committed)
- App signing: release keystores stored in CI secrets

### Backend API

- Platform: Railway or Render (Node.js)
- Auto-deploy: GitHub main branch push triggers deploy
- Environment: dev / staging / prod with separate Firebase projects
- Firebase Functions: webhook handlers for Razorpay and Shiprocket

### Admin Panel

- Platform: Vercel (Next.js auto-deploy)
- CI: Vercel GitHub integration — preview deploy on PR, production on main merge
- Environment variables managed in Vercel dashboard

### Database Backups

- Firestore: daily automated export to Cloud Storage bucket
- PostgreSQL (reporting DB): pg_dump daily, 30-day retention

---

## Appendix A: Product Category Seed Data

| # | Parent Category | Subcategories |
|---|---|---|
| 1 | School Stationery | Notebooks, Pens, Pencils, Rulers, Erasers, Sharpeners, Geometry Boxes |
| 2 | Office Supplies | Files, Folders, Staplers, Paper Clips, Rubber Stamps, Punches, Tape |
| 3 | Paper Products | A4 Copier Paper, Chart Paper, Drawing Paper, Carbon Paper, Tracing Paper |
| 4 | Art & Craft | Sketch Pens, Watercolours, Drawing Books, Craft Paper, Glue, Crayons |
| 5 | Computer Accessories | USB Drives, Printer Cartridges, CD/DVD, Screen Cleaners, Mouse Pads |
| 6 | Books & Diaries | Planners, Journals, Registers, Account Books, Log Books |
| 7 | Gift & Packaging | Gift Wrap, Ribbons, Envelopes, Carry Bags, Tissue Paper |
| 8 | Bulk / Wholesale | Bulk Ream Packs, Institutional Pen Sets, Bulk Notebook Packs |

---

## Appendix B: Delivery Zone Configuration

| Zone | Coverage | Delivery Days | Charge | Free Above |
|---|---|---|---|---|
| Zone A | Godhra City (389001) | Same / Next Day | ₹0 | Always Free |
| Zone B | Panchmahal District | 1–2 Days | ₹40 | ₹499 |
| Zone C | Rest of Gujarat | 2–4 Days | ₹60 | ₹799 |
| Zone D | Pan India | 4–7 Days | ₹80 | ₹999 |

---

## Appendix C: Order Status Colour Map

| Status | Background | Text | Icon |
|---|---|---|---|
| Placed | #EBF0FF | #1C2951 | clock |
| Confirmed | #FFF8E6 | #C47E10 | checkmark |
| Packed | #FFF3D6 | #E8A020 | box |
| Dispatched | #2D4070 | #FFFFFF | truck |
| Out for Delivery | #FFF0E6 | #E8650A | delivery-scooter |
| Delivered | #E8F5EE | #2D9B4E | checkmark-circle |
| Cancelled | #FDECEE | #E63946 | x-circle |
| Return Requested | #F5F0FF | #7B2FBE | return-arrow |

---

*Huseni Hub SRS v1.0.0 — Confidential Business Document*  
*Huseni Stationery & Paper Mart, Godhra, Gujarat*
