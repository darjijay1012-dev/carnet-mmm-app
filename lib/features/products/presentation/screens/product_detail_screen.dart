import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/product.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_chip.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_stepper.dart';
import '../../../../core/widgets/network_image_widget.dart';
import '../../../../core/widgets/product_card.dart';
import '../widgets/add_to_cart_sheet.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String _variant = 'Single Line';
  int _qty = 1;
  String _activeTab = 'Description';

  Product get _product =>
      DemoProducts.all.firstWhere((p) => p.id == widget.productId,
          orElse: () => DemoProducts.all.first);

  @override
  Widget build(BuildContext context) {
    final p = _product;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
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
                          '${p.brand} ${p.name}',
                          style: AppTextStyles.titleLg.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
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
                              '(${p.reviewCount > 0 ? p.reviewCount : 124} ratings)',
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
                              CurrencyFormatter.format(p.salePrice),
                              style: AppTextStyles.priceXl,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              '${CurrencyFormatter.format(p.mrp)} MRP',
                              style: AppTextStyles.priceStrikethrough
                                  .copyWith(fontSize: 14),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            if (p.mrp > p.salePrice)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.successSurface,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.xs),
                                ),
                                child: Text(
                                  '${p.discountPercent}% OFF',
                                  style: AppTextStyles.labelMd.copyWith(
                                    fontSize: 11,
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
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
                                  onTap: () => setState(() => _variant = p.variants[vi]),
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
                              onIncrement: () => setState(() => _qty++),
                              onDecrement: () =>
                                  setState(() => _qty = (_qty - 1).clamp(1, 99)),
                            ),
                          ],
                        ),
                        if (p.stock < 20) ...[
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded,
                                  size: 14, color: AppColors.warning),
                              const SizedBox(width: 6),
                              Text(
                                'Only ${p.stock} left in stock',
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
                        Text(
                          'Premium quality A5 spiral notebook with 200 pages of 70 GSM smooth, ink-friendly paper. Single-line ruling, perforated tear-off edges, and a sturdy spiral binding that lies flat for comfortable writing.',
                          style: AppTextStyles.bodyMd.copyWith(
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          crossAxisSpacing: AppSpacing.sm + 2,
                          mainAxisSpacing: AppSpacing.sm + 2,
                          childAspectRatio: 3.4,
                          children: const [
                            _FeatureChip(label: '200 Pages', icon: Icons.article_outlined),
                            _FeatureChip(label: '70 GSM Paper', icon: Icons.check_rounded),
                            _FeatureChip(label: 'A5 Size', icon: Icons.book_outlined),
                            _FeatureChip(label: 'Spiral Bound', icon: Icons.autorenew_rounded),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxl),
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
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 280,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
                    itemCount: 3,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.md),
                    itemBuilder: (_, i) => SizedBox(
                      width: 150,
                      child: ProductCard(
                        product: DemoProducts.all[(i + 1) % DemoProducts.all.length],
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: const _Reviews()),
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            child: Row(
              children: [
                HhBackButton(
                  circle: true,
                  background: AppColors.surface.withOpacity(0.95),
                ),
                const Spacer(),
                HhIconButton(
                  icon: Icons.share_outlined,
                  circle: true,
                  shadow: true,
                  background: AppColors.surface.withOpacity(0.95),
                  iconSize: 16,
                ),
                const SizedBox(width: 8),
                HhIconButton(
                  icon: Icons.favorite,
                  color: AppColors.error,
                  circle: true,
                  shadow: true,
                  background: AppColors.surface.withOpacity(0.95),
                  iconSize: 16,
                ),
              ],
            ),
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
                        label: 'Add to Cart',
                        variant: AppButtonVariant.secondary,
                        onTap: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => AddToCartSheet(product: p),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppButton(
                        key: const Key('product_detail_buy_now_btn'),
                        label: 'Buy Now',
                        onTap: () => context.push(AppRoutes.addressSelect),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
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

class _Reviews extends StatelessWidget {
  const _Reviews();

  static const _reviews = [
    ('Riya M.', 5, '12 May 2026',
        "Excellent quality! Paper is smooth and pens don't bleed through. Will buy again."),
    ('Aman S.', 4, '8 May 2026',
        'Good notebook for the price. Spiral binding is sturdy.'),
  ];

  @override
  Widget build(BuildContext context) {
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
          Container(
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              children: [
                Column(
                  children: [
                    Text('4.2',
                        style: AppTextStyles.displayMd
                            .copyWith(fontSize: 28, letterSpacing: -0.5)),
                    const _Stars(rating: 4),
                    const SizedBox(height: 2),
                    Text('124 reviews',
                        style: AppTextStyles.bodySm.copyWith(fontSize: 10)),
                  ],
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    children: [
                      for (var s = 5; s >= 1; s--)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              SizedBox(width: 10, child: Text('$s', style: AppTextStyles.bodySm.copyWith(fontSize: 11))),
                              const Icon(Icons.star_rounded, size: 12, color: AppColors.accent),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Container(
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: AppColors.divider,
                                    borderRadius: BorderRadius.circular(AppRadius.full),
                                  ),
                                  child: FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor:
                                        [0.68, 0.22, 0.06, 0.02, 0.02][5 - s],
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
                                  '${([68, 22, 6, 2, 2][5 - s])}%',
                                  style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                                  textAlign: TextAlign.end,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final r in _reviews) ...[
            _ReviewItem(name: r.$1, rating: r.$2, date: r.$3, text: r.$4),
            const Divider(color: Color(0xFFEFEEEA), height: 1),
          ],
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
  const _ReviewItem({
    required this.name,
    required this.rating,
    required this.date,
    required this.text,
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
                  name[0],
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
                      Text(date,
                          style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
                      Text(' · ',
                          style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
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
