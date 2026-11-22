import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/product.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_chip.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_stepper.dart';
import '../../../../core/widgets/network_image_widget.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../data/reviews_repository.dart';
import '../../domain/product_models.dart';
import '../providers/products_providers.dart';
import '../widgets/add_to_cart_sheet.dart';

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
  String _activeTab = 'Description';
  bool _isBuying = false;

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
          behavior: SnackBarBehavior.floating,
          content: Text(
            failure.message,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.textOnPrimary),
          ),
        )),
      (_) => context.go(AppRoutes.cart),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = productDetailProvider(widget.productId);
    final detailAsync = ref.watch(provider);
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          AsyncStateView<ProductDetail>(
            value: detailAsync,
            onRetry: () => ref.invalidate(provider),
            loading: (_) =>
                const Center(child: CircularProgressIndicator(color: AppColors.primary)),
            data: (detail) => _content(context, detail),
          ),
          _floatingControls(context),
        ],
      ),
    );
  }

  Widget _floatingControls(BuildContext context) {
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 8,
      left: AppSpacing.lg,
      right: AppSpacing.lg,
      child: Row(
        children: [
          HhBackButton(
            circle: true,
            background: AppColors.surface.withOpacity(0.95),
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
    final outOfStock = stockState == StockState.outOfStock;
    final discountPercent =
        p.mrp > price ? (((p.mrp - price) / p.mrp) * 100).round() : 0;
    return Stack(
      children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _Gallery(product: p)),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -16),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.vertical(
                          top: Radius.circular(AppRadius.sheet)),
                    ),
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg,
                        AppSpacing.xl, AppSpacing.lg, AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.brand.toUpperCase(),
                          style: AppTextStyles.bodySm.copyWith(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          p.displayTitle,
                          style: AppTextStyles.titleLg.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        // A rating with no reviews behind it ("4.2 (0
                        // ratings)") contradicted itself; say so instead.
                        if (p.reviewCount == 0)
                          Text(
                            'No ratings yet',
                            style: AppTextStyles.bodyMd.copyWith(
                              fontSize: 13,
                              color: AppColors.textTertiary,
                            ),
                          )
                        else
                        Row(
                          children: [
                            _Stars(rating: p.rating),
                            const SizedBox(width: AppSpacing.xs + 2),
                            Text(
                              p.rating.toStringAsFixed(1),
                              style: AppTextStyles.labelMd.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '(${p.reviewCount} ${p.reviewCount == 1 ? 'rating' : 'ratings'})',
                              style: AppTextStyles.bodyMd.copyWith(
                                fontSize: 13,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              CurrencyFormatter.format(price),
                              style: AppTextStyles.priceXl,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              '${CurrencyFormatter.format(p.mrp)} MRP',
                              style: AppTextStyles.priceStrikethrough
                                  .copyWith(fontSize: 14),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            if (discountPercent > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.successSurface,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.xs),
                                ),
                                child: Text(
                                  '$discountPercent% OFF',
                                  style: AppTextStyles.labelMd.copyWith(
                                    fontSize: 11,
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _StockBadge(state: stockState, stock: stock),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.xl),
                          child: Divider(),
                        ),
                        if (p.variants.isNotEmpty) ...[
                          Text('Select Type',
                              style: AppTextStyles.titleMd.copyWith(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              for (var vi = 0; vi < p.variants.length; vi++)
                                HhChip(
                                  key: Key('product_detail_variant_${vi}_chip'),
                                  label: p.variants[vi],
                                  variant: _variant == p.variants[vi]
                                      ? HhChipVariant.active
                                      : HhChipVariant.outline,
                                  // Reset qty: the new variant may have less stock.
                                  onTap: () => setState(() {
                                    _variant = p.variants[vi];
                                    _qty = 1;
                                  }),
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Quantity',
                                style: AppTextStyles.titleMd.copyWith(
                                    fontSize: 14, fontWeight: FontWeight.w600)),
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
                        ),
                        if (stock > 0 && stock < 20) ...[
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded,
                                  size: 14, color: AppColors.warning),
                              const SizedBox(width: 6),
                              Text(
                                'Only $stock left in stock',
                                style: AppTextStyles.labelMd.copyWith(
                                  fontSize: 12,
                                  color: AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const Padding(
                          padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.xl),
                          child: Divider(),
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius:
                                BorderRadius.circular(AppRadius.full),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final tab in ['Description', 'Specifications'])
                                GestureDetector(
                                  key: Key('product_detail_${tab.toLowerCase()}_tab'),
                                  onTap: () =>
                                      setState(() => _activeTab = tab),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: _activeTab == tab
                                          ? AppColors.primary
                                          : Colors.transparent,
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.full),
                                    ),
                                    child: Text(
                                      tab,
                                      style: AppTextStyles.labelMd.copyWith(
                                        fontSize: 12,
                                        color: _activeTab == tab
                                            ? AppColors.textOnPrimary
                                            : AppColors.textSecondary,
                                        fontWeight: _activeTab == tab
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _tabContent(detail),
                        const SizedBox(height: AppSpacing.xxl),
                        if (detail.relatedProducts.isNotEmpty)
                          Text(
                            'You May Also Like',
                            style: AppTextStyles.titleMd.copyWith(
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (detail.relatedProducts.isNotEmpty)
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 280,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
                      itemCount: detail.relatedProducts.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: AppSpacing.md),
                      itemBuilder: (_, i) {
                        final rp = detail.relatedProducts[i];
                        return SizedBox(
                          width: 150,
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
              SliverToBoxAdapter(child: _Reviews(productId: widget.productId)),
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(
                      top: BorderSide(
                          color: AppColors.divider, width: 1)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        key: const Key('product_detail_add_to_cart_btn'),
                        label: outOfStock ? 'Out of Stock' : 'Add to Cart',
                        variant: AppButtonVariant.secondary,
                        onTap: outOfStock
                            ? null
                            : () {
                          final sel = _selectedVariant(detail);
                          showModalBottomSheet<bool>(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => AddToCartSheet(
                              product: p,
                              variantId: sel?.id,
                              variantLabel: sel?.name ??
                                  (_variant.isNotEmpty ? _variant : null),
                              unitPrice: sel?.salePrice,
                              stock: sel?.stock,
                              initialQty: _qty,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppButton(
                        key: const Key('product_detail_buy_now_btn'),
                        label: 'Buy Now',
                        isLoading: _isBuying,
                        onTap: outOfStock ? null : () => _buyNow(detail),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
  }

  /// Description / Specifications tab body, driven by [ProductDetail].
  Widget _tabContent(ProductDetail detail) {
    if (_activeTab == 'Specifications') {
      if (detail.specifications.isEmpty) {
        return Text(
          'No specifications available for this product.',
          style: AppTextStyles.bodyMd.copyWith(fontSize: 14, height: 1.6),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final spec in detail.specifications)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      spec.key,
                      style: AppTextStyles.bodyMd.copyWith(
                        fontSize: 13,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      spec.value,
                      style: AppTextStyles.bodyMd.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }

    // Description tab: description text + feature chips (if any).
    final featureIcons = <IconData>[
      Icons.check_rounded,
      Icons.article_outlined,
      Icons.book_outlined,
      Icons.autorenew_rounded,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          detail.description?.trim().isNotEmpty == true
              ? detail.description!
              : 'No description available for this product.',
          style: AppTextStyles.bodyMd.copyWith(fontSize: 14, height: 1.6),
        ),
        if (detail.features.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.sm + 2,
            mainAxisSpacing: AppSpacing.sm + 2,
            childAspectRatio: 3.4,
            children: [
              for (var i = 0; i < detail.features.length; i++)
                _FeatureChip(
                  label: detail.features[i],
                  icon: featureIcons[i % featureIcons.length],
                ),
            ],
          ),
        ],
      ],
    );
  }
}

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

  void _openViewer() => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) =>
            _GalleryViewer(product: widget.product, initialIndex: _current),
      ));

  @override
  Widget build(BuildContext context) {
    final images = widget.product.images;

    return AspectRatio(
      aspectRatio: 1,
      child: GestureDetector(
        onTap: _openViewer,
        child: Stack(
          children: [
            // No S3 images (e.g. demo products) → styled placeholder.
            if (images.isEmpty)
              HhProductPlaceholder(
                label: '${widget.product.imageLabel} — HERO',
                variant: widget.product.imageVariant,
                assetPath: widget.product.assetPath,
                borderRadius: BorderRadius.zero,
                labelFontSize: 12,
              )
            else
              PageView.builder(
                controller: _controller,
                itemCount: images.length,
                onPageChanged: (i) => setState(() => _current = i),
                itemBuilder: (_, i) => AppNetworkImage(
                  url: images[i],
                  fit: BoxFit.cover,
                ),
              ),
            if (images.length > 1) ...[
              Positioned(
                top: 70,
                right: AppSpacing.lg,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    '${_current + 1}/${images.length}',
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.textOnPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: AppSpacing.xl,
                left: 0,
                right: 0,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(images.length, (i) {
                      final active = i == _current;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                        height: 6,
                        width: active ? 18 : 6,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.primary
                              : AppColors.primary.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  final double rating;
  const _Stars({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Icon(
            Icons.star_rounded,
            size: 14,
            color: i < rating.floor() ? AppColors.accent : AppColors.divider,
          ),
      ],
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _FeatureChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 16, color: AppColors.accent),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              label,
              style:
                  AppTextStyles.labelMd.copyWith(fontSize: 12, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Customer Reviews',
              style: AppTextStyles.titleMd
                  .copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.md),
          reviewsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary)),
            ),
            error: (_, __) => Text(
              'Could not load reviews right now.',
              style: AppTextStyles.bodySm.copyWith(fontSize: 12),
            ),
            data: (page) {
              if (page.total == 0 && page.items.isEmpty) {
                return Text(
                  'No reviews yet. Be the first to review this product.',
                  style: AppTextStyles.bodySm.copyWith(fontSize: 12),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _summary(page),
                  const SizedBox(height: AppSpacing.md),
                  for (final r in page.items) ...[
                    _ReviewItem(
                      name: r.authorName,
                      rating: r.rating,
                      date: _fmtDate(r.createdAt),
                      text: r.body ?? r.title ?? '',
                      verified: r.verifiedBuyer,
                    ),
                    const Divider(color: Color(0xFFEFEEEA), height: 1),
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
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(page.averageRating.toStringAsFixed(1),
                  style: AppTextStyles.displayMd
                      .copyWith(fontSize: 28, letterSpacing: -0.5)),
              _Stars(rating: page.averageRating.roundToDouble()),
              const SizedBox(height: 2),
              Text('$total reviews',
                  style: AppTextStyles.bodySm.copyWith(fontSize: 10)),
            ],
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              children: [
                for (var s = 5; s >= 1; s--)
                  Builder(builder: (_) {
                    final count = page.ratingBreakdown[s] ?? 0;
                    final frac = total > 0 ? count / total : 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          SizedBox(
                              width: 10,
                              child: Text('$s',
                                  style: AppTextStyles.bodySm
                                      .copyWith(fontSize: 11))),
                          const Icon(Icons.star_rounded,
                              size: 12, color: AppColors.accent),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Container(
                              height: 5,
                              decoration: BoxDecoration(
                                color: AppColors.divider,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.full),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: frac.clamp(0.0, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.full),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${(frac * 100).round()}%',
                              style: AppTextStyles.bodySm.copyWith(fontSize: 11),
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

class _ReviewItem extends StatelessWidget {
  final String name;
  final int rating;
  final String date;
  final String text;
  final bool verified;
  const _ReviewItem({
    required this.name,
    required this.rating,
    required this.date,
    required this.text,
    this.verified = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.textOnPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: AppTextStyles.labelMd.copyWith(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  Row(
                    children: [
                      if (date.isNotEmpty)
                        Text(date,
                            style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
                      if (date.isNotEmpty && verified)
                        Text(' · ',
                            style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
                      if (verified)
                        Text(
                          '✓ Verified Purchase',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 11,
                            color: AppColors.success,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  for (var i = 0; i < 5; i++)
                    Icon(Icons.star_rounded,
                        size: 13,
                        color:
                            i < rating ? AppColors.accent : AppColors.divider),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(text,
              style: AppTextStyles.bodyMd.copyWith(fontSize: 13, height: 1.5)),
        ],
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

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1C),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: images.isEmpty
                      ? HhProductPlaceholder(
                          label: 'PRODUCT IMAGE — DETAIL VIEW',
                          variant: widget.product.imageVariant,
                          assetPath: widget.product.assetPath,
                          labelFontSize: 11,
                        )
                      : PageView.builder(
                          controller: _controller,
                          itemCount: images.length,
                          onPageChanged: (i) => setState(() => _index = i),
                          itemBuilder: (_, i) => AppNetworkImage(
                            url: images[i],
                            fit: BoxFit.contain,
                            borderRadius:
                                BorderRadius.circular(AppRadius.lg),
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
                  HhIconButton(
                    icon: Icons.arrow_back_rounded,
                    circle: true,
                    background:
                        AppColors.textOnPrimary.withOpacity(0.12),
                    color: AppColors.textOnPrimary,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  if (images.length > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.textOnPrimary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        '${_index + 1} / ${images.length}',
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 12,
                          color: AppColors.textOnPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  HhIconButton(
                    icon: Icons.share_outlined,
                    circle: true,
                    background:
                        AppColors.textOnPrimary.withOpacity(0.12),
                    color: AppColors.textOnPrimary,
                    iconSize: 16,
                  ),
                ],
              ),
            ),
            if (images.length > 1)
              Positioned(
                bottom: AppSpacing.huge,
                left: 0,
                right: 0,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(images.length, (i) {
                      final active = i == _index;
                      return GestureDetector(
                        key: Key('product_detail_thumb_$i'),
                        onTap: () => _controller.animateToPage(
                          i,
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOut,
                        ),
                        child: Container(
                          width: 56,
                          height: 56,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            border: Border.all(
                              color: active
                                  ? AppColors.accent
                                  : Colors.transparent,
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
                    }),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


/// Availability line under the price: reassures when stock is healthy, creates
/// urgency when it is low, and is the signal that disables the CTAs when the
/// product cannot be bought.
class _StockBadge extends StatelessWidget {
  final StockState state;
  final int stock;
  const _StockBadge({required this.state, required this.stock});

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg, icon) = switch (state) {
      StockState.inStock => (
          'In stock',
          AppColors.success,
          AppColors.successSurface,
          Icons.check_circle_outline_rounded,
        ),
      StockState.low => (
          stock == 1 ? 'Only 1 left' : 'Only $stock left',
          AppColors.warning,
          AppColors.warningSurface,
          Icons.bolt_rounded,
        ),
      StockState.outOfStock => (
          'Out of stock',
          AppColors.error,
          AppColors.errorSurface,
          Icons.remove_shopping_cart_outlined,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              fontSize: 12,
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
