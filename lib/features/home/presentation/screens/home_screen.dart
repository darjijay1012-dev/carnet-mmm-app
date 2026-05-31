import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/models/product.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_category_tile.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/carnet_wordmark.dart';
import '../../../../core/widgets/hh_section_header.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_intercept_sheet.dart';
import '../../../cart/presentation/providers/cart_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final Set<String> _wishlist = <String>{};
  bool _authIntentHandled = false;

  static const List<_CategoryData> _categories = [
    _CategoryData('School', Icons.book_outlined, AppColors.tintCream),
    _CategoryData('Office', Icons.description_outlined, AppColors.tintSky),
    _CategoryData('Pens & Pencils', Icons.edit_outlined, AppColors.tintMint),
    _CategoryData('Art & Craft', Icons.palette_outlined, AppColors.tintRose),
    _CategoryData('Computer', Icons.memory_rounded, AppColors.tintLilac),
    _CategoryData('Diaries', Icons.menu_book_outlined, AppColors.tintPeach),
    _CategoryData('Gifting', Icons.card_giftcard_rounded, AppColors.tintSand),
    _CategoryData('Bulk', Icons.inventory_2_outlined, AppColors.tintSage),
  ];

  void _toggle(String id) {
    setState(() {
      _wishlist.contains(id) ? _wishlist.remove(id) : _wishlist.add(id);
    });
  }

  void _onAdd(Product p) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        content: Text(
          '${p.brand} added to cart',
          style: AppTextStyles.bodyMd
              .copyWith(color: AppColors.textOnPrimary),
        ),
      ));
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
      if (!ok || !mounted) return;
      context.push(Uri.decodeQueryComponent(intent));
    });
  }

  @override
  Widget build(BuildContext context) {
    _maybeHandleAuthIntent();
    final cartCount = ref.watch(cartItemCountProvider);
    final isAuthed = ref.watch(authProvider).isAuthenticated;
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
              child: SizedBox(
                height: 110,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSpacing.md),
                  itemBuilder: (_, i) => HhCategoryChip(
                    key: Key('home_category_${i}_chip'),
                    label: _categories[i].label,
                    icon: _categories[i].icon,
                    tint: _categories[i].tint,
                    onTap: () => context.push(AppRoutes.subCategory),
                  ),
                ),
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
            SliverToBoxAdapter(child: _hSellerRow(0)),
            SliverToBoxAdapter(
              child: HhSectionHeader(
                key: const Key('home_new_arrivals_view_all_btn'),
                title: 'New Arrivals ✨',
                actionLabel: 'View All →',
                onAction: () => context.push(AppRoutes.productListing),
              ),
            ),
            SliverToBoxAdapter(child: _hSellerRow(4)),
            const SliverToBoxAdapter(child: _BulkBanner()),
            SliverToBoxAdapter(
              child: HhSectionHeader(
                key: const Key('home_special_offers_view_all_btn'),
                title: 'Special Offers',
                onAction: () => context.push(AppRoutes.offers),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: Responsive.gridColumns(context),
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio:
                      Responsive.isMobile(context) ? 0.62 : 0.72,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, i) {
                    final p = DemoProducts.all.skip(2).toList()[i % 4];
                    return ProductCard(
                      product: p,
                      isWishlisted: _wishlist.contains(p.id),
                      onToggleWishlist: () => _toggle(p.id),
                      onAddToCart: () => _onAdd(p),
                      onTap: () =>
                          context.push('${AppRoutes.product}/${p.id}'),
                    );
                  },
                  childCount: 4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hSellerRow(int startIndex) {
    return SizedBox(
      height: 286,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (_, i) {
          final p = DemoProducts.all[(startIndex + i) % DemoProducts.all.length];
          return SizedBox(
            width: 160,
            child: ProductCard(
              product: p,
              isWishlisted: _wishlist.contains(p.id),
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

class _CategoryData {
  final String label;
  final IconData icon;
  final Color tint;
  const _CategoryData(this.label, this.icon, this.tint);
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
    return Builder(builder: (context) {
      return Container(
        height: 64,
        color: AppColors.surface,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Row(
          children: [
            // Wordmark only (no icon): "Carnet" SemiBold + "MMM" Regular,
            // navy on the light app bar. 28sp / 14sp per brand spec.
            const CarnetWordmark(size: 28, color: AppColors.primary),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 13, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    'Godhra',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 11.5,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Icon(Icons.expand_more_rounded,
                      size: 13, color: AppColors.primary),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            HhIconButton(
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
            HhIconButton(
              key: const Key('home_notifications_btn'),
              icon: Icons.notifications_none_rounded,
              onTap: () => context.push(AppRoutes.notifications),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                HhIconButton(
                  key: const Key('home_cart_icon_btn'),
                  icon: Icons.shopping_cart_outlined,
                  onTap: () => context.go(AppRoutes.cart),
                ),
                if (cartCount > 0)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      constraints: const BoxConstraints(
                          minWidth: 16, minHeight: 16),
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
    });
  }

  @override
  bool shouldRebuild(_TopBarDelegate old) =>
      old.cartCount != cartCount || old.isAuthed != isAuthed;
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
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
                      horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'STUDENT SALE',
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 10,
                          color: AppColors.textOnPrimary.withOpacity(0.65),
                          letterSpacing: 1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Back to School',
                        style: AppTextStyles.displayMd.copyWith(
                          color: AppColors.textOnPrimary,
                          fontSize: 20,
                          letterSpacing: -0.5,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Up to 30% Off',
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
                          borderRadius:
                              BorderRadius.circular(AppRadius.sm),
                          child: InkWell(
                            key: const Key('home_hero_shop_now_btn'),
                            onTap: () {},
                            borderRadius:
                                BorderRadius.circular(AppRadius.sm),
                            child: Center(
                              child: Text(
                                'Shop Now →',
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
          AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, 0),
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
                    'Special pricing on orders over ₹2,000',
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
    );
  }
}
