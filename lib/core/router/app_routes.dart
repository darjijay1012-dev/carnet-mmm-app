class AppRoutes {
  AppRoutes._();

  // Auth. `login` is email + password; `loginWithCode` signs in with a mailed
  // code instead. `signup` collects name, email, mobile and password, and both
  // it and `loginWithCode` land on `verifyEmail` for the code. "Forgot
  // password" is `forgotPassword` (email) → `resetPassword` (code + new
  // password).
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String loginWithCode = '/login/code';
  static const String signup = '/signup';
  static const String verifyEmail = '/verify-email';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String profileSetup = '/profile-setup';

  // Tabs
  static const String home = '/home';
  static const String categories = '/categories';
  static const String cart = '/cart';
  static const String orders = '/orders';
  static const String profile = '/profile';

  // Home discovery
  static const String search = '/search';
  static const String searchResults = '/search/results';
  static const String notifications = '/notifications';
  static const String subCategory = '/sub-category';

  // Product
  static const String productListing = '/products';
  static const String product = '/product';
  static const String imageGallery = '/product/gallery';
  static const String writeReview = '/product/review';

  // Cart & checkout
  static const String coupon = '/cart/coupon';
  static const String addressSelect = '/checkout/address';
  static const String addAddress = '/checkout/address/new';
  static const String payment = '/checkout/payment';
  static const String processing = '/checkout/processing';
  static const String confirmation = '/checkout/confirmation';
  static const String codConfirm = '/checkout/cod';

  // Orders
  static const String orderDetail = '/order';
  static const String orderTracking = '/order/track';
  static const String returnRequest = '/order/return';

  // Profile sub
  static const String editProfile = '/profile/edit';
  static const String addresses = '/profile/addresses';
  static const String wishlist = '/profile/wishlist';
  static const String help = '/profile/help';

  /// Support tickets. `supportTicket` is also the deep link carried by the
  /// `support_reply` push, so tapping the notification opens that thread.
  static const String tickets = '/support/tickets';
  static String supportTicket(String id) => '/support/tickets/$id';
  static const String about = '/profile/about';
  static const String bulkOrder = '/bulk-order';

  // Utility
  static const String offers = '/offers';
  static const String noInternet = '/no-internet';
  static const String error = '/error';
  static const String updateRequired = '/update-required';
}
