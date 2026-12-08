import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/models/product.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/router/protected_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/widgets/hh_connection_state.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_category_tile.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/carnet_logo.dart';
import '../../../../core/widgets/hh_section_header.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_intercept_sheet.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../categories/domain/category_models.dart';
import '../../../categories/presentation/providers/categories_providers.dart';
import '../../../categories/presentation/screens/categories_screen.dart'
    show categoryIcon, categoryTint, openCategory;
import '../../../products/domain/product_models.dart';
import '../../../products/presentation/providers/products_providers.dart';
import '../../../profile/presentation/providers/wishlist_provider.dart';
import '../../domain/home_banner.dart';
import '../providers/home_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// Last known server wishlist ids (kept while the list reloads).
  Set<String> _serverWishIds = <String>{};

  /// Optimistic state for hearts tapped but not yet confirmed by the server.
  final Map<String, bool> _wishOverride = <String, bool>{};
  bool _authIntentHandled = false;

  bool _isWished(String id) => _wishOverride[id] ?? _serverWishIds.contains(id);

  /// Hearts used to toggle a local set only, so nothing reached the Wishlist.
  Future<void> _toggle(String id) async {
    if (_wishOverride.containsKey(id)) return; // request already in flight
    if (!ref.read(authProvider).isAuthenticated) {
      final ok = await AuthInterceptSheet.show(
        context,
        heading: 'Sign in to save items',
      );
      if (!ok || !mounted) return;
    }
    final wished = _isWished(id);
    setState(() => _wishOverride[id] = !wished);
    final notifier = ref.read(wishlistProvider.notifier);
    final res = wished ? await notifier.remove(id) : await notifier.add(id);
    if (!mounted) return;
    setState(() => _wishOverride.remove(id));
    res.fold(
      (f) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(f.message))),
      (_) {},
    );
  }

  Future<void> _onAdd(Product p) async {
    final res = await ref.read(cartProvider.notifier).addProduct(p);
    if (!mounted) return;
    res.fold(
      (failure) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            content: Text(
              failure.message,
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.textOnPrimary,
              ),
            ),
          ),
        ),
      (_) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            content: Text(
              '${p.name} added to cart',
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.textOnPrimary,
              ),
            ),
          ),
        ),
    );
  }

  /// Inspects `?authRequired=<route>` on the current location; if present and
  /// the user is a guest, pops the [AuthInterceptSheet] and on success pushes
  /// the original intent.
  void _maybeHandleAuthIntent() {
    if (_authIntentHandled) return;
    final state = GoRouterState.of(context);
    final intent = state.uri.queryParameters['authRequired'];
    if (intent == null || intent.isEmpty) return;
    _authIntentHandled = true;
    // Strip the query so a manual back-nav doesn't re-trigger the sheet.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      context.go(AppRoutes.home);
      final ok = await AuthInterceptSheet.show(
        context,
        heading: 'Sign in to continue',
      );
      // The query is stripped by now, so this cannot re-open the sheet; it
      // lets the next guest tap on a protected tab (which redirects back to
      // this same Home state) show it again instead of doing nothing.
      _authIntentHandled = false;
      if (!ok || !mounted) return;
      context.push(Uri.decodeQueryComponent(intent));
    });
  }

  @override
  Widget build(BuildContext context) {
    _maybeHandleAuthIntent();
    final wished = ref.watch(wishlistProvider).valueOrNull;
    if (wished != null) _serverWishIds = {for (final p in wished) p.id};
    final cartCount = ref.watch(cartItemCountProvider);
    final isAuthed = ref.watch(authProvider).isAuthenticated;
    final collections = ref.watch(homeCollectionsProvider);
    final loadingCollections = collections.isLoading;
    final bestSellers = _collection(collections, 'best_sellers', 0);
    final newArrivals = _collection(collections, 'new_arrivals', 1);
    final specialOffers = _collection(collections, 'back_to_school', 2);

    // With no cached collections and a failed load, every section below would
    // render as a bare header over empty space — which is how the feed looked
    // in airplane mode. Show why instead, and let the customer retry.
    final nothingToShow =
        collections.hasError &&
        bestSellers.isEmpty &&
        newArrivals.isEmpty &&
        specialOffers.isEmpty;
    if (nothingToShow) {
      final failure = collections.error;
      final offline = failure is Failure && isConnectivityFailure(failure);
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 64,
                child: _TopBarDelegate(
                  cartCount: cartCount,
                  isAuthed: isAuthed,
                ).build(context, 0, false),
              ),
              Expanded(
                child: HhConnectionState(
                  issue: offline
                      ? ConnectionIssue.offline
                      : ConnectionIssue.serverDown,
                  onRetry: () async {
                    ref.invalidate(homeCollectionsProvider);
                    ref.invalidate(categoriesListProvider);
                    await ref.read(homeCollectionsProvider.future);
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: _TopBarDelegate(
                cartCount: cartCount,
                isAuthed: isAuthed,
              ),
            ),
            SliverToBoxAdapter(child: _HeroBanner()),
            SliverToBoxAdapter(
              child: HhSectionHeader(
                title: 'Shop by Category',
                onAction: () => context.go(AppRoutes.categories),
              ),
            ),
            SliverToBoxAdapter(
              child: _CategoryRail(
                categories: ref.watch(categoriesListProvider),
              ),
            ),
            SliverToBoxAdapter(
              child: HhSectionHeader(
                key: const Key('home_best_sellers_view_all_btn'),
                title: 'Best Sellers',
                actionLabel: 'View All →',
                onAction: () => context.push(AppRoutes.productListing),
              ),
            ),
            SliverToBoxAdapter(
              child: _productRow(bestSellers, loadingCollections),
            ),
            SliverToBoxAdapter(
              child: HhSectionHeader(
                key: const Key('home_new_arrivals_view_all_btn'),
                title: 'New Arrivals ✨',
                actionLabel: 'View All →',
                onAction: () => context.push(AppRoutes.productListing),
              ),
            ),
            SliverToBoxAdapter(
              child: _productRow(newArrivals, loadingCollections),
            ),
            const SliverToBoxAdapter(child: _BulkBanner()),
            // Only while loading or when the collection has products: with
            // nothing tagged, this used to end the feed on a bare
            // "Special Offers" heading over empty space.
            if (loadingCollections || specialOffers.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: HhSectionHeader(
                  key: const Key('home_special_offers_view_all_btn'),
                  title: 'Special Offers',
                  onAction: () => context.push(AppRoutes.offers),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: Responsive.gridColumns(context),
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                    childAspectRatio: Responsive.isMobile(context)
                        ? 0.62
                        : 0.72,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      if (loadingCollections && specialOffers.isEmpty) {
                        return const HhShimmerBox(
                          height: double.infinity,
                          borderRadius: BorderRadius.all(
                            Radius.circular(AppRadius.lg),
                          ),
                        );
                      }
                      final p = specialOffers[i];
                      return ProductCard(
                        key: ValueKey('home_productCard_${p.id}'),
                        product: p,
                        isWishlisted: _isWished(p.id),
                        onToggleWishlist: () => _toggle(p.id),
                        onAddToCart: () => _onAdd(p),
                        onTap: () =>
                            context.push('${AppRoutes.product}/${p.id}'),
                      );
                    },
                    childCount: loadingCollections && specialOffers.isEmpty
                        ? 4
                        : specialOffers.length,
                  ),
                ),
              ),
            ] else
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
          ],
        ),
      ),
    );
  }

  /// Products for collection [key]; falls back to the collection at [index]
  /// (keeps rows populated if the backend keys differ), else empty.
  List<Product> _collection(
    AsyncValue<List<ProductCollection>> value,
    String key,
    int index,
  ) {
    final list = value.valueOrNull;
    if (list == null) return const [];
    for (final c in list) {
      if (c.key == key) return c.products;
    }
    return index < list.length ? list[index].products : const [];
  }

  Widget _productRow(List<Product> products, bool loading) {
    if (loading && products.isEmpty) {
      return SizedBox(
        height: 286,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
          itemBuilder: (_, __) => const SizedBox(
            width: 160,
            child: HhShimmerBox(
              height: double.infinity,
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
            ),
          ),
        ),
      );
    }
    if (products.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 286,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (_, i) {
          final p = products[i];
          return SizedBox(
            width: 160,
            child: ProductCard(
              key: ValueKey('home_productCard_${p.id}'),
              product: p,
              isWishlisted: _isWished(p.id),
              onToggleWishlist: () => _toggle(p.id),
              onAddToCart: () => _onAdd(p),
              onTap: () => context.push('${AppRoutes.product}/${p.id}'),
            ),
          );
        },
      ),
    );
  }
}

/// Horizontal "Shop by Category" rail, driven by the live `/categories` feed.
/// Shows shimmer chips while loading and simply collapses on error/empty so the
/// rest of the home feed still renders.
class _CategoryRail extends StatelessWidget {
  final AsyncValue<List<CategoryItem>> categories;
  const _CategoryRail({required this.categories});

  @override
  Widget build(BuildContext context) {
    final cats = categories.valueOrNull ?? const <CategoryItem>[];
    if (categories.isLoading && cats.isEmpty) {
      return SizedBox(
        height: 110,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          itemCount: 6,
          separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
          itemBuilder: (_, __) => const SizedBox(
            width: 72,
            child: HhShimmerBox(
              height: double.infinity,
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
            ),
          ),
        ),
      );
    }
    if (cats.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (_, i) {
          final c = cats[i];
          return HhCategoryChip(
            key: Key('home_category_${i}_chip'),
            label: c.name,
            icon: categoryIcon(c.name),
            tint: categoryTint(c.tint, i),
            onTap: () => openCategory(context, c),
          );
        },
      ),
    );
  }
}

class _TopBarDelegate extends SliverPersistentHeaderDelegate {
  final int cartCount;
  final bool isAuthed;
  _TopBarDelegate({required this.cartCount, required this.isAuthed});

  @override
  double get minExtent => 64;
  @override
  double get maxExtent => 64;

  @override
  Widget build(_, __, ___) {
    return Builder(
      builder: (context) {
        return Container(
          height: 64,
          color: AppColors.surface,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              // Logo + wordmark, navy on the light app bar. Flexible so a
              // narrow phone or large font setting shrinks the brand rather
              // than overflowing into the action icons.
              const Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: CarnetLockup(logoSize: 34, wordmarkSize: 24),
                ),
              ),
              const Spacer(),
              Semantics(
                label: 'Profile',
                child: HhIconButton(
                  key: const Key('home_profile_icon_btn'),
                  icon: isAuthed ? Icons.person : Icons.person_outline,
                  onTap: () async {
                    if (isAuthed) {
                      context.go(AppRoutes.profile);
                      return;
                    }
                    await AuthInterceptSheet.show(
                      context,
                      heading: 'Sign in to view your profile',
                    );
                  },
                ),
              ),
              Semantics(
                label: 'Notifications',
                child: HhIconButton(
                  key: const Key('home_notifications_btn'),
                  icon: Icons.notifications_none_rounded,
                  onTap: () => context.pushSignedIn(
                    AppRoutes.notifications,
                    heading: 'Sign in to see your notifications',
                  ),
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Semantics(
                    label: 'Cart',
                    child: HhIconButton(
                      key: const Key('home_cart_icon_btn'),
                      icon: Icons.shopping_cart_outlined,
                      onTap: () => context.go(AppRoutes.cart),
                    ),
                  ),
                  if (cartCount > 0)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$cartCount',
                          style: AppTextStyles.labelMd.copyWith(
                            color: AppColors.textOnPrimary,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  bool shouldRebuild(_TopBarDelegate old) =>
      old.cartCount != cartCount || old.isAuthed != isAuthed;
}

/// The hero slot at the top of Home.
///
/// Everything in it comes from `GET /v1/home/banners`, which the admin panel
/// writes. Nothing here is hardcoded: if the store switches every banner off,
/// the slot collapses rather than falling back to artwork shipped in the
/// build — otherwise turning a banner off in the admin would appear to do
/// nothing.
///
/// The last banners are kept on the device and shown immediately on open, so
/// the hero does not flash one thing and then swap to another while the
/// request is in flight. A banner the store changes shows up on the next open.
class _HeroBanner extends ConsumerWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeBannersProvider);
    final banners = state.valueOrNull?.hero;
    // No answer yet and nothing cached: hold the space quietly rather than
    // showing words that are about to be replaced.
    if (banners == null) {
      return state.isLoading ? const _HeroSkeleton() : const SizedBox.shrink();
    }
    if (banners.isEmpty) return const SizedBox.shrink();
    return _HeroCarousel(banners: banners);
  }
}

/// The hero's shape with no content in it, for the first open on a device.
class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        0,
      ),
      child: Container(
        height: 172,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
    );
  }
}

class _HeroSlide extends StatelessWidget {
  const _HeroSlide({required this.banner});

  final HomeBanner banner;

  @override
  Widget build(BuildContext context) {
    final link = banner.deepLink;
    if ((banner.imageUrl ?? '').isEmpty) {
      return _TextHero(banner: banner);
    }
    final image = Image.network(
      banner.imageUrl!,
      fit: BoxFit.cover,
      // A banner that 404s must not leave a hole where Home's hero should be.
      errorBuilder: (_, _, _) => const _TextHero(bare: true),
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const _TextHero(bare: true),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        0,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: SizedBox(
          height: 172,
          width: double.infinity,
          child: link != null && link.startsWith('/')
              ? InkWell(
                  key: const Key('home_hero_banner_btn'),
                  onTap: () => context.push(link),
                  child: image,
                )
              : image,
        ),
      ),
    );
  }
}

/// Several published banners, swiped through, with a dot per banner.
class _HeroCarousel extends StatefulWidget {
  const _HeroCarousel({required this.banners});

  final List<HomeBanner> banners;

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.length == 1) {
      return _HeroSlide(banner: widget.banners.first);
    }
    return Column(
      children: [
        SizedBox(
          height: 172 + AppSpacing.lg,
          child: PageView(
            controller: _controller,
            onPageChanged: (i) => setState(() => _page = i),
            children: [for (final b in widget.banners) _HeroSlide(banner: b)],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.banners.length; i++)
              Container(
                width: i == _page ? 16 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == _page ? AppColors.primary : AppColors.divider,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// A published banner that carries no image, drawn as words over the app's
/// own artwork: tag, title, subtitle and CTA. The store can run a campaign
/// this way without producing an image.
///
/// This never renders by itself — it always belongs to a banner the admin
/// panel published, so switching that banner off removes it from Home.
class _TextHero extends StatelessWidget {
  const _TextHero({this.bare = false, this.banner});

  /// `true` when it is standing in for an image that is still loading or
  /// failed, where the outer widget has already applied the padding and radius.
  final bool bare;

  /// The published banner whose words to show.
  final HomeBanner? banner;

  @override
  Widget build(BuildContext context) {
    if (bare) {
      return Container(
        color: AppColors.primary,
        width: double.infinity,
        height: 172,
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        0,
      ),
      child: Container(
        height: 172,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        banner?.tag ?? 'STUDENT SALE',
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 10,
                          color: AppColors.textOnPrimary.withOpacity(0.65),
                          letterSpacing: 1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        banner?.title ?? 'Back to School',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.displayMd.copyWith(
                          color: AppColors.textOnPrimary,
                          fontSize: 20,
                          letterSpacing: -0.5,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        banner?.subtitle ?? 'Up to 30% Off',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelLg.copyWith(
                          color: AppColors.accent,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm + 2),
                      SizedBox(
                        width: 116,
                        height: 32,
                        child: Material(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          child: InkWell(
                            key: const Key('home_hero_shop_now_btn'),
                            onTap: () {
                              final link = banner?.deepLink;
                              context.push(
                                link != null && link.startsWith('/')
                                    ? link
                                    : AppRoutes.productListing,
                              );
                            },
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            child: Center(
                              child: Text(
                                banner?.ctaText ?? 'Shop Now →',
                                style: AppTextStyles.labelMd.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 130,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: HhProductPlaceholder(
                    label: 'NOTEBOOK STACK',
                    variant: HhPlaceholderVariant.cream,
                    assetPath: AppAssets.notebookStack,
                    aspectRatio: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BulkBanner extends StatelessWidget {
  const _BulkBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        0,
      ),
      // Opens the bulk request form. Guests sign in on the spot first — see
      // pushSignedIn for why this must not rely on the router guard.
      child: Semantics(
        button: true,
        label: 'Bulk orders: enquire now',
        child: GestureDetector(
          key: const Key('home_bulk_enquire_btn'),
          behavior: HitTestBehavior.opaque,
          onTap: () => context.pushSignedIn(
            AppRoutes.bulkOrder,
            heading: 'Sign in to request a bulk order',
          ),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bulk Orders for Schools & Offices',
                        style: AppTextStyles.titleMd.copyWith(
                          color: AppColors.textOnPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Special pricing for schools, colleges and offices',
                        style: AppTextStyles.bodySm.copyWith(
                          fontSize: 12,
                          color: AppColors.textOnPrimary.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Enquire Now →',
                        style: AppTextStyles.labelLg.copyWith(
                          color: AppColors.accent,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                const HhProductPlaceholder(
                  label: 'PAPER REAMS',
                  assetPath: AppAssets.paperReams,
                  width: 80,
                  height: 80,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
