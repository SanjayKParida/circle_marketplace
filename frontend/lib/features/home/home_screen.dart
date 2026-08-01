import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/layout/responsive.dart';
import '../../features/favorites/favorites_provider.dart';
import '../../shared/models/listing.dart';
import '../../shared/widgets/async_body.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/listing_card.dart';
import '../../shared/widgets/shimmer_box.dart';
import 'home_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  static const _debounceDuration = Duration(milliseconds: 400);

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _tabs.dispose();
    super.dispose();
  }

  void _onSearchChanged(String raw) {
    _debounce?.cancel();
    setState(() {}); // refresh suffix (clear vs idle)
    _debounce = Timer(_debounceDuration, () {
      final trimmed = raw.trim();
      ref
          .read(homeListingsProvider.notifier)
          .setSearch(trimmed.isEmpty ? null : trimmed);
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchCtrl.clear();
    setState(() {});
    ref.read(homeListingsProvider.notifier).setSearch(null);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeListingsProvider);
    final favorites = ref.watch(favoritesProvider);
    final columns = Responsive.listingColumns(context);
    final aspect = Responsive.listingAspectRatio(context);
    final maxWidth = Responsive.contentMaxWidth(context);
    final pad = Responsive.pagePadding(context, bottom: 100, top: 8);

    final latest = state.listings;
    final favorited =
        state.catalog.where((l) => favorites.contains(l.id)).toList();
    final recommended = _recommended(state.catalog, favorites);

    final showInitialSkeleton =
        state.isLoading && state.listings.isEmpty && !state.hasActiveSearch;
    final showFatalError =
        state.error != null && state.listings.isEmpty && !state.hasActiveSearch;
    final showMarketplaceEmpty = !state.isLoading &&
        !state.hasActiveSearch &&
        state.listings.isEmpty &&
        state.error == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Circle'),
        actions: [
          IconButton(
            tooltip: 'Admin',
            onPressed: () => context.push('/admin'),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Latest'),
            Tab(text: 'Favorites'),
            Tab(text: 'Recommended'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/sell'),
        icon: const Icon(Icons.add),
        label: const Text('Sell'),
      ),
      body: showInitialSkeleton
          ? const ListingGridSkeleton()
          : showFatalError
              ? ErrorView(
                  message: state.error.toString(),
                  onRetry: () =>
                      ref.read(homeListingsProvider.notifier).load(),
                )
              : showMarketplaceEmpty
                  ? EmptyState(
                      icon: Icons.storefront_outlined,
                      title: 'No listings yet',
                      subtitle:
                          'Be the first to sell something in Circle Marketplace.',
                      actionLabel: 'Create your first listing',
                      onAction: () => context.push('/sell'),
                    )
                  : Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxWidth),
                        child: Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                pad.left,
                                12,
                                pad.right,
                                4,
                              ),
                              child: _SearchField(
                                controller: _searchCtrl,
                                isSearching: state.isSearching,
                                onChanged: _onSearchChanged,
                                onClear: _clearSearch,
                              ),
                            ),
                            Expanded(
                              child: TabBarView(
                                controller: _tabs,
                                children: [
                                  _ListingsPane(
                                    listings: latest,
                                    columns: columns,
                                    aspect: aspect,
                                    pad: pad,
                                    emptyTitle: state.hasActiveSearch
                                        ? 'No listings found for'
                                        : 'No listings yet',
                                    emptySubtitle: state.hasActiveSearch
                                        ? '“${state.search}”\nTry another keyword.'
                                        : null,
                                    emptyIcon: state.hasActiveSearch
                                        ? Icons.search_rounded
                                        : Icons.inbox_outlined,
                                    onRefresh: () => ref
                                        .read(homeListingsProvider.notifier)
                                        .load(),
                                    onLoadMore: () => ref
                                        .read(homeListingsProvider.notifier)
                                        .loadMore(),
                                    isLoadingMore: state.isLoadingMore,
                                  ),
                                  _ListingsPane(
                                    listings: favorited,
                                    columns: columns,
                                    aspect: aspect,
                                    pad: pad,
                                    emptyTitle: 'No favorites yet',
                                    emptySubtitle:
                                        'Tap the heart on a listing to save it here.',
                                    onRefresh: () => ref
                                        .read(homeListingsProvider.notifier)
                                        .load(),
                                    paginated: false,
                                  ),
                                  _ListingsPane(
                                    listings: recommended,
                                    columns: columns,
                                    aspect: aspect,
                                    pad: pad,
                                    emptyTitle: favorites.isEmpty
                                        ? 'Heart a few listings to personalize this'
                                        : 'No recommendations yet',
                                    onRefresh: () => ref
                                        .read(homeListingsProvider.notifier)
                                        .load(),
                                    paginated: false,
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

  List<Listing> _recommended(List<Listing> all, Set<String> favIds) {
    if (all.isEmpty) return const [];
    if (favIds.isEmpty) {
      final copy = [...all]..sort((a, b) => a.price.compareTo(b.price));
      final mid = copy.length ~/ 3;
      return copy.skip(mid).take(8).toList();
    }
    final favCategories = all
        .where((l) => favIds.contains(l.id))
        .map((l) => l.categoryId)
        .toSet();
    final similar = all
        .where(
          (l) =>
              !favIds.contains(l.id) && favCategories.contains(l.categoryId),
        )
        .toList();
    if (similar.isNotEmpty) return similar.take(8).toList();
    return all.where((l) => !favIds.contains(l.id)).take(8).toList();
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.isSearching,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool isSearching;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final hasText = controller.text.isNotEmpty;

    Widget? suffix;
    if (isSearching) {
      suffix = const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    } else if (hasText) {
      suffix = IconButton(
        tooltip: 'Clear',
        onPressed: onClear,
        icon: const Icon(Icons.close),
      );
    }

    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search title, seller or category',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: suffix,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}

class _ListingsPane extends StatelessWidget {
  const _ListingsPane({
    required this.listings,
    required this.columns,
    required this.aspect,
    required this.pad,
    required this.emptyTitle,
    required this.onRefresh,
    this.emptySubtitle,
    this.emptyIcon = Icons.inbox_outlined,
    this.onLoadMore,
    this.isLoadingMore = false,
    this.paginated = true,
  });

  final List<Listing> listings;
  final int columns;
  final double aspect;
  final EdgeInsets pad;
  final String emptyTitle;
  final String? emptySubtitle;
  final IconData emptyIcon;
  final Future<void> Function() onRefresh;
  final VoidCallback? onLoadMore;
  final bool isLoadingMore;
  final bool paginated;

  @override
  Widget build(BuildContext context) {
    if (listings.isEmpty) {
      return EmptyState(
        icon: emptyIcon,
        title: emptyTitle,
        subtitle: emptySubtitle ?? 'Pull to refresh or create a listing.',
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (!paginated || onLoadMore == null) return false;
          if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
            onLoadMore!();
          }
          return false;
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                pad.left - 4,
                12,
                pad.right - 4,
                pad.bottom,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: aspect,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= listings.length) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    return ListingCard(listing: listings[index]);
                  },
                  childCount:
                      listings.length + (paginated && isLoadingMore ? 1 : 0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
