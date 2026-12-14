import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/product.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../categories/domain/category_models.dart';
import '../../../categories/presentation/providers/categories_providers.dart';
import '../../../products/domain/product_models.dart';
import '../../../products/presentation/providers/products_providers.dart';
import '../../domain/bulk_request_draft.dart';
import 'bulk_widgets.dart';

/// Opens the "Add item" sheet. Resolves to the picked line — a product, a
/// category or a custom item — or null when dismissed.
Future<BulkDraftLine?> showBulkItemPicker(
  BuildContext context, {
  required BulkLineList current,
}) {
  return showModalBottomSheet<BulkDraftLine>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BulkItemPickerSheet(current: current),
  );
}

/// Filters [categories] by a case-insensitive match on the name.
List<CategoryItem> filterCategories(List<CategoryItem> categories, String q) {
  final query = q.trim().toLowerCase();
  if (query.isEmpty) return categories;
  return categories
      .where((c) => c.name.toLowerCase().contains(query))
      .toList();
}

/// The draft line for a catalogue [p] (no price: bulk prices are quoted).
BulkDraftLine bulkLineForProduct(Product p) => BulkDraftLine.product(
      productId: p.id,
      name: p.name,
      brand: p.brand,
      imageUrl: p.imageUrl,
    );

/// The draft line for a whole category.
BulkDraftLine bulkLineForCategory(CategoryItem c) => BulkDraftLine.category(
      categoryId: c.id,
      name: c.name,
      icon: c.icon,
      imageUrl: c.imageUrl,
      tint: c.tint,
    );

/// Product search starts at this many characters.
const int _minSearch = 2;
const Duration _searchDebounce = Duration(milliseconds: 350);
const int _searchLimit = 20;
const int _categoryLimit = 50;

enum _PickerMode { browse, category, custom }

class BulkItemPickerSheet extends ConsumerStatefulWidget {
  final BulkLineList current;
  const BulkItemPickerSheet({super.key, required this.current});

  @override
  ConsumerState<BulkItemPickerSheet> createState() =>
      _BulkItemPickerSheetState();
}

class _BulkItemPickerSheetState extends ConsumerState<BulkItemPickerSheet> {
  final _search = TextEditingController();
  final _custom = TextEditingController();
  final _customKey = GlobalKey<FormState>();
  _PickerMode _mode = _PickerMode.browse;

  // Product search (debounced; stale responses are dropped).
  Timer? _debounce;
  int _searchSeq = 0;
  String _query = '';
  bool _searching = false;
  String? _searchError;
  List<Product> _results = const [];

  // Products of the category opened from "Browse by category".
  CategoryItem? _category;
  Future<ProductPage>? _categoryProducts;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _custom.dispose();
    super.dispose();
  }

  String get _typed => _search.text.trim();

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    final q = _typed;
    if (q.length < _minSearch) {
      _searchSeq++;
      setState(() {
        _query = '';
        _searching = false;
        _searchError = null;
        _results = const [];
      });
      return;
    }
    setState(() {}); // refresh the clear button and the custom-item label
    _debounce = Timer(_searchDebounce, () => _runSearch(q));
  }

  Future<void> _runSearch(String q) async {
    final seq = ++_searchSeq;
    setState(() {
      _query = q;
      _searching = true;
      _searchError = null;
    });
    final res = await ref
        .read(productsRepositoryProvider)
        .listProducts(search: q, limit: _searchLimit);
    if (!mounted || seq != _searchSeq) return;
    setState(() {
      _searching = false;
      res.fold(
        (f) {
          _searchError = f.message;
          _results = const [];
        },
        (page) => _results = page.items,
      );
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchSeq++;
    setState(() {
      _search.clear();
      _query = '';
      _searching = false;
      _searchError = null;
      _results = const [];
    });
  }

  void _openCustom([String prefill = '']) {
    setState(() {
      _mode = _PickerMode.custom;
      if (prefill.trim().isNotEmpty) _custom.text = prefill.trim();
    });
  }

  void _addCustom() {
    if (!(_customKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(BulkDraftLine.custom(_custom.text));
  }

  void _pickProduct(Product p) => Navigator.of(context).pop(bulkLineForProduct(p));

  void _pickCategory(CategoryItem c) =>
      Navigator.of(context).pop(bulkLineForCategory(c));

  void _openCategory(CategoryItem c) {
    FocusScope.of(context).unfocus();
    setState(() {
      _mode = _PickerMode.category;
      _category = c;
      _categoryProducts = _loadCategory(c);
    });
  }

  Future<ProductPage> _loadCategory(CategoryItem c) async {
    final res = await ref
        .read(productsRepositoryProvider)
        .listProducts(category: c.id, limit: _categoryLimit);
    return res.fold((f) => throw f, (page) => page);
  }

  String get _title => switch (_mode) {
        _PickerMode.custom => 'Add a custom item',
        _PickerMode.category => _category?.name ?? 'Category',
        _PickerMode.browse => 'Add item',
      };

  String get _subtitle => switch (_mode) {
        _PickerMode.custom => "Describe what you need — we'll match it for you.",
        _PickerMode.category =>
          'Pick a product, or ask for anything from this category.',
        _PickerMode.browse =>
          'Search our products, browse a category, or describe something specific.',
      };

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.85),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                if (_mode == _PickerMode.category) ...[
                  Semantics(
                    button: true,
                    label: 'Back to categories',
                    child: HhIconButton(
                      key: const Key('bulk_category_back_btn'),
                      icon: Icons.arrow_back_ios_new_rounded,
                      iconSize: 16,
                      onTap: () => setState(() => _mode = _PickerMode.browse),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleLg,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _subtitle,
                        style: AppTextStyles.bodySm.copyWith(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            ...switch (_mode) {
              _PickerMode.custom => [_buildCustom()],
              _PickerMode.category => _buildCategory(),
              _PickerMode.browse => _buildBrowse(),
            },
          ],
        ),
      ),
    );
  }

  Widget _buildCustom() {
    return Padding(
      padding: EdgeInsets.only(
        bottom: AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
      ),
      child: Form(
        key: _customKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              key: const Key('bulk_custom_item_field'),
              label: 'Item',
              hint: 'e.g. A4 printer paper 75 GSM',
              controller: _custom,
              validator: BulkValidators.customName,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              key: const Key('bulk_custom_item_add_btn'),
              label: 'Add item',
              onTap: _addCustom,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Back',
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.medium,
              onTap: () => setState(() => _mode = _PickerMode.browse),
            ),
          ],
        ),
      ),
    );
  }

  // --- Browse: product search, custom item, categories ---------------------

  List<Widget> _buildBrowse() {
    final typed = _typed;
    final searched = _query.isNotEmpty;
    final nothingFound =
        searched && !_searching && _searchError == null && _results.isEmpty;
    final categories = ref.watch(categoriesListProvider);
    final bottom = AppSpacing.lg + MediaQuery.paddingOf(context).bottom;

    return [
      TextField(
        key: const Key('bulk_product_search_field'),
        controller: _search,
        onChanged: _onSearchChanged,
        textInputAction: TextInputAction.search,
        style: AppTextStyles.bodyLg.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: 'Search products',
          fillColor: AppColors.background,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md + 2,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: BorderSide.none,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textTertiary,
            size: 21,
          ),
          suffixIcon: _search.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear',
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: AppColors.textTertiary,
                  onPressed: _clearSearch,
                ),
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      Flexible(
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.only(bottom: bottom),
          children: [
            if (searched || (_searching && typed.length >= _minSearch)) ...[
              const _SectionLabel('Products'),
              if (_searching && _results.isEmpty)
                ..._shimmerRows(3)
              else if (_searchError != null)
                _InlineMessage(
                  _searchError!,
                  actionLabel: 'Retry',
                  onAction: () => _runSearch(_query),
                )
              else if (nothingFound)
                _InlineMessage('No products match "$_query".')
              else
                for (final p in _results) ...[
                  _productRow(p),
                  const Divider(height: 1, indent: 52),
                ],
            ],
            _PickerRow(
              key: const Key('bulk_add_custom_row'),
              leading: const BulkItemIcon(name: '', isCustom: true, size: 40),
              title: nothingFound && typed.length >= BulkLimits.nameMin
                  ? 'Add "$typed" as a custom item'
                  : 'Add a custom item',
              subtitle: 'Not in the catalog? Describe it',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textTertiary,
              ),
              onTap: () => _openCustom(typed),
            ),
            const Divider(height: 1, indent: 52),
            const _SectionLabel('Browse by category'),
            AsyncStateView<List<CategoryItem>>(
              value: categories,
              onRetry: () => ref.invalidate(categoriesListProvider),
              loading: (_) => Column(children: _shimmerRows(5)),
              data: (all) {
                if (all.isEmpty) {
                  return const _InlineMessage('No categories yet.');
                }
                return Column(
                  children: [
                    for (var i = 0; i < all.length; i++) ...[
                      if (i > 0) const Divider(height: 1, indent: 52),
                      _categoryRow(all[i], i),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ];
  }

  Widget _productRow(Product p) {
    final added = widget.current.byKey('prod:${p.id}');
    final brand = p.brand.trim();
    return _PickerRow(
      key: Key('bulk_product_${p.id}_row'),
      leading: BulkItemIcon(
        name: p.name,
        imageUrl: p.imageUrl,
        isProduct: true,
        size: 40,
      ),
      title: p.name,
      subtitle: [
        if (brand.isNotEmpty) brand,
        if (added != null) 'Added · ${added.qty} — tap to add 1 more',
      ].join(' · '),
      trailing: Icon(
        added != null
            ? Icons.check_circle_rounded
            : Icons.add_circle_outline_rounded,
        color: added != null ? AppColors.success : AppColors.primary,
      ),
      onTap: () => _pickProduct(p),
    );
  }

  Widget _categoryRow(CategoryItem c, int index) {
    final added = widget.current.byKey('cat:${c.id}');
    return _PickerRow(
      key: Key('bulk_category_${c.id}_row'),
      leading: BulkItemIcon(
        name: c.name,
        imageUrl: c.imageUrl,
        tint: c.tint,
        index: index,
        size: 40,
      ),
      title: c.name,
      subtitle: added != null
          ? 'Added as category · ${added.qty}'
          : 'Tap to see its products',
      trailing: TextButton(
        key: Key('bulk_category_${c.id}_add'),
        onPressed: () => _pickCategory(c),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          backgroundColor: added != null
              ? AppColors.successSurface
              : AppColors.primarySurface,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          minimumSize: const Size(0, 34),
          shape: const StadiumBorder(),
        ),
        child: Text(
          added != null ? 'Add 1 more' : 'Add as category',
          style: AppTextStyles.labelMd.copyWith(
            fontSize: 12.5,
            color: added != null ? AppColors.success : AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      onTap: () => _openCategory(c),
    );
  }

  // --- One category's products -------------------------------------------

  List<Widget> _buildCategory() {
    final c = _category!;
    final added = widget.current.byKey('cat:${c.id}');
    final bottom = AppSpacing.lg + MediaQuery.paddingOf(context).bottom;
    return [
      Flexible(
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.only(bottom: bottom),
          children: [
            _PickerRow(
              key: Key('bulk_category_${c.id}_as_line'),
              leading: BulkItemIcon(
                name: c.name,
                imageUrl: c.imageUrl,
                tint: c.tint,
                size: 40,
              ),
              title: 'Add as category',
              subtitle: added != null
                  ? 'Added · ${added.qty} — tap to add 1 more'
                  : 'Anything from ${c.name} — we\'ll suggest options',
              trailing: Icon(
                added != null
                    ? Icons.check_circle_rounded
                    : Icons.add_circle_outline_rounded,
                color: added != null ? AppColors.success : AppColors.primary,
              ),
              onTap: () => _pickCategory(c),
            ),
            const Divider(height: 1, indent: 52),
            const _SectionLabel('Products'),
            FutureBuilder<ProductPage>(
              future: _categoryProducts,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return Column(children: _shimmerRows(4));
                }
                if (snap.hasError) {
                  final e = snap.error;
                  return _InlineMessage(
                    e is Failure ? e.message : "Couldn't load products.",
                    actionLabel: 'Retry',
                    onAction: () => setState(
                      () => _categoryProducts = _loadCategory(c),
                    ),
                  );
                }
                final page = snap.data!;
                if (page.items.isEmpty) {
                  return const _InlineMessage(
                    'No products in this category yet.',
                  );
                }
                return Column(
                  children: [
                    for (final p in page.items) ...[
                      _productRow(p),
                      const Divider(height: 1, indent: 52),
                    ],
                    if (page.hasMore)
                      const _InlineMessage(
                        'Showing the first $_categoryLimit — search to find more.',
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _shimmerRows(int n) => List.generate(
        n,
        (_) => const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              HhShimmerBox(
                width: 40,
                height: 40,
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HhShimmerBox(width: 160, height: 12),
                    SizedBox(height: 6),
                    HhShimmerBox(width: 90, height: 10),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
      child: Text(text.toUpperCase(), style: AppTextStyles.eyebrow),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _InlineMessage(this.text, {this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMd.copyWith(fontSize: 13.5),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.accentDark,
              ),
              child: Text(
                actionLabel!,
                style: AppTextStyles.labelLg.copyWith(
                  fontSize: 13,
                  color: AppColors.accentDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  const _PickerRow({
    super.key,
    required this.leading,
    required this.title,
    required this.trailing,
    required this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final sub = subtitle;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            leading,
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelLg.copyWith(fontSize: 14),
                  ),
                  if (sub != null && sub.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            trailing,
          ],
        ),
      ),
    );
  }
}
