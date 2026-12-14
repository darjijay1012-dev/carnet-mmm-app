import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/models/product.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/carnet_wordmark.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_category_tile.dart';
import '../../../../core/widgets/hh_chip.dart';
import '../../../../core/widgets/hh_connection_state.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_section_header.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../../core/widgets/ruled_paper.dart';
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

  /// Which shelf the "Popular picks" grid shows; `null` = everything.
  String? _shelf;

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
            content: Text(failure.message),
          ),
        ),
      (_) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.accent,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '${p.name} added to cart',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            action: SnackBarAction(
              label: 'View',
              onPressed: () => context.go(AppRoutes.cart),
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

  Future<void> _refresh() async {
    ref.invalidate(homeCollectionsProvider);
    ref.invalidate(categoriesListProvider);
    ref.invalidate(homeBannersProvider);
    try {
      await ref.read(homeCollectionsProvider.future);
    } catch (_) {
      // The error state renders from the provider; nothing to do here.
    }
  }

  @override
  Widget build(BuildContext context) {
    _maybeHandleAuthIntent();
    final wished = ref.watch(wishlistProvider).valueOrNull;
    if (wished != null) _serverWishIds = {for (final p in wished) p.id};
    final cartCount = ref.watch(cartItemCountProvider);
    final auth = ref.watch(authProvider);
    final isAuthed = auth.isAuthenticated;
    final collections = ref.watch(homeCollectionsProvider);
    final loadingCollections = collections.isLoading;
    final bestSellers = _collection(collections, 'best_sellers', 0);
    final newArrivals = _collection(collections, 'new_arrivals', 1);
    final specialOffers = _collection(collections, 'back_to_school', 2);
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    final header = _HomeHeaderDelegate(
      topPadding: topPad,
      cartCount: cartCount,
      isAuthed: isAuthed,
      firstName: _firstName(auth.user?.name),
    );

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
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              SizedBox(
                height: header.minExtent,
                child: header.build(context, header.maxExtent, true),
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

    final shelves = <_Shelf>[
      if (bestSellers.isNotEmpty)
        _Shelf('best', 'Best sellers', Icons.local_fire_department_outlined, bestSellers),
      if (newArrivals.isNotEmpty)
        _Shelf('new', 'New in', Icons.auto_awesome_outlined, newArrivals),
      if (specialOffers.isNotEmpty)
        _Shelf('offers', 'Offers', Icons.sell_outlined, specialOffers),
    ];
    final allPicks = _dedupe([bestSellers, newArrivals, specialOffers]);
    final active = shelves.where((s) => s.id == _shelf).firstOrNull;
    final picks = active?.products ?? allPicks;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          edgeOffset: header.minExtent,
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverPersistentHeader(pinned: true, delegate: header),
              SliverToBoxAdapter(
                child: Reveal(
                  child: HhSectionHeader(
                    title: 'Shop by category',
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      AppSpacing.xs,
                      AppSpacing.gutter,
                      AppSpacing.md,
                    ),
                    onAction: () => context.go(AppRoutes.categories),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Reveal(
                  index: 1,
                  child: _CategoryRail(
                    categories: ref.watch(categoriesListProvider),
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: Reveal(index: 2, child: _HeroBanner()),
              ),
              const SliverToBoxAdapter(
                child: Reveal(index: 3, child: _QuickLinks()),
              ),
              SliverToBoxAdapter(
                child: HhSectionHeader(
                  key: const Key('home_best_sellers_view_all_btn'),
                  title: 'Popular picks',
                  actionLabel: _shelf == 'offers' ? 'All offers' : 'See all',
                  onAction: () => context.push(
                    _shelf == 'offers' ? AppRoutes.offers : AppRoutes.productListing,
                  ),
                ),
              ),
              if (shelves.length > 1)
                SliverToBoxAdapter(
                  child: _ShelfChips(
                    shelves: shelves,
                    selected: _shelf,
                    onSelect: (id) => setState(() => _shelf = id),
                  ),
                ),
              SliverToBoxAdapter(
                child: _PicksGrid(
                  // A new key when the shelf changes or products first
                  // arrive, so the grid cascades in at those moments.
                  key: ValueKey('${_shelf ?? 'all'}-${picks.isEmpty}'),
                  loading: loadingCollections && picks.isEmpty,
                  products: picks,
                  itemBuilder: (p) => ProductCard(
                    key: ValueKey('home_productCard_${p.id}'),
                    product: p,
                    isWishlisted: _isWished(p.id),
                    onToggleWishlist: () => _toggle(p.id),
                    onAddToCart: () => _onAdd(p),
                    onTap: () => context.push('${AppRoutes.product}/${p.id}'),
                  ),
                ),
              ),
              if (picks.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      AppSpacing.sm,
                      AppSpacing.gutter,
                      0,
                    ),
                    child: AppButton(
                      key: const Key('home_special_offers_view_all_btn'),
                      label: 'Browse all products',
                      variant: AppButtonVariant.secondary,
                      size: AppButtonSize.medium,
                      trailingIcon: const Icon(Icons.arrow_forward_rounded),
                      onTap: () => context.push(AppRoutes.productListing),
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: SizedBox(height: bottomPad + AppSpacing.xxl),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _firstName(String? name) {
    final n = name?.trim();
    if (n == null || n.isEmpty) return null;
    return n.split(RegExp(r'\s+')).first;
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

  /// Every product across the shelves, first appearance wins.
  List<Product> _dedupe(List<List<Product>> lists) {
    final seen = <String>{};
    final out = <Product>[];
    for (final l in lists) {
      for (final p in l) {
        if (seen.add(p.id)) out.add(p);
      }
    }
    return out;
  }
}

class _Shelf {
  final String id;
  final String label;
  final IconData icon;
  final List<Product> products;
  const _Shelf(this.id, this.label, this.icon, this.products);
}

// ─────────────────────────────────────────────────────────────────────────────
// Header
// ─────────────────────────────────────────────────────────────────────────────

/// The navy header. Expanded, it greets the customer with a headline and the
/// search field; as the page scrolls it folds into a compact pinned bar that
/// keeps the wordmark, search and cart within reach.
class _HomeHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double topPadding;
  final int cartCount;
  final bool isAuthed;
  final String? firstName;

  _HomeHeaderDelegate({
    required this.topPadding,
    required this.cartCount,
    required this.isAuthed,
    required this.firstName,
  });

  static const double _bar = 60;
  static const double _cap = 26;
  static const double _expandedBody = 200;

  @override
  double get minExtent => topPadding + _bar;

  @override
  double get maxExtent => topPadding + _bar + _expandedBody + _cap;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final range = maxExtent - minExtent;
    final t = (shrinkOffset / range).clamp(0.0, 1.0);
    final bodyOpacity = (1 - shrinkOffset / 130).clamp(0.0, 1.0);
    final compactOpacity = ((shrinkOffset - range * 0.55) / (range * 0.3))
        .clamp(0.0, 1.0);
    final capH = _cap * (1 - t);

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Notebook ruling: the faint lines of a page, the brand's quiet motif.
          const Positioned.fill(child: RuledPaper()),
          // Body: greeting, headline, search. Rides up with the scroll.
          Positioned(
            top: topPadding + _bar + 6 - shrinkOffset,
            left: AppSpacing.gutter,
            right: AppSpacing.gutter,
            child: Opacity(
              opacity: bodyOpacity,
              child: IgnorePointer(
                ignoring: bodyOpacity < 0.4,
                child: _HeaderBody(firstName: firstName),
              ),
            ),
          ),
          // Top bar: wordmark and actions. Always present.
          Positioned(
            top: topPadding,
            left: AppSpacing.gutter,
            right: AppSpacing.lg,
            height: _bar,
            child: Row(
              children: [
                const CarnetWordmark(size: 24, color: AppColors.accent),
                const Spacer(),
                Opacity(
                  opacity: compactOpacity,
                  child: IgnorePointer(
                    ignoring: compactOpacity < 0.5,
                    child: GlassIconButton(
                      key: const Key('home_compact_search_btn'),
                      icon: Icons.search_rounded,
                      tone: GlassTone.onNavy,
                      semanticLabel: 'Search',
                      onTap: () => context.push(AppRoutes.search),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                GlassIconButton(
                  key: const Key('home_notifications_btn'),
                  icon: Icons.notifications_none_rounded,
                  tone: GlassTone.onNavy,
                  semanticLabel: 'Notifications',
                  onTap: () => context.push(AppRoutes.notifications),
                ),
                const SizedBox(width: AppSpacing.sm),
                GlassIconButton(
                  key: const Key('home_profile_icon_btn'),
                  icon: isAuthed
                      ? Icons.person_rounded
                      : Icons.person_outline_rounded,
                  tone: GlassTone.onNavy,
                  semanticLabel: 'Profile',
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
                const SizedBox(width: AppSpacing.sm),
                GlassIconButton(
                  key: const Key('home_cart_icon_btn'),
                  icon: Icons.shopping_bag_outlined,
                  tone: GlassTone.onNavy,
                  badge: cartCount,
                  semanticLabel: 'Cart',
                  onTap: () => context.go(AppRoutes.cart),
                ),
              ],
            ),
          ),
          // The paper sheet's rounded top edge, overlapping the header.
          Positioned(
            left: 0,
            right: 0,
            bottom: -0.5,
            height: capH + 0.5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppRadius.sheet * (1 - t)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_HomeHeaderDelegate old) =>
      old.cartCount != cartCount ||
      old.isAuthed != isAuthed ||
      old.firstName != firstName ||
      old.topPadding != topPadding;
}

class _HeaderBody extends StatelessWidget {
  final String? firstName;
  const _HeaderBody({this.firstName});

  String get _greeting {
    final h = DateTime.now().hour;
    final part = h < 12
        ? 'Good morning'
        : h < 17
            ? 'Good afternoon'
            : 'Good evening';
    return firstName == null ? part : '$part, $firstName';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _greeting,
          style: AppTextStyles.labelLg.copyWith(
            color: AppColors.textOnPrimary.withValues(alpha: 0.66),
            fontWeight: FontWeight.w500,
            fontSize: 13.5,
          ),
        ),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Write your\nnext chapter '),
              TextSpan(
                text: '✦',
                style: TextStyle(
                  color: AppColors.accent,
                  fontSize: 22,
                  height: 1,
                  shadows: [
                    Shadow(
                      color: AppColors.accent.withValues(alpha: 0.6),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
            ],
          ),
          style: AppTextStyles.headline.copyWith(color: AppColors.textOnPrimary),
        ),
        const SizedBox(height: AppSpacing.xl),
        const _SearchPill(),
      ],
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Search products',
      child: PressableScale(
        key: const Key('home_search_bar'),
        pressedScale: 0.98,
        onTap: () => context.push(AppRoutes.search),
        child: Container(
          height: 52,
          padding: const EdgeInsets.only(left: AppSpacing.lg, right: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: const [
              BoxShadow(
                color: Color(0x40000000),
                blurRadius: 24,
                offset: Offset(0, 10),
                spreadRadius: -10,
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.search_rounded,
                color: AppColors.textTertiary,
                size: 21,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Search notebooks, pens, art…',
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.textTertiary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.md - 2),
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.accent,
                  size: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Categories
// ─────────────────────────────────────────────────────────────────────────────

/// Horizontal "Shop by category" rail, driven by the live `/categories` feed.
/// Shows shimmer tiles while loading and simply collapses on error/empty so the
/// rest of the home feed still renders.
class _CategoryRail extends StatelessWidget {
  final AsyncValue<List<CategoryItem>> categories;
  const _CategoryRail({required this.categories});

  @override
  Widget build(BuildContext context) {
    final cats = categories.valueOrNull ?? const <CategoryItem>[];
    if (categories.isLoading && cats.isEmpty) {
      return SizedBox(
        height: 108,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          itemCount: 6,
          separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
          itemBuilder: (_, __) => const Column(
            children: [
              HhShimmerBox(
                width: 64,
                height: 64,
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              SizedBox(height: AppSpacing.sm),
              HhShimmerBox(width: 52, height: 10),
            ],
          ),
        ),
      );
    }
    if (cats.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter - 6),
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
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

// ─────────────────────────────────────────────────────────────────────────────
// Popular picks
// ─────────────────────────────────────────────────────────────────────────────

class _ShelfChips extends StatelessWidget {
  final List<_Shelf> shelves;
  final String? selected;
  final ValueChanged<String?> onSelect;
  const _ShelfChips({
    required this.shelves,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final items = <(String?, String, IconData)>[
      (null, 'All', Icons.apps_rounded),
      for (final s in shelves) (s.id, s.label, s.icon),
    ];
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          0,
          AppSpacing.gutter,
          AppSpacing.md + 2,
        ),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, i) {
          final (id, label, icon) = items[i];
          return HhChip(
            key: Key('home_shelf_${id ?? 'all'}_chip'),
            label: label,
            leadingIcon: icon,
            variant: selected == id ? HhChipVariant.active : HhChipVariant.outline,
            onTap: () => onSelect(id),
          );
        },
      ),
    );
  }
}

/// Two-column grid (more on wide screens) of square-photo product cards. A
/// fresh [RevealScope] per shelf makes switching shelves cascade the new
/// products in.
class _PicksGrid extends StatelessWidget {
  final bool loading;
  final List<Product> products;
  final Widget Function(Product) itemBuilder;

  const _PicksGrid({
    super.key,
    required this.loading,
    required this.products,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (!loading && products.isEmpty) return const SizedBox.shrink();
    final cols = Responsive.gridColumns(context);
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 14.0;
        final itemW =
            (c.maxWidth - AppSpacing.gutter * 2 - gap * (cols - 1)) / cols;
        final extent = itemW + 112;
        return RevealScope(
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              0,
              AppSpacing.gutter,
              AppSpacing.lg,
            ),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              crossAxisSpacing: gap,
              mainAxisSpacing: AppSpacing.lg,
              mainAxisExtent: extent,
            ),
            itemCount: loading ? cols * 2 : products.length,
            itemBuilder: (_, i) {
              if (loading) return _CardSkeleton(size: itemW);
              return Reveal(index: math.min(i, 8), child: itemBuilder(products[i]));
            },
          ),
        );
      },
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  final double size;
  const _CardSkeleton({required this.size});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HhShimmerBox(
          width: size,
          height: size,
          borderRadius: BorderRadius.circular(AppRadius.lg + 2),
        ),
        const SizedBox(height: 12),
        const HhShimmerBox(width: 60, height: 10),
        const SizedBox(height: 8),
        const HhShimmerBox(width: double.infinity, height: 12),
        const SizedBox(height: 10),
        const HhShimmerBox(width: 70, height: 16),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Banners
// ─────────────────────────────────────────────────────────────────────────────

/// The hero slot on Home.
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

const double _heroHeight = 168;
const EdgeInsets _heroPadding = EdgeInsets.fromLTRB(
  AppSpacing.gutter,
  AppSpacing.md,
  AppSpacing.gutter,
  0,
);

/// The hero's shape with no content in it, for the first open on a device.
class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _heroPadding,
      child: HhShimmerBox(
        height: _heroHeight,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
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
      padding: _heroPadding,
      child: PressableScale(
        pressedScale: 0.98,
        onTap: link != null && link.startsWith('/')
            ? () => context.push(link)
            : null,
        child: ClipRRect(
          key: const Key('home_hero_banner_btn'),
          borderRadius: BorderRadius.circular(AppRadius.xxl),
          child: SizedBox(
            height: _heroHeight,
            width: double.infinity,
            child: image,
          ),
        ),
      ),
    );
  }
}

/// Several published banners, swiped through, with an indicator per banner.
/// Advances on its own every few seconds until the customer swipes.
class _HeroCarousel extends StatefulWidget {
  const _HeroCarousel({required this.banners});

  final List<HomeBanner> banners;

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  final _controller = PageController();
  int _page = 0;
  Timer? _auto;

  @override
  void initState() {
    super.initState();
    if (widget.banners.length > 1) {
      _auto = Timer.periodic(const Duration(seconds: 6), (_) {
        if (!mounted || !_controller.hasClients) return;
        final next = (_page + 1) % widget.banners.length;
        _controller.animateToPage(
          next,
          duration: AppMotion.slow,
          curve: AppMotion.emphasized,
        );
      });
    }
  }

  @override
  void dispose() {
    _auto?.cancel();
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
          height: _heroHeight + AppSpacing.md,
          child: NotificationListener<ScrollStartNotification>(
            onNotification: (n) {
              // A swipe by hand ends the slideshow.
              if (n.dragDetails != null) _auto?.cancel();
              return false;
            },
            child: PageView(
              controller: _controller,
              onPageChanged: (i) => setState(() => _page = i),
              children: [
                for (final b in widget.banners) _HeroSlide(banner: b),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.banners.length; i++)
              AnimatedContainer(
                duration: AppMotion.base,
                curve: AppMotion.emphasized,
                width: i == _page ? 20 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == _page ? AppColors.primary : AppColors.stroke,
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
      return const DecoratedBox(
        decoration: BoxDecoration(gradient: AppColors.headerGradient),
        child: SizedBox(width: double.infinity, height: _heroHeight),
      );
    }
    void open() {
      final link = banner?.deepLink;
      context.push(
        link != null && link.startsWith('/') ? link : AppRoutes.productListing,
      );
    }

    return Padding(
      padding: _heroPadding,
      child: PressableScale(
        pressedScale: 0.98,
        onTap: open,
        child: Container(
          height: _heroHeight,
          decoration: BoxDecoration(
            gradient: AppColors.headerGradient,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            boxShadow: AppShadows.cta,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            child: Stack(
              children: [
                const Positioned.fill(child: RuledPaper()),
                Positioned(
                  right: -18,
                  top: 18,
                  bottom: 18,
                  width: 150,
                  child: Transform.rotate(
                    angle: -0.08,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x55000000),
                            blurRadius: 24,
                            offset: Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const HhProductPlaceholder(
                        label: 'Notebook stack',
                        variant: HhPlaceholderVariant.cream,
                        assetPath: AppAssets.notebookStack,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.lg,
                    150,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        (banner?.tag ?? 'STUDENT SALE').toUpperCase(),
                        style: AppTextStyles.eyebrow.copyWith(
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        banner?.title ?? 'Back to School',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.displayMd.copyWith(
                          color: AppColors.textOnPrimary,
                          fontSize: 21,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        banner?.subtitle ?? 'Up to 30% off',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.textOnPrimary.withValues(alpha: 0.72),
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        key: const Key('home_hero_shop_now_btn'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          (banner?.ctaText ?? 'Shop now').replaceAll('→', '').trim(),
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textOnAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two shortcuts under the banners: the store's current offers, and bulk
/// ordering for schools and offices.
class _QuickLinks extends StatelessWidget {
  const _QuickLinks();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.lg,
        AppSpacing.gutter,
        0,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _QuickLink(
                key: const Key('home_offers_link'),
                eyebrow: 'Deals',
                title: 'Offers & coupons',
                icon: Icons.local_offer_outlined,
                semantic: 'Offers and coupons',
                onTap: () => context.push(AppRoutes.offers),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _QuickLink(
                key: const Key('home_bulk_link'),
                eyebrow: 'Schools & offices',
                title: 'Bulk orders',
                icon: Icons.inventory_2_outlined,
                navy: true,
                semantic: 'Bulk orders: enquire now',
                // Opens the bulk request form (guests are asked to sign in
                // first by the router's protected-route guard).
                onTap: () => context.push(AppRoutes.bulkOrder),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  final String eyebrow;
  final String title;
  final IconData icon;
  final bool navy;
  final String semantic;
  final VoidCallback onTap;

  const _QuickLink({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.icon,
    required this.semantic,
    required this.onTap,
    this.navy = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = navy ? AppColors.textOnPrimary : AppColors.textPrimary;
    return Semantics(
      button: true,
      label: semantic,
      child: PressableScale(
        pressedScale: 0.97,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 112),
          decoration: BoxDecoration(
            color: navy ? null : AppColors.accentSurface,
            gradient: navy ? AppColors.headerGradient : null,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: navy ? null : Border.all(color: AppColors.accentLight, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              if (navy) const Positioned.fill(child: RuledPaper(marginFromRight: 28)),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: navy
                                ? AppColors.glassOnNavy
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Icon(
                            icon,
                            size: 18,
                            color: navy ? AppColors.accent : AppColors.accentDark,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: navy ? AppColors.accent : AppColors.accentDark,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      eyebrow.toUpperCase(),
                      style: AppTextStyles.eyebrow.copyWith(
                        color: navy
                            ? AppColors.textOnPrimary.withValues(alpha: 0.6)
                            : AppColors.accentDark,
                        fontSize: 9.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      title,
                      style: AppTextStyles.labelLg.copyWith(
                        color: fg,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
