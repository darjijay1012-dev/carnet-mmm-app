import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/product.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_list_group.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_sticky_bar.dart';
import '../../../../core/widgets/hh_stepper.dart';
import '../../../../core/widgets/network_image_widget.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_intercept_sheet.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../profile/presentation/providers/wishlist_provider.dart';
import '../../data/reviews_repository.dart';
import '../../domain/product_models.dart';
import '../providers/products_providers.dart';
import '../../../../core/widgets/morph_button.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  String _variant = '';
  int _qty = 1;
  bool _isBuying = false;

  /// Add to cart tells its own story: busy circle → "Added" → back.
  MorphState _addState = MorphState.idle;
  bool? _wishOverride;
  final ScrollController _scroll = ScrollController();

  /// 0 → 1 as the photo scrolls away; drives the frosted title bar.
  final ValueNotifier<double> _barReveal = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _barReveal.dispose();
    super.dispose();
  }

  void _onScroll() {
    final w = MediaQuery.sizeOf(context).width;
    final threshold = w * 0.78;
    _barReveal.value = ((_scroll.offset - threshold) / 56).clamp(0.0, 1.0);
  }

  /// Resolves the currently-selected variant name to its full option (with id
  /// and price) from the loaded detail, so the cart gets a real variantId.
  ProductVariantOption? _selectedVariant(ProductDetail detail) {
    if (_variant.isEmpty) return null;
    for (final v in detail.variants) {
      if (v.name == _variant) return v;
    }
    return null;
  }

  /// "Buy Now": add the selected product/variant to the cart, then jump
  /// straight to the cart so the user can check out.
  Future<void> _buyNow(ProductDetail detail) async {
    if (_isBuying) return;
    setState(() => _isBuying = true);
    final sel = _selectedVariant(detail);
    final res = await ref.read(cartProvider.notifier).addProduct(
          detail.card,
          variantId: sel?.id,
          variantLabel: sel?.name ?? (_variant.isNotEmpty ? _variant : null),
          unitPrice: sel?.salePrice,
          qty: _qty,
        );
    if (!mounted) return;
    setState(() => _isBuying = false);
    res.fold(
      (failure) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          backgroundColor: AppColors.error,
          content: Text(failure.message),
        )),
      (_) => context.go(AppRoutes.cart),
    );
  }

  /// Adds the selected variant and quantity straight to the cart. The
  /// button itself is the confirmation — it draws in to a spinner, opens
  /// back out green with a tick, and the bag badge ticks up — so nothing
  /// needs to pop over the page.
  Future<void> _addToCart(ProductDetail detail) async {
    if (_addState != MorphState.idle) return;
    final sel = _selectedVariant(detail);
    setState(() => _addState = MorphState.busy);
    final res = await ref.read(cartProvider.notifier).addProduct(
          detail.card,
          variantId: sel?.id,
          variantLabel: sel?.name ?? (_variant.isNotEmpty ? _variant : null),
          unitPrice: sel?.salePrice,
          qty: _qty,
        );
    if (!mounted) return;
    res.fold(
      (failure) {
        setState(() => _addState = MorphState.idle);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            backgroundColor: AppColors.error,
            content: Text(failure.message),
          ));
      },
      (_) {
        setState(() => _addState = MorphState.done);
        Future.delayed(const Duration(milliseconds: 1600), () {
          if (mounted) setState(() => _addState = MorphState.idle);
        });
      },
    );
  }

  bool _isWished() {
    if (_wishOverride != null) return _wishOverride!;
    final list = ref.watch(wishlistProvider).valueOrNull ?? const <Product>[];
    return list.any((p) => p.id == widget.productId);
  }

  Future<void> _toggleWish() async {
    if (!ref.read(authProvider).isAuthenticated) {
      final ok = await AuthInterceptSheet.show(
        context,
        heading: 'Sign in to save items',
      );
      if (!ok || !mounted) return;
    }
    final wished = _isWished();
    HapticFeedback.lightImpact();
    setState(() => _wishOverride = !wished);
    final notifier = ref.read(wishlistProvider.notifier);
    final res = wished
        ? await notifier.remove(widget.productId)
        : await notifier.add(widget.productId);
    if (!mounted) return;
    setState(() => _wishOverride = null);
    res.fold(
      (f) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(f.message))),
      (_) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(wished ? 'Removed from wishlist' : 'Saved to wishlist'),
          duration: const Duration(seconds: 2),
        )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = productDetailProvider(widget.productId);
    final detailAsync = ref.watch(provider);
    final detail = detailAsync.valueOrNull;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.surface,
        extendBody: true,
        bottomNavigationBar: detail == null ? null : _buyBar(detail),
        body: Stack(
          children: [
            AsyncStateView<ProductDetail>(
              value: detailAsync,
              onRetry: () => ref.invalidate(provider),
              loading: (_) => const _DetailSkeleton(),
              data: (detail) => _content(context, detail),
            ),
            _topBar(context, detail),
          ],
        ),
      ),
    );
  }

  /// Back, wishlist and cart float over the photo as glass buttons; once the
  /// photo scrolls away a frosted bar with the product name fades in behind
  /// them.
  Widget _topBar(BuildContext context, ProductDetail? detail) {
    final top = MediaQuery.paddingOf(context).top;
    final cartCount = ref.watch(cartItemCountProvider);
    final wished = _isWished();
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ValueListenableBuilder<double>(
        valueListenable: _barReveal,
        builder: (context, t, _) {
          final row = Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              top + AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                const HhBackButton(glass: true),
                Expanded(
                  child: Opacity(
                    opacity: t,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Text(
                        detail?.card.displayTitle ?? '',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelLg.copyWith(fontSize: 15),
                      ),
                    ),
                  ),
                ),
                GlassIconButton(
                  key: const Key('product_detail_wishlist_btn'),
                  icon: wished
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  iconColor: wished ? AppColors.error : null,
                  semanticLabel: wished ? 'Remove from wishlist' : 'Save to wishlist',
                  onTap: _toggleWish,
                ),
                const SizedBox(width: AppSpacing.sm),
                GlassIconButton(
                  key: const Key('product_detail_cart_btn'),
                  icon: Icons.shopping_bag_outlined,
                  badge: cartCount,
                  semanticLabel: 'Cart',
                  onTap: () => context.go(AppRoutes.cart),
                ),
              ],
            ),
          );
          if (t == 0) return row;
          return Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: t,
                    child: const Glass(
                      tone: GlassTone.light,
                      color: AppColors.glassCanvas,
                      border: false,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppColors.divider),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              row,
            ],
          );
        },
      ),
    );
  }

  Widget _buyBar(ProductDetail detail) {
    final sel = _selectedVariant(detail);
    final stock = sel?.stock ?? detail.card.stock;
    final outOfStock = stock <= 0;
    return HhStickyBar(
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: AppButton(
              key: const Key('product_detail_buy_now_btn'),
              label: 'Buy now',
              variant: AppButtonVariant.secondary,
              isLoading: _isBuying,
              onTap: outOfStock ? null : () => _buyNow(detail),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 3,
            child: MorphButton(
              key: const Key('product_detail_add_to_cart_btn'),
              label: outOfStock ? 'Out of stock' : 'Add to cart',
              doneLabel: 'Added to cart',
              leadingIcon:
                  outOfStock ? null : const Icon(Icons.shopping_bag_outlined),
              state: _addState,
              onTap: outOfStock ? null : () => _addToCart(detail),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, ProductDetail detail) {
    final p = detail.card;
    // Default the selected variant to the first available option once loaded.
    if (_variant.isEmpty && p.variants.isNotEmpty) {
      _variant = p.variants.first;
    }
    // The cart prices and stock-checks the selected variant
    // (cart.service.js: `variant?.salePrice ?? product.salePrice`), so show
    // the same numbers here.
    final sel = _selectedVariant(detail);
    final price = sel?.salePrice ?? p.salePrice;
    final stock = sel?.stock ?? p.stock;
    final stockState = stock <= 0
        ? StockState.outOfStock
        : (stock <= 5 ? StockState.low : StockState.inStock);
    final discountPercent =
        p.mrp > price ? (((p.mrp - price) / p.mrp) * 100).round() : 0;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    var i = 0; // stagger index for the sheet's sections
    Widget section(Widget child) => Reveal(index: i++, delay: 120.ms, child: child);

    return RevealScope(
      child: CustomScrollView(
        controller: _scroll,
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _Gallery(product: p)),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -AppSpacing.xxl),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppRadius.sheet),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.xxl,
                  AppSpacing.gutter,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    section(_TitleBlock(
                      product: p,
                      price: price,
                      discountPercent: discountPercent,
                    )),
                    const SizedBox(height: AppSpacing.md),
                    section(_StockLine(state: stockState, stock: stock)),
                    if (p.variants.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxl),
                      section(_VariantPicker(
                        variants: p.variants,
                        options: detail.variants,
                        selected: _variant,
                        // Reset qty: the new variant may have less stock.
                        onSelect: (v) => setState(() {
                          _variant = v;
                          _qty = 1;
                        }),
                      )),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    section(Row(
                      children: [
                        Text('Quantity', style: AppTextStyles.labelLg),
                        const Spacer(),
                        HhStepper(
                          key: const Key('product_detail_qty_stepper'),
                          value: _qty,
                          // Capped at the selected variant's stock and the
                          // API's 99 per line; it used to grow unbounded
                          // and Buy Now then failed on the server.
                          onIncrement: () => setState(() => _qty =
                              (_qty + 1).clamp(1, stock.clamp(1, 99))),
                          onDecrement: () =>
                              setState(() => _qty = (_qty - 1).clamp(1, 99)),
                        ),
                      ],
                    )),
                    const SizedBox(height: AppSpacing.lg),
                    section(_Promises(detail: detail)),
                    if (detail.features.isNotEmpty) ...[
                      const _SectionTitle('Highlights'),
                      section(_Highlights(features: detail.features)),
                    ],
                    const _SectionTitle('Description'),
                    section(_Description(text: detail.description)),
                    if (detail.specifications.isNotEmpty) ...[
                      const _SectionTitle('Details'),
                      Column(
                        children: [
                          for (var s = 0; s < detail.specifications.length; s++)
                            HhKeyValueRow(
                              label: detail.specifications[s].key,
                              value: detail.specifications[s].value,
                              divider: s < detail.specifications.length - 1,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                        ],
                      ),
                    ],
                    _Reviews(productId: widget.productId),
                  ],
                ),
              ),
            ),
          ),
          if (detail.relatedProducts.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  0,
                  AppSpacing.gutter,
                  AppSpacing.md,
                ),
                child: Text('You may also like', style: _sectionStyle),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 262,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutter,
                  ),
                  itemCount: detail.relatedProducts.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.md + 2),
                  itemBuilder: (_, i) {
                    final rp = detail.relatedProducts[i];
                    return SizedBox(
                      width: 148,
                      child: ProductCard(
                        product: rp,
                        onTap: () =>
                            context.push('${AppRoutes.product}/${rp.id}'),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
          SliverToBoxAdapter(child: SizedBox(height: bottomPad + 110)),
        ],
      ),
    );
  }
}

/// Section headings inside the product sheet.
TextStyle get _sectionStyle => AppTextStyles.titleLg.copyWith(fontSize: 17);

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xxxl - 4,
        bottom: AppSpacing.md,
      ),
      child: Text(text, style: _sectionStyle),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sheet sections
// ─────────────────────────────────────────────────────────────────────────────

class _TitleBlock extends StatelessWidget {
  final Product product;
  final num price;
  final int discountPercent;
  const _TitleBlock({
    required this.product,
    required this.price,
    required this.discountPercent,
  });

  @override
  Widget build(BuildContext context) {
    final p = product;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          p.brand.toUpperCase(),
          style: AppTextStyles.eyebrow.copyWith(
            color: AppColors.accentDark,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                p.displayTitle,
                style: AppTextStyles.displayMd.copyWith(fontSize: 22),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AnimatedSwitcher(
                  duration: AppMotion.base,
                  transitionBuilder: (c, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(a),
                      child: c,
                    ),
                  ),
                  child: Text(
                    CurrencyFormatter.format(price),
                    key: ValueKey(price),
                    style: AppTextStyles.priceLg,
                  ),
                ),
                if (discountPercent > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    CurrencyFormatter.format(p.mrp),
                    style: AppTextStyles.priceStrikethrough,
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm + 2),
        Row(
          children: [
            // A rating with no reviews behind it ("4.2 (0 ratings)")
            // contradicted itself; say so instead.
            if (p.reviewCount == 0)
              Text(
                'No ratings yet',
                style: AppTextStyles.bodySm.copyWith(fontSize: 12.5),
              )
            else ...[
              _Stars(rating: p.rating, size: 15),
              const SizedBox(width: 6),
              Text(
                p.rating.toStringAsFixed(1),
                style: AppTextStyles.labelMd.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
              Text(
                ' · ${p.reviewCount} ${p.reviewCount == 1 ? 'rating' : 'ratings'}',
                style: AppTextStyles.bodySm.copyWith(fontSize: 12.5),
              ),
            ],
            const Spacer(),
            if (discountPercent > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.successSurface,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  'Save $discountPercent%',
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 11,
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Availability line under the price: reassures when stock is healthy, creates
/// urgency when it is low, and is the signal that disables the CTAs when the
/// product cannot be bought.
class _StockLine extends StatelessWidget {
  final StockState state;
  final int stock;
  const _StockLine({required this.state, required this.stock});

  @override
  Widget build(BuildContext context) {
    final (label, fg) = switch (state) {
      StockState.inStock => ('In stock, ready to ship', AppColors.success),
      StockState.low => (
          stock == 1 ? 'Only 1 left — order soon' : 'Only $stock left — order soon',
          AppColors.warningDark,
        ),
      StockState.outOfStock => ('Out of stock', AppColors.error),
    };
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: fg,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: fg.withValues(alpha: 0.4), blurRadius: 6)],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: AppTextStyles.labelMd.copyWith(
            fontSize: 12.5,
            color: fg,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _VariantPicker extends StatelessWidget {
  final List<String> variants;
  final List<ProductVariantOption> options;
  final String selected;
  final ValueChanged<String> onSelect;
  const _VariantPicker({
    required this.variants,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  int? _stockOf(String name) {
    for (final o in options) {
      if (o.name == name) return o.stock;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Select type', style: AppTextStyles.labelLg),
              TextSpan(
                text: '  ·  $selected',
                style: AppTextStyles.bodyMd.copyWith(fontSize: 13.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (var vi = 0; vi < variants.length; vi++)
              _VariantTile(
                key: Key('product_detail_variant_${vi}_chip'),
                label: variants[vi],
                selected: selected == variants[vi],
                soldOut: (_stockOf(variants[vi]) ?? 1) <= 0,
                onTap: () => onSelect(variants[vi]),
              ),
          ],
        ),
      ],
    );
  }
}

class _VariantTile extends StatelessWidget {
  final String label;
  final bool selected;
  final bool soldOut;
  final VoidCallback onTap;
  const _VariantTile({
    super.key,
    required this.label,
    required this.selected,
    required this.soldOut,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: soldOut ? '$label, sold out' : label,
      child: PressableScale(
        onTap: onTap,
        haptic: true,
        pressedScale: 0.94,
        child: AnimatedContainer(
          duration: AppMotion.base,
          curve: AppMotion.emphasized,
          constraints: const BoxConstraints(minWidth: 46, minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.inkButton : null,
            color: selected
                ? null
                : soldOut
                    ? AppColors.surface
                    : AppColors.background,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : soldOut
                      ? AppColors.divider
                      : Colors.transparent,
            ),
            boxShadow: selected ? AppShadows.cta : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.labelLg.copyWith(
              fontSize: 13,
              color: selected
                  ? AppColors.textOnPrimary
                  : soldOut
                      ? AppColors.textTertiary
                      : AppColors.textPrimary,
              decoration: soldOut ? TextDecoration.lineThrough : null,
              decorationColor: AppColors.textTertiary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Free-delivery threshold and the return window, as the store configures
/// them.
class _Promises extends StatelessWidget {
  final ProductDetail detail;
  const _Promises({required this.detail});

  @override
  Widget build(BuildContext context) {
    final lines = <(IconData, String)>[
      if (detail.freeShippingAt > 0)
        (
          Icons.local_shipping_outlined,
          'Free delivery on orders over ${CurrencyFormatter.format(detail.freeShippingAt)}',
        ),
      if (detail.returnPolicyDays > 0)
        (
          Icons.autorenew_rounded,
          'Easy returns within ${detail.returnPolicyDays} days of delivery',
        ),
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines.length; i++) ...[
          if (i > 0) const SizedBox(height: 6),
          Row(
            children: [
              Icon(lines[i].$1, size: 15, color: AppColors.textTertiary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  lines[i].$2,
                  style: AppTextStyles.bodySm.copyWith(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Highlights extends StatelessWidget {
  final List<String> features;
  const _Highlights({required this.features});

  static const _icons = <IconData>[
    Icons.bolt_rounded,
    Icons.eco_outlined,
    Icons.straighten_rounded,
    Icons.verified_outlined,
    Icons.palette_outlined,
    Icons.auto_stories_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        physics: const BouncingScrollPhysics(),
        itemCount: features.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm + 2),
        itemBuilder: (_, i) => Container(
          width: 112,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _icons[i % _icons.length],
                  size: 15,
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),
              Text(
                features[i],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelMd.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Description extends StatefulWidget {
  final String? text;
  const _Description({this.text});

  @override
  State<_Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<_Description> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final text = widget.text?.trim().isNotEmpty == true
        ? widget.text!.trim()
        : 'No description available for this product.';
    final style = AppTextStyles.bodyMd.copyWith(fontSize: 14, height: 1.65);
    return LayoutBuilder(
      builder: (context, c) {
        final tp = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: 4,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: c.maxWidth);
        final overflows = tp.didExceedMaxLines;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: AppMotion.base,
              curve: AppMotion.emphasized,
              alignment: Alignment.topCenter,
              child: Text(
                text,
                style: style,
                maxLines: _expanded ? null : 4,
                overflow: _expanded ? null : TextOverflow.fade,
              ),
            ),
            if (overflows)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Text(
                    _expanded ? 'Show less' : 'Read more',
                    style: AppTextStyles.labelLg.copyWith(
                      fontSize: 13,
                      color: AppColors.accentDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Gallery
// ─────────────────────────────────────────────────────────────────────────────

class _Gallery extends StatefulWidget {
  final Product product;
  const _Gallery({required this.product});

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final PageController _controller = PageController();
  int _current = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openViewer() => Navigator.of(context).push(PageRouteBuilder(
        opaque: false,
        transitionDuration: AppMotion.base,
        reverseTransitionDuration: AppMotion.base,
        pageBuilder: (_, a, _) => FadeTransition(
          opacity: a,
          child: _GalleryViewer(product: widget.product, initialIndex: _current),
        ),
      ));

  @override
  Widget build(BuildContext context) {
    final images = widget.product.images;

    // The first photo is the one that flew in from the grid (see
    // ProductCard.hero); it lands here and the rest page in beside it.
    Widget first(Widget child) => Hero(
          tag: productHeroTag(widget.product.id),
          transitionOnUserGestures: true,
          child: child,
        );
    final stage = images.isEmpty
        // No S3 images (e.g. demo products) → styled placeholder.
        ? first(HhProductPlaceholder(
            label: widget.product.imageLabel,
            variant: widget.product.imageVariant,
            assetPath: widget.product.assetPath,
            imageUrl: widget.product.imageUrl,
            borderRadius: BorderRadius.zero,
          ))
        : PageView.builder(
            controller: _controller,
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (_, i) {
              final img = AppNetworkImage(url: images[i], fit: BoxFit.cover);
              return i == 0 ? first(img) : img;
            },
          );

    return AspectRatio(
      aspectRatio: 1 / 1.02,
      child: GestureDetector(
        onTap: _openViewer,
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.stage),
          child: Stack(
            fit: StackFit.expand,
            children: [
              stage,
              // Soft fade at the bottom so the sheet edge sits cleanly.
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 80,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0x14000000)],
                      ),
                    ),
                  ),
                ),
              ),
              if (images.length > 1)
                Positioned(
                  bottom: AppSpacing.xxl + AppSpacing.lg,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Glass(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(images.length, (i) {
                          final active = i == _current;
                          return AnimatedContainer(
                            duration: AppMotion.base,
                            curve: AppMotion.emphasized,
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            height: 6,
                            width: active ? 18 : 6,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.primary
                                  : AppColors.primary.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(AppRadius.full),
                            ),
                          );
                        }),
                      ),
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

class _GalleryViewer extends StatefulWidget {
  final Product product;
  final int initialIndex;
  const _GalleryViewer({required this.product, this.initialIndex = 0});

  @override
  State<_GalleryViewer> createState() => _GalleryViewerState();
}

class _GalleryViewerState extends State<_GalleryViewer> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.product.images;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primaryDeep,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: images.isEmpty
                        ? HhProductPlaceholder(
                            label: widget.product.imageLabel,
                            variant: widget.product.imageVariant,
                            assetPath: widget.product.assetPath,
                            imageUrl: widget.product.imageUrl,
                            borderRadius:
                                BorderRadius.circular(AppRadius.xxl),
                          )
                        : PageView.builder(
                            controller: _controller,
                            itemCount: images.length,
                            onPageChanged: (i) => setState(() => _index = i),
                            itemBuilder: (_, i) => InteractiveViewer(
                              maxScale: 4,
                              child: AppNetworkImage(
                                url: images[i],
                                fit: BoxFit.contain,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.xxl),
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              Positioned(
                top: AppSpacing.sm,
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                child: Row(
                  children: [
                    GlassIconButton(
                      icon: Icons.close_rounded,
                      tone: GlassTone.onNavy,
                      semanticLabel: 'Close',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    if (images.length > 1)
                      Glass(
                        tone: GlassTone.onNavy,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Text(
                          '${_index + 1} / ${images.length}',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 12.5,
                            color: AppColors.textOnPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (images.length > 1)
                Positioned(
                  bottom: AppSpacing.xxxl,
                  left: 0,
                  right: 0,
                  child: SizedBox(
                    height: 60,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      itemCount: images.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (_, i) {
                        final active = i == _index;
                        return GestureDetector(
                          key: Key('product_detail_thumb_$i'),
                          onTap: () => _controller.animateToPage(
                            i,
                            duration: AppMotion.base,
                            curve: AppMotion.emphasized,
                          ),
                          child: AnimatedContainer(
                            duration: AppMotion.base,
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: active
                                    ? AppColors.accent
                                    : Colors.white.withValues(alpha: 0.12),
                                width: 2,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: AppNetworkImage(
                              url: images[i],
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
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

// ─────────────────────────────────────────────────────────────────────────────
// Reviews
// ─────────────────────────────────────────────────────────────────────────────

class _Stars extends StatelessWidget {
  final double rating;
  final double size;
  const _Stars({required this.rating, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Icon(
            Icons.star_rounded,
            size: size,
            color: i < rating.round() ? AppColors.accent : AppColors.stroke,
          ),
      ],
    );
  }
}

class _Reviews extends ConsumerWidget {
  final String productId;
  const _Reviews({required this.productId});

  String _fmtDate(DateTime? d) {
    if (d == null) return '';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(productReviewsProvider(productId));
    final page = reviewsAsync.valueOrNull;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.xxxl - 4,
              bottom: AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(child: Text('Reviews', style: _sectionStyle)),
                if (page != null && page.total > 0) ...[
                  const Icon(Icons.star_rounded, size: 16, color: AppColors.accent),
                  const SizedBox(width: 3),
                  Text(
                    page.averageRating.toStringAsFixed(1),
                    style: AppTextStyles.labelLg.copyWith(fontSize: 13.5),
                  ),
                  Text(
                    ' · ${page.total}',
                    style: AppTextStyles.bodySm.copyWith(fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
          reviewsAsync.when(
            loading: () => const Column(
              children: [
                HhShimmerBox(height: 96, borderRadius: BorderRadius.all(Radius.circular(16))),
                SizedBox(height: AppSpacing.sm),
                HhShimmerBox(height: 96, borderRadius: BorderRadius.all(Radius.circular(16))),
              ],
            ),
            error: (_, _) => Text(
              'Could not load reviews right now.',
              style: AppTextStyles.bodySm.copyWith(fontSize: 12.5),
            ),
            data: (page) {
              if (page.total == 0 && page.items.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.background),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.rate_review_outlined,
                        color: AppColors.textTertiary,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'No reviews yet. Be the first to review this product.',
                          style: AppTextStyles.bodySm.copyWith(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _summary(page),
                  for (final r in page.items) ...[
                    const SizedBox(height: AppSpacing.sm + 2),
                    _ReviewCard(
                      name: r.authorName,
                      rating: r.rating,
                      date: _fmtDate(r.createdAt),
                      text: r.body ?? r.title ?? '',
                      verified: r.verifiedBuyer,
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _summary(ReviewsPage page) {
    final total = page.total;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.background),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                page.averageRating.toStringAsFixed(1),
                style: AppTextStyles.priceXl.copyWith(fontSize: 32),
              ),
              const SizedBox(height: 2),
              _Stars(rating: page.averageRating, size: 13),
              const SizedBox(height: 4),
              Text(
                '$total ${total == 1 ? 'review' : 'reviews'}',
                style: AppTextStyles.bodySm.copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Column(
              children: [
                for (var s = 5; s >= 1; s--)
                  Builder(builder: (_) {
                    final count = page.ratingBreakdown[s] ?? 0;
                    final frac = total > 0 ? count / total : 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.5),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 12,
                            child: Text(
                              '$s',
                              style: AppTextStyles.labelMd.copyWith(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.full),
                              child: SizedBox(
                                height: 6,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    const ColoredBox(color: AppColors.surfaceVariant),
                                    TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 0, end: frac.clamp(0.0, 1.0)),
                                      duration: AppMotion.slow,
                                      curve: AppMotion.emphasized,
                                      builder: (_, v, _) => FractionallySizedBox(
                                        alignment: Alignment.centerLeft,
                                        widthFactor: v,
                                        child: const ColoredBox(color: AppColors.accent),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 30,
                            child: Text(
                              '${(frac * 100).round()}%',
                              style: AppTextStyles.bodySm.copyWith(fontSize: 10.5),
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final String name;
  final int rating;
  final String date;
  final String text;
  final bool verified;
  const _ReviewCard({
    required this.name,
    required this.rating,
    required this.date,
    required this.text,
    this.verified = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.background),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Stars(rating: rating.toDouble(), size: 13),
              const Spacer(),
              if (date.isNotEmpty)
                Text(date, style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
            ],
          ),
          if (text.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              text,
              style: AppTextStyles.bodyMd.copyWith(
                fontSize: 13.5,
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (verified) ...[
                const SizedBox(width: 6),
                const Icon(Icons.verified_rounded, size: 14, color: AppColors.success),
                const SizedBox(width: 3),
                Text(
                  'Verified buyer',
                  style: AppTextStyles.bodySm.copyWith(
                    fontSize: 11,
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HhShimmerBox(width: w, height: w, borderRadius: BorderRadius.zero),
          const Padding(
            padding: EdgeInsets.all(AppSpacing.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HhShimmerBox(width: 70, height: 10),
                SizedBox(height: 12),
                HhShimmerBox(width: 240, height: 22),
                SizedBox(height: 10),
                HhShimmerBox(width: 140, height: 14),
                SizedBox(height: 28),
                HhShimmerBox(width: double.infinity, height: 44),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
