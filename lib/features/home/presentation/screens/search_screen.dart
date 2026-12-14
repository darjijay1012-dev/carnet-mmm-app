import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_category_tile.dart';
import '../../../../core/widgets/hh_chip.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../../core/widgets/ruled_paper.dart';
import '../../../categories/domain/category_models.dart';
import '../../../categories/presentation/providers/categories_providers.dart';
import '../../../categories/presentation/screens/categories_screen.dart'
    show categoryIcon, categoryTint, openCategory;
import '../../data/search_repository.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final q = _controller.text.trim();
      if (q != _query) setState(() => _query = q);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _runSearch(String term) {
    final q = term.trim();
    if (q.isEmpty) return;
    context.push('${AppRoutes.searchResults}?q=${Uri.encodeQueryComponent(q)}');
  }

  /// Puts [term] in the field so it can be refined before searching.
  void _fill(String term) {
    _controller.value = TextEditingValue(
      text: term,
      selection: TextSelection.collapsed(offset: term.length),
    );
  }

  void _cancel() {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final recent = ref.watch(recentSearchesProvider).valueOrNull ?? const [];
    final trending = ref.watch(trendingSearchesProvider).valueOrNull ?? const [];
    final categories =
        ref.watch(categoriesListProvider).valueOrNull ?? const [];
    final top = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        // The sheet is lifted over the header, so the canvas shows beneath it.
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            // Navy header with the field and Cancel, as on Home.
            DecoratedBox(
              decoration: const BoxDecoration(gradient: AppColors.headerGradient),
              child: Stack(
                children: [
                  const Positioned.fill(child: RuledPaper()),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      top + AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.xl + AppSpacing.xxl,
                    ),
                    child: Row(
                      children: [
                        Expanded(child: _field()),
                        TextButton(
                          key: const Key('search_backButton'),
                          onPressed: _cancel,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textOnPrimary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: AppTextStyles.labelLg.copyWith(
                              color: AppColors.textOnPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // The paper sheet, overlapping the header.
            Expanded(
              child: Transform.translate(
                offset: const Offset(0, -AppSpacing.xxl),
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppRadius.sheet),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: AnimatedSwitcher(
                    duration: AppMotion.base,
                    switchInCurve: AppMotion.emphasized,
                    switchOutCurve: AppMotion.exit,
                    child: _query.isEmpty
                        ? KeyedSubtree(
                            key: const ValueKey('idle'),
                            child: _Idle(
                              recent: recent,
                              trending: trending,
                              categories: categories,
                              onSearch: _runSearch,
                              onFill: _fill,
                              onClear: () => ref
                                  .read(recentSearchesProvider.notifier)
                                  .clear(),
                            ),
                          )
                        : KeyedSubtree(
                            key: const ValueKey('typing'),
                            child: _Suggestions(
                              query: _query,
                              recent: recent,
                              trending: trending,
                              categories: categories,
                              onSearch: _runSearch,
                              onFill: _fill,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field() {
    return Container(
      height: 50,
      padding: const EdgeInsets.only(left: AppSpacing.lg, right: 4),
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
          const Icon(Icons.search_rounded, size: 21, color: AppColors.textTertiary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: TextField(
              key: const Key('search_input_field'),
              controller: _controller,
              autofocus: true,
              autofillHints: const <String>[],
              textInputAction: TextInputAction.search,
              cursorColor: AppColors.primary,
              style: AppTextStyles.bodyLg.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                filled: false,
                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
                hintText: 'Search notebooks, pens, art…',
                hintStyle: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
              onSubmitted: _runSearch,
            ),
          ),
          AnimatedSwitcher(
            duration: AppMotion.fast,
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: _query.isEmpty
                ? const SizedBox(width: 8, key: ValueKey('none'))
                : Semantics(
                    key: const ValueKey('clear'),
                    button: true,
                    label: 'Clear search',
                    child: PressableScale(
                      pressedScale: 0.85,
                      onTap: _controller.clear,
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceVariant,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Empty field: recent searches, trending terms and category shortcuts.
class _Idle extends StatelessWidget {
  final List<String> recent;
  final List<String> trending;
  final List<CategoryItem> categories;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onFill;
  final VoidCallback onClear;

  const _Idle({
    required this.recent,
    required this.trending,
    required this.categories,
    required this.onSearch,
    required this.onFill,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final shownCats = categories.length > 8 ? 8 : categories.length;
    var i = 0;
    return RevealScope(
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          0,
          AppSpacing.xl,
          0,
          MediaQuery.paddingOf(context).bottom + AppSpacing.xxl,
        ),
        children: [
          if (recent.isNotEmpty) ...[
            _Heading(
              'Recent searches',
              action: TextButton(
                key: const Key('search_clear_all_btn'),
                onPressed: onClear,
                child: Text(
                  'Clear',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.accentDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
            for (var ri = 0; ri < recent.length; ri++)
              Reveal(
                index: i++,
                child: _TermRow(
                  key: Key('search_recent_${ri}_chip'),
                  icon: Icons.history_rounded,
                  text: recent[ri],
                  onTap: () => onSearch(recent[ri]),
                  onFill: () => onFill(recent[ri]),
                ),
              ),
          ],
          if (trending.isNotEmpty) ...[
            const _Heading('Trending now'),
            Reveal(
              index: i++,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (var ti = 0; ti < trending.length; ti++)
                      HhChip(
                        key: Key('search_trending_${ti}_chip'),
                        label: trending[ti],
                        variant: HhChipVariant.outline,
                        leadingIcon: Icons.trending_up_rounded,
                        onTap: () => onSearch(trending[ti]),
                      ),
                  ],
                ),
              ),
            ),
          ],
          if (categories.isNotEmpty) ...[
            const _Heading('Browse categories'),
            Reveal(
              index: i++,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 0.74,
                  children: [
                    for (var ci = 0; ci < shownCats; ci++)
                      Center(
                        child: HhCategoryChip(
                          key: Key('search_category_${ci}_chip'),
                          label: categories[ci].name,
                          icon: categoryIcon(categories[ci].name),
                          tint: categoryTint(categories[ci].tint, ci),
                          size: 58,
                          onTap: () => openCategory(context, categories[ci]),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// While typing: a "search for" row, then matching recent and trending
/// terms and categories, with the typed part set in bold.
class _Suggestions extends StatelessWidget {
  final String query;
  final List<String> recent;
  final List<String> trending;
  final List<CategoryItem> categories;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onFill;

  const _Suggestions({
    required this.query,
    required this.recent,
    required this.trending,
    required this.categories,
    required this.onSearch,
    required this.onFill,
  });

  @override
  Widget build(BuildContext context) {
    final q = query.toLowerCase();
    final seen = <String>{q};
    final terms = <String>[
      for (final t in [...recent, ...trending])
        if (t.toLowerCase().contains(q) && seen.add(t.toLowerCase())) t,
    ];
    final cats = [
      for (final c in categories)
        if (c.name.toLowerCase().contains(q)) c,
    ];
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        0,
        AppSpacing.lg,
        0,
        MediaQuery.paddingOf(context).bottom + AppSpacing.xxl,
      ),
      children: [
        const _Heading('Suggestions'),
        _TermRow(
          key: const Key('search_submit_row'),
          icon: Icons.search_rounded,
          text: query,
          query: query,
          prefix: 'Search for ',
          emphasizeAll: true,
          onTap: () => onSearch(query),
        ),
        for (final t in terms.take(6))
          _TermRow(
            icon: Icons.search_rounded,
            text: t,
            query: query,
            onTap: () => onSearch(t),
            onFill: () => onFill(t),
          ),
        if (cats.isNotEmpty) ...[
          const _Heading('Categories'),
          for (final c in cats.take(4))
            _TermRow(
              icon: categoryIcon(c.name),
              text: c.name,
              query: query,
              trailingIcon: Icons.chevron_right_rounded,
              onTap: () => openCategory(context, c),
            ),
        ],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;
  final Widget? action;
  const _Heading(this.text, {this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.md,
        action == null ? AppSpacing.gutter : AppSpacing.sm,
        action == null ? AppSpacing.md : 0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: AppTextStyles.titleLg.copyWith(fontSize: 16)),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// One tappable term: a glyph, the text (matched part bold) and an arrow that
/// copies the term into the field.
class _TermRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? query;
  final String? prefix;
  final bool emphasizeAll;
  final VoidCallback onTap;
  final VoidCallback? onFill;
  final IconData? trailingIcon;

  const _TermRow({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
    this.query,
    this.prefix,
    this.emphasizeAll = false,
    this.onFill,
    this.trailingIcon,
  });

  List<InlineSpan> _spans() {
    final base = AppTextStyles.bodyLg.copyWith(
      color: AppColors.textSecondary,
      fontSize: 15,
    );
    final bold = base.copyWith(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w700,
    );
    final spans = <InlineSpan>[
      if (prefix != null) TextSpan(text: prefix, style: base),
    ];
    if (emphasizeAll) {
      spans.add(TextSpan(text: '“$text”', style: bold));
      return spans;
    }
    final q = query?.toLowerCase();
    final at = q == null || q.isEmpty ? -1 : text.toLowerCase().indexOf(q);
    if (at < 0) {
      spans.add(TextSpan(text: text, style: bold.copyWith(fontWeight: FontWeight.w500)));
      return spans;
    }
    spans.addAll([
      TextSpan(text: text.substring(0, at), style: base),
      TextSpan(text: text.substring(at, at + q!.length), style: bold),
      TextSpan(text: text.substring(at + q.length), style: base),
    ]);
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: text,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.md - 1,
            AppSpacing.md,
            AppSpacing.md - 1,
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: AppColors.textTertiary),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Text.rich(
                  TextSpan(children: _spans()),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (onFill != null)
                IconButton(
                  tooltip: 'Edit search',
                  visualDensity: VisualDensity.compact,
                  onPressed: onFill,
                  icon: Transform.rotate(
                    angle: -0.785,
                    child: const Icon(
                      Icons.arrow_upward_rounded,
                      size: 18,
                      color: AppColors.textTertiary,
                    ),
                  ),
                )
              else if (trailingIcon != null)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Icon(trailingIcon, size: 20, color: AppColors.textTertiary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
