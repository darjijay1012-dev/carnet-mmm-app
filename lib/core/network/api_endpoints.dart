/// Central place for the API base URL and endpoint paths.
///
/// The backend runs on port 4000 behind the `/v1` prefix (see
/// `carnet_backend/.env` → PORT=4000, API_PREFIX=/v1). Override the host at
/// build time with `--dart-define=BASE_URL=https://api.carnet.app`.
class ApiEndpoints {
  ApiEndpoints._();

  /// Host origin only (no trailing slash, no version prefix).
  ///
  /// Default is the hosted **Render** production backend, so release and debug
  /// builds reach the live API out of the box and a build can never ship
  /// pointing at somebody's laptop.
  ///
  /// Override for local development with, e.g.:
  ///   flutter run --dart-define=BASE_URL=http://10.173.120.157:4000 (LAN IP,
  ///       required for a physical device — `10.0.2.2` routes nowhere on a real
  ///       phone and every call times out)
  ///   flutter run --dart-define=BASE_URL=http://10.0.2.2:4000       (emulator)
  ///
  /// A LAN address also has to be listed in
  /// `android/app/src/main/res/xml/network_security_config.xml`, or Android
  /// blocks the cleartext request before it leaves the phone.
  static const String host = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://carnet-mmm-backend.onrender.com',
  );

  static const String apiPrefix = '/v1';

  /// Full base URL. Trailing slash is required so Dio resolves relative paths
  /// (e.g. `auth/send-otp`) under `/v1` instead of replacing it.
  static String get baseUrl => '$host$apiPrefix/';

  // ── Auth (Module 1) ──
  // Email OTP is the only authentication factor. Signup and login share these
  // endpoints and differ only by the `purpose` field in the request body.
  static const String emailRequestOtp = 'auth/email/request-otp';
  static const String emailResendOtp = 'auth/email/resend-otp';
  static const String emailVerifyOtp = 'auth/email/verify-otp';
  static const String refresh = 'auth/refresh';
  static const String logout = 'auth/logout';
  static const String authMe = 'auth/me';

  // ── User profile (Module 2) ──
  static const String usersMe = 'users/me';
  static const String pushTokens = 'users/me/push-tokens';
  static String pushToken(String token) => 'users/me/push-tokens/$token';

  // ── Catalogue (Module 3) ──
  static const String products = 'products';
  static const String productCollections = 'products/collections';
  static String productDetail(String idOrSlug) => 'products/$idOrSlug';
  static const String categories = 'categories';
  static String categoryBySlug(String slug) => 'categories/$slug';

  // ── Home / config (Modules 11 & 16) ──
  static const String homeBanners = 'home/banners';
  static const String appConfig = 'config';

  // ── Addresses (Module 4) ──
  static const String addresses = 'addresses';
  static String addressById(String id) => 'addresses/$id';
  static String addressSetDefault(String id) => 'addresses/$id/set-default';
  static String pincodeServiceability(String pincode) =>
      'addresses/pincode/$pincode/serviceability';
  static const String reverseGeocode = 'addresses/reverse-geocode';

  // ── Cart (Module 5) ──
  static const String cart = 'cart';
  static const String cartItems = 'cart/items';
  static String cartItem(String id) => 'cart/items/$id';
  static const String cartCoupon = 'cart/coupon';
  static const String cartMerge = 'cart/merge';

  // ── Coupons ──
  static const String couponValidate = 'coupons/validate';
  static const String availableCoupons = 'coupons/available';
  static const String offers = 'offers';

  // ── Wishlist ──
  static const String wishlist = 'wishlist';
  static String wishlistItem(String productId) => 'wishlist/$productId';
  static const String wishlistMoveAll = 'wishlist/move-all-to-cart';

  // ── Checkout / Orders (Modules 6, 7) ──
  static const String checkoutQuote = 'checkout/quote';
  static const String orders = 'orders';
  static String orderById(String id) => 'orders/$id';
  static String orderCancel(String id) => 'orders/$id/cancel';
  static String orderReorder(String id) => 'orders/$id/reorder';
  static String orderInvoice(String id) => 'orders/$id/invoice.pdf';
  static String orderTracking(String id) => 'orders/$id/tracking';
  static String orderReturns(String id) => 'orders/$id/returns';
  static String orderReturnDetail(String id, String returnId) =>
      'orders/$id/returns/$returnId';

  // ── Reviews ──
  static String productReviews(String productId) =>
      'products/$productId/reviews';
  static String productReview(String productId, String reviewId) =>
      'products/$productId/reviews/$reviewId';

  // ── Notifications (Module 12) ──
  static const String notifications = 'notifications';
  static String notificationRead(String id) => 'notifications/$id/read';
  static const String notificationsReadAll = 'notifications/mark-all-read';

  // ── Bulk Inquiry ──
  static const String bulkInquiries = 'bulk-inquiries';
  static const String bulkInquiriesMine = 'bulk-inquiries/me';

  // ── Search ──
  static const String search = 'search';
}
