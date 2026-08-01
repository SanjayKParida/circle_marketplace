import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/listing.dart';
import '../../../shared/repositories/listing_repository.dart';

class HomeListingsState {
  const HomeListingsState({
    this.listings = const [],
    this.catalog = const [],
    this.page = 1,
    this.totalPages = 0,
    this.total = 0,
    this.search,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isSearching = false,
    this.error,
  });

  /// Latest tab (respects active search).
  final List<Listing> listings;

  /// Unfiltered browse cache for Favorites / Recommended tabs.
  final List<Listing> catalog;

  final int page;
  final int totalPages;
  final int total;
  final String? search;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isSearching;
  final Object? error;

  bool get hasMore => page < totalPages;
  bool get hasActiveSearch => search != null && search!.isNotEmpty;

  HomeListingsState copyWith({
    List<Listing>? listings,
    List<Listing>? catalog,
    int? page,
    int? totalPages,
    int? total,
    String? search,
    bool clearSearch = false,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isSearching,
    Object? error,
    bool clearError = false,
  }) {
    return HomeListingsState(
      listings: listings ?? this.listings,
      catalog: catalog ?? this.catalog,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      total: total ?? this.total,
      search: clearSearch ? null : (search ?? this.search),
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isSearching: isSearching ?? this.isSearching,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class HomeListingsNotifier extends StateNotifier<HomeListingsState> {
  HomeListingsNotifier(this._repo)
      : super(const HomeListingsState(isLoading: true)) {
    load();
  }

  final ListingRepository _repo;

  /// Bumped on every search/load so slower older responses are ignored.
  int _searchRequestId = 0;

  /// Normalize trim/empty → null; full reset + reload when search changes.
  Future<void> setSearch(String? value) async {
    final normalized = value?.trim();
    final next = (normalized == null || normalized.isEmpty) ? null : normalized;
    if (next == state.search) return;

    // Explicit reset before fetching (page / items / hasMore / spinner).
    state = HomeListingsState(
      listings: const [],
      catalog: state.catalog,
      page: 1,
      totalPages: 0,
      total: 0,
      search: next,
      isLoading: false,
      isLoadingMore: false,
      isSearching: true,
    );

    await load(fromSearch: true);
  }

  Future<void> load({bool fromSearch = false}) async {
    final requestId = ++_searchRequestId;
    final searchAtStart = state.search;

    state = state.copyWith(
      isLoading: !fromSearch || state.listings.isEmpty,
      isSearching: fromSearch || state.hasActiveSearch,
      isLoadingMore: false,
      clearError: true,
    );

    try {
      final result = await _repo.list(
        page: 1,
        search: searchAtStart,
      );

      // Stale response — a newer search/load already started.
      if (requestId != _searchRequestId) return;

      final searching = searchAtStart != null;
      state = HomeListingsState(
        listings: result.data,
        catalog: searching ? state.catalog : result.data,
        page: result.page,
        totalPages: result.totalPages,
        total: result.total,
        search: searchAtStart,
        isSearching: false,
      );
    } catch (e) {
      if (requestId != _searchRequestId) return;
      state = state.copyWith(
        isLoading: false,
        isSearching: false,
        error: e,
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore || state.isLoading) return;
    if (state.isSearching) return;

    final requestId = _searchRequestId;
    final searchAtStart = state.search;
    final nextPage = state.page + 1;

    state = state.copyWith(isLoadingMore: true);
    try {
      final result = await _repo.list(
        page: nextPage,
        search: searchAtStart,
      );

      // Ignore if search changed while this page was in flight.
      if (requestId != _searchRequestId || state.search != searchAtStart) {
        return;
      }

      state = state.copyWith(
        listings: [...state.listings, ...result.data],
        catalog: searchAtStart != null
            ? state.catalog
            : [...state.catalog, ...result.data],
        page: result.page,
        totalPages: result.totalPages,
        total: result.total,
        isLoadingMore: false,
      );
    } catch (e) {
      if (requestId != _searchRequestId) return;
      state = state.copyWith(isLoadingMore: false, error: e);
    }
  }
}

final homeListingsProvider =
    StateNotifierProvider<HomeListingsNotifier, HomeListingsState>((ref) {
  return HomeListingsNotifier(ref.watch(listingRepositoryProvider));
});
