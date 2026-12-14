import 'package:flutter/material.dart';
import '../../features/profile/presentation/screens/ticket_detail_screen.dart';
import '../../features/profile/presentation/screens/tickets_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/email_entry_screen.dart';
import '../../features/auth/presentation/screens/email_otp_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/profile_setup_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/bulk_requests/presentation/screens/bulk_request_detail_screen.dart';
import '../../features/bulk_requests/presentation/screens/bulk_requests_screen.dart';
import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/cart/presentation/screens/coupon_screen.dart';
import '../../features/categories/presentation/screens/categories_screen.dart';
import '../../features/categories/presentation/screens/sub_category_screen.dart';
import '../../features/checkout/presentation/screens/add_address_screen.dart';
import '../../features/checkout/presentation/screens/address_select_screen.dart';
import '../../features/checkout/presentation/screens/cod_confirm_screen.dart';
import '../../features/checkout/presentation/screens/confirmation_screen.dart';
import '../../features/checkout/presentation/screens/payment_screen.dart';
import '../../features/checkout/presentation/screens/processing_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/screens/notifications_screen.dart';
import '../../features/home/presentation/screens/search_results_screen.dart';
import '../../features/home/presentation/screens/search_screen.dart';
import '../../features/orders/presentation/screens/order_detail_screen.dart';
import '../../features/orders/presentation/screens/order_tracking_screen.dart';
import '../../features/orders/presentation/screens/orders_screen.dart';
import '../../features/orders/presentation/screens/return_screen.dart';
import '../../features/products/presentation/screens/product_detail_screen.dart';
import '../../features/products/presentation/screens/product_listing_screen.dart';
import '../../features/products/presentation/screens/write_review_screen.dart';
import '../../features/profile/presentation/screens/about_screen.dart';
import '../../features/profile/presentation/screens/addresses_screen.dart';
import '../../features/profile/presentation/screens/bulk_order_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/help_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/wishlist_screen.dart';
import '../../features/shell/presentation/main_shell.dart';
import '../../features/utility/presentation/screens/no_internet_screen.dart';
import '../../features/utility/presentation/screens/offers_screen.dart';
import '../../features/utility/presentation/screens/update_required_screen.dart';
import '../theme/app_motion.dart';
import 'app_routes.dart';

/// Push transition: the new page glides in from the right while fading up,
/// and the page underneath drifts a little to the left (parallax), so depth
/// reads without a heavy slide.
CustomTransitionPage<T> _fadeSlide<T>(Widget child, GoRouterState state) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondary, child) {
      final enter = CurvedAnimation(
        parent: animation,
        curve: AppMotion.emphasized,
        reverseCurve: Curves.easeInCubic,
      );
      final fade = CurvedAnimation(
        parent: animation,
        curve: const Interval(0, 0.6, curve: Curves.easeOut),
        reverseCurve: const Interval(0.3, 1, curve: Curves.easeIn),
      );
      final under = CurvedAnimation(
        parent: secondary,
        curve: AppMotion.emphasized,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.05, 0),
        ).animate(under),
        child: FadeTransition(
          opacity: fade,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.08, 0),
              end: Offset.zero,
            ).animate(enter),
            child: child,
          ),
        ),
      );
    },
  );
}

CustomTransitionPage<T> _fade<T>(Widget child, GoRouterState state) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 360),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    transitionsBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: AppMotion.emphasized),
      child: child,
    ),
  );
}

/// Routes that require an authenticated user. Guests hitting any of these are
/// bounced to home with `?authRequired=<intended>` so the HomeScreen can pop
/// the [AuthInterceptSheet] and resume the original intent after sign-in.
const Set<String> _protectedPathPrefixes = {
  AppRoutes.orders,
  AppRoutes.orderDetail,
  AppRoutes.orderTracking,
  AppRoutes.returnRequest,
  AppRoutes.profile,
  AppRoutes.editProfile,
  AppRoutes.addresses,
  AppRoutes.bulkOrder,
  AppRoutes.bulkRequests,
  AppRoutes.addressSelect,
  AppRoutes.addAddress,
  AppRoutes.payment,
  AppRoutes.processing,
  AppRoutes.confirmation,
  AppRoutes.codConfirm,
  AppRoutes.notifications,
  AppRoutes.wishlist,
};

bool _isProtected(String location) {
  // Strip the query string before matching prefixes.
  final path = Uri.parse(location).path;
  return _protectedPathPrefixes.any(
    (p) => path == p || path.startsWith('$p/') || path.startsWith('$p?'),
  );
}

/// Tiny [Listenable] adapter so GoRouter re-evaluates `redirect` whenever the
/// auth state flips. Without this the router would still consider a freshly
/// logged-in user a guest until the next navigation.
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(this._ref) {
    _sub = _ref.listen<AuthState>(
      authProvider,
      (_, __) => notifyListeners(),
      fireImmediately: false,
    );
  }
  final Ref _ref;
  late final ProviderSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authRefresh = _AuthListenable(ref);
  ref.onDispose(authRefresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final loc = state.uri.toString();

      // Auth flow + splash + home are always reachable.
      if (auth.isLoading) return null;
      if (!_isProtected(loc)) return null;

      // Guest hitting a protected route → bounce to home with the intent
      // queued. Home pops the auth sheet and resumes after success.
      if (auth.isGuest) {
        final intent = Uri.encodeQueryComponent(loc);
        return '${AppRoutes.home}?authRequired=$intent';
      }
      return null;
    },
    routes: [
      // Auth
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (_, s) => _fade(const SplashScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (_, s) => _fade(const OnboardingScreen(), s),
      ),
      // Sign-in is email-code only: /login and /login/code both open the
      // code screen. `extra` can carry an email to pre-fill.
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (_, s) => _fadeSlide(
          EmailEntryScreen(
            initialEmail: s.extra is String ? s.extra as String : null,
          ),
          s,
        ),
      ),
      GoRoute(
        path: AppRoutes.loginWithCode,
        pageBuilder: (_, s) => _fadeSlide(
          EmailEntryScreen(
            initialEmail: s.extra is String ? s.extra as String : null,
          ),
          s,
        ),
      ),
      GoRoute(
        path: AppRoutes.signup,
        pageBuilder: (_, s) => _fadeSlide(const SignupScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        pageBuilder: (_, s) => _fadeSlide(const EmailOtpScreen(), s),
      ),
      // Reachable from Profile to fill in the pincode signup doesn't ask for.
      // No longer part of the signup flow: name and phone are captured on the
      // signup form before the code is sent.
      GoRoute(
        path: AppRoutes.profileSetup,
        pageBuilder: (_, s) => _fadeSlide(const ProfileSetupScreen(), s),
      ),

      // Shell + tabs
      ShellRoute(
        builder: (_, __, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (_, __) => const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: AppRoutes.categories,
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: CategoriesScreen()),
          ),
          GoRoute(
            path: AppRoutes.cart,
            pageBuilder: (_, __) => const NoTransitionPage(child: CartScreen()),
          ),
          GoRoute(
            path: AppRoutes.orders,
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: OrdersScreen()),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: ProfileScreen()),
          ),
        ],
      ),

      // Discovery
      GoRoute(
        path: AppRoutes.search,
        pageBuilder: (_, s) => _fade(const SearchScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.searchResults,
        pageBuilder: (_, s) => _fadeSlide(const SearchResultsScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        pageBuilder: (_, s) => _fadeSlide(const NotificationsScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.subCategory,
        pageBuilder: (_, s) => _fadeSlide(const SubCategoryScreen(), s),
      ),

      // Product
      GoRoute(
        path: AppRoutes.productListing,
        pageBuilder: (_, s) => _fadeSlide(const ProductListingScreen(), s),
      ),
      // `/product/review` must be declared before `/product/:id` for the
      // same reason noted above the orders routes: GoRouter matches sibling
      // routes in declaration order, so the dynamic route would otherwise
      // swallow `/product/review` (matching it with id == "review").
      GoRoute(
        path: AppRoutes.writeReview,
        pageBuilder: (_, s) => _fadeSlide(
          WriteReviewScreen(
            productId: s.uri.queryParameters['productId'] ?? '',
          ),
          s,
        ),
      ),
      GoRoute(
        path: '${AppRoutes.product}/:id',
        pageBuilder: (_, s) => _fadeSlide(
          ProductDetailScreen(productId: s.pathParameters['id'] ?? '1'),
          s,
        ),
      ),

      // Cart sub
      GoRoute(
        path: AppRoutes.coupon,
        pageBuilder: (_, s) => _fadeSlide(const CouponScreen(), s),
      ),

      // Checkout
      GoRoute(
        path: AppRoutes.addressSelect,
        pageBuilder: (_, s) => _fadeSlide(const AddressSelectScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.addAddress,
        pageBuilder: (_, s) => _fadeSlide(const AddAddressScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.payment,
        pageBuilder: (_, s) => _fadeSlide(const PaymentScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.processing,
        pageBuilder: (_, s) => NoTransitionPage(
          child: ProcessingScreen(orderId: s.uri.queryParameters['orderId']),
        ),
      ),
      GoRoute(
        path: AppRoutes.confirmation,
        pageBuilder: (_, s) => _fade(
          ConfirmationScreen(orderId: s.uri.queryParameters['orderId'] ?? ''),
          s,
        ),
      ),
      GoRoute(
        path: AppRoutes.codConfirm,
        pageBuilder: (_, s) => _fadeSlide(
          CodConfirmScreen(orderId: s.uri.queryParameters['orderId'] ?? ''),
          s,
        ),
      ),

      // Orders sub
      // NOTE: the static `/order/track` and `/order/return` routes must be
      // declared before the dynamic `/order/:id` route below — GoRouter
      // matches sibling routes in declaration order, not by specificity, so
      // registering `/order/:id` first would swallow both static paths
      // (matching them with id == "track" / "return").
      GoRoute(
        path: AppRoutes.orderTracking,
        pageBuilder: (_, s) => _fadeSlide(
          OrderTrackingScreen(orderId: s.uri.queryParameters['orderId'] ?? ''),
          s,
        ),
      ),
      GoRoute(
        path: AppRoutes.returnRequest,
        pageBuilder: (_, s) => _fadeSlide(
          ReturnScreen(orderId: s.uri.queryParameters['orderId'] ?? ''),
          s,
        ),
      ),
      GoRoute(
        path: '${AppRoutes.orderDetail}/:id',
        pageBuilder: (_, s) => _fadeSlide(
          OrderDetailScreen(orderId: s.pathParameters['id'] ?? ''),
          s,
        ),
      ),

      // Profile sub
      GoRoute(
        path: AppRoutes.editProfile,
        pageBuilder: (_, s) => _fadeSlide(const EditProfileScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.addresses,
        pageBuilder: (_, s) => _fadeSlide(const AddressesScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.wishlist,
        pageBuilder: (_, s) => _fadeSlide(const WishlistScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.help,
        pageBuilder: (_, s) => _fadeSlide(const HelpScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.tickets,
        pageBuilder: (_, s) => _fadeSlide(const TicketsScreen(), s),
      ),
      GoRoute(
        // Deep-linked from the support_reply push.
        path: '${AppRoutes.tickets}/:id',
        pageBuilder: (_, s) => _fadeSlide(
          TicketDetailScreen(ticketId: s.pathParameters['id'] ?? ''),
          s,
        ),
      ),
      GoRoute(
        path: AppRoutes.about,
        pageBuilder: (_, s) => _fadeSlide(const AboutScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.bulkOrder,
        pageBuilder: (_, s) => _fadeSlide(const BulkOrderScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.bulkRequests,
        pageBuilder: (_, s) => _fadeSlide(const BulkRequestsScreen(), s),
      ),
      GoRoute(
        // Deep-linked from bulk-request pushes (`/bulk-requests/<id>`).
        path: '${AppRoutes.bulkRequestDetail}/:id',
        pageBuilder: (_, s) => _fadeSlide(
          BulkRequestDetailScreen(requestId: s.pathParameters['id'] ?? ''),
          s,
        ),
      ),

      // Utility
      GoRoute(
        path: AppRoutes.offers,
        pageBuilder: (_, s) => _fadeSlide(const OffersScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.noInternet,
        pageBuilder: (_, s) => _fade(const NoInternetScreen(), s),
      ),
      GoRoute(
        path: AppRoutes.error,
        pageBuilder: (_, s) =>
            _fade(ErrorScreen(message: s.uri.queryParameters['message']), s),
      ),
      GoRoute(
        path: AppRoutes.updateRequired,
        pageBuilder: (_, s) => _fade(const UpdateRequiredScreen(), s),
      ),
    ],
  );
});
