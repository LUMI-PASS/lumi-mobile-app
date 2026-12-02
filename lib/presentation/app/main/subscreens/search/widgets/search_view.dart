import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/styles/app_color_scheme.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/data/service/store_review_service.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/home/widgets/home_class_card.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/search/cubit/search_cubit.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/search/cubit/search_state.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/search/widgets/filter_bottom_sheet.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/search/widgets/search_date_chips.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/search/widgets/search_widgets.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/search/widgets/view_switch_button.dart';

/// Discovery / search screen (Figma `Поиск`).
///
/// Header, search field, the two result tabs, the "view on map" row, the
/// result count and a two-column grid of results — or the empty state when a
/// tab has nothing to show.
///
/// Shared by the root bottom-nav tab and the pushed screen; the only
/// difference is the back button, so [onBack] is null on the tab.
class SearchView extends StatefulWidget {
  const SearchView({
    super.key,
    required this.state,
    this.onBack,
    this.autofocusSearch = false,
    this.onMap,
  });

  final SearchBuildable state;

  /// Raises the keyboard on the search field as soon as the screen opens — set
  /// when the user got here by tapping Home's search field.
  final bool autofocusSearch;

  /// Omit on the root tab — there is nothing behind it to go back to.
  final VoidCallback? onBack;

  /// "Карта", bottom right: this same search on the map. Omit on the search
  /// tab, whose own "На карте" shortcut is the way there.
  final VoidCallback? onMap;

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final _scrollController = ScrollController();

  /// A class card carries a provider tag and a price under the photo, so it is
  /// taller than a centre's. Extents are image + gap + info block, as in
  /// [ClassesGridPage].
  static const _classCardExtent = 126.0 + 14.0 + 118.0;
  static const _branchCardExtent = 185.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    // Leaving a search that found something is a good moment to ask about the
    // app: the screen being walked away from showed what they came for. Read
    // from the last build on purpose — a search that ended on the empty state
    // is the opposite of a good moment. See StoreReviewService.
    if (widget.state.classes.isNotEmpty || widget.state.branches.isNotEmpty) {
      unawaited(StoreReviewService.instance.searchFoundSomething());
    }
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  /// Page in the next results once the user is within a screenful of the end.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      context.read<SearchCubit>().loadMore();
    }
  }

  /// What the screen is showing, named at the top.
  ///
  /// A category filter is *not* named here — the removable chip above the map
  /// row already carries it, and repeating it in the title said the same word
  /// twice while implying the screen was locked to that category.
  /// Follows the chips rather than the entry point: arriving from Home's "see
  /// all activities" opens on Mashg'ulotlar and reads as such, but the user can
  /// switch chips from here and the header must not keep claiming the old one.
  ///
  /// The type filter deliberately does NOT rename it. It is a filter over this
  /// list like age or price, and none of those rename the screen either — the
  /// filter badge is what says one is on.
  ///
  /// On the recents screen it names THAT — the screen is not showing "all
  /// activities", it is showing the handful the user looked at last.
  String get _title {
    if (widget.state.showRecents) return 'search_title'.tr();
    return widget.state.activeTab == kSearchTabBranches
        ? 'search_tab_centers'.tr()
        : 'all_activities'.tr();
  }

  Future<void> _openFilter() async {
    final cubit = context.read<SearchCubit>();
    final state = widget.state;
    final result = await FilterBottomSheet.show(
      context,
      // The categories ride IN on the filter and back OUT on the result, so
      // the sheet's grid opens already showing what is narrowing the list.
      // Until now the only way to add one here was to arrive from Home with
      // it: the chips above the results could remove a category but nothing on
      // this screen could pick one.
      initial: (state.filter ?? const FilterResult())
          .copyWith(categories: state.selectedCategories),
      categories: state.categories,
      branches: state.branches,
      // The dates are the chips under the search field here.
      showDate: false,
    );
    if (result == null) return;
    cubit.applyFilter(result, categories: result.categories);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final cubit = context.read<SearchCubit>();
    final state = widget.state;

    // Opened from Home's search field with nothing typed yet: the screen shows
    // what this user last looked for, not a page of the whole catalog.
    final showRecents = state.showRecents;
    final isClasses = state.activeTab != kSearchTabBranches;
    final items = showRecents
        ? state.recentClasses
        : (isClasses ? state.classes : state.branches);

    // The active category filters, shown as removable chips — one per pick,
    // multi-select. A category with no resolved title would render as a bare
    // × — skip it rather than show that.
    final selectedCategories = state.selectedCategories
        .where((c) => (c.title ?? '').isNotEmpty)
        .toList();
    final kind = state.filter?.kind ?? ActivityKind.any;

    // Two columns with a 16pt page margin and an 8pt gutter (Figma).
    final columnWidth = (1.sw - 32.w - 8.w) / 2;

    final onMap = widget.onMap;
    return Scaffold(
      backgroundColor: c.scaffoldBg,
      // Where the map's "Списком" sits, so the switch is in the same place
      // from either side. Not on the recents screen: there is no search yet to
      // put on a map.
      floatingActionButton: onMap == null || showRecents
          ? null
          : ViewSwitchButton.map(onTap: onMap),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            16.verticalSpace,
            SearchTopBar(title: _title, onBack: widget.onBack),
            16.verticalSpace,
            SearchBarRow(
              initialTerm: state.searchTerm,
              onChanged: cubit.setSearchTerm,
              onFilterTap: _openFilter,
              // Less the date: it is set and shown by the chips below, not in
              // the sheet this badge counts for.
              filterCount: cubit.activeFilterCount -
                  ((state.filter?.datePreset ?? DatePreset.none) ==
                          DatePreset.none
                      ? 0
                      : 1),
              autofocus: widget.autofocusSearch,
            ),
            12.verticalSpace,
            SearchDateChips(
              filter: state.filter ?? const FilterResult(),
              onChanged: (f) => cubit.applyFilter(f),
            ),
            // The recents screen carries none of the result furniture: there
            // are no tabs to switch, no total to count and no map to plot —
            // those all describe a search that has not been made yet.
            if (showRecents) ...[
              24.verticalSpace,
              _RecentHeader(onClear: cubit.clearRecents),
              14.verticalSpace,
            ] else ...[
              // No Activities / Centres chips: the screen lists activities
              // (and courses, by filter) and nothing else. Centres are on the
              // map, one row below. The cubit still knows both tabs — the map
              // loads the centres one — so the list simply never leaves the
              // first.
              // The kind rides in the same row as the categories: opened from
              // Home's "Входит в подписку", the list must say it is narrowed
              // to what the pack buys, and one tap lifts it.
              if (selectedCategories.isNotEmpty ||
                  kind != ActivityKind.any) ...[
                16.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: [
                      if (kind != ActivityKind.any)
                        SearchCategoryChip(
                          label: kind.label,
                          onRemove: () => cubit.applyFilter(
                            state.filter?.copyWith(kind: ActivityKind.any),
                          ),
                        ),
                      for (final cat in selectedCategories)
                        SearchCategoryChip(
                          label: cat.title ?? '',
                          onRemove: () => cubit.toggleCategory(cat),
                        ),
                    ],
                  ),
                ),
              ],
              // No "view on map" row: the map is a shortcut on the search tab
              // this screen is opened from. The count is not here either — it
              // scrolls away with the results it counts, as the first thing
              // in the list.
              20.verticalSpace,
            ],
            Expanded(
              child: Builder(
                builder: (context) {
                  final grid = SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8.w,
                    mainAxisSpacing: 14.h,
                    mainAxisExtent: (isClasses || showRecents
                            ? _classCardExtent
                            : _branchCardExtent)
                        .h,
                  );
                  final padding = EdgeInsets.fromLTRB(
                    16.w,
                    0,
                    16.w,
                    MediaQuery.of(context).padding.bottom + 24.h,
                  );

                  if (showRecents) {
                    return GridView.builder(
                      controller: _scrollController,
                      padding: padding,
                      physics: const AlwaysScrollableScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      gridDelegate: grid,
                      itemCount: state.recentClasses.length,
                      itemBuilder: (context, index) {
                        final model = state.recentClasses[index];
                        return HomeCourseCard(
                          key: ValueKey(model.id ?? index),
                          homClass: model,
                          width: double.infinity,
                          margin: EdgeInsets.zero,
                          // Re-opening one moves it back to the front, so the
                          // list stays ordered by what the user actually keeps
                          // coming back to.
                          onOpen: () => cubit.rememberRecent(model),
                        );
                      },
                    );
                  }
                  if (state.isLoading) {
                    return GridView.builder(
                      padding: padding,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: grid,
                      itemCount: 6,
                      itemBuilder: (_, __) => _CardSkeleton(c: c),
                    );
                  }
                  // One search, one list: the activities lead and the centres
                  // whose name matched follow, all in the same grid. A centre
                  // is a result like any other — it is told apart by its tag,
                  // not by living in a section of its own.
                  //
                  // Activities first because they are what the search is for:
                  // with the centres in front, "zoopark" opened on a centre
                  // and the zoo itself sat second.
                  //
                  // The server pages the two as one list (`centres=after`), so
                  // [state.branches] only fills once the activities have run
                  // out and simply follows them here.
                  final centres = state.branches;
                  if (items.isEmpty && centres.isEmpty) {
                    return const SearchEmptyView();
                  }
                  final classCount = state.classes.length;

                  return RefreshIndicator(
                    onRefresh: cubit.refresh,
                    child: CustomScrollView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        SliverToBoxAdapter(
                          // Everything the grid can reach: every matching
                          // activity, plus the centres at the end of it —
                          // counted before they have paged in.
                          child: SearchCountRow(
                            count: cubit.resultCount + cubit.centresCount,
                          ),
                        ),
                        SliverToBoxAdapter(child: 14.verticalSpace),
                        SliverPadding(
                          padding: padding,
                          sliver: SliverGrid.builder(
                            gridDelegate: grid,
                            itemCount: classCount + centres.length,
                            itemBuilder: (context, index) {
                              if (index >= classCount) {
                                final branch = centres[index - classCount];
                                return SearchBranchCard(
                                  key: ValueKey('centre-${branch.id ?? index}'),
                                  branch: branch,
                                  width: columnWidth,
                                  tag: 'search_centre_tag'.tr(),
                                );
                              }
                              final model = state.classes[index];
                              return HomeCourseCard(
                                key: ValueKey(model.id ?? index),
                                homClass: model,
                                width: double.infinity,
                                margin: EdgeInsets.zero,
                                // What the user opens from a search IS the
                                // search, as far as this screen is concerned —
                                // it is what greets them next time (see
                                // [showRecents]).
                                onOpen: () => cubit.rememberRecent(model),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            if (state.isLoadingMore)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Center(
                  child: SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Placeholder tile shown while the first page of results loads — matches the
/// skeleton the see-all grids use.
class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton({required this.c});

  final AppColorScheme c;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12.r),
      ),
    );
  }
}

/// "Recent searches" + the control that empties them.
class _RecentHeader extends StatelessWidget {
  const _RecentHeader({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'recent_searches'.tr(),
              style: AppText.semibold16.copyWith(color: c.textPrimary),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClear,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
              child: Text(
                'recent_clear'.tr(),
                style: AppText.medium13.copyWith(color: c.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
