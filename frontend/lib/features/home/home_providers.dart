import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/listing.dart';
import '../../../shared/repositories/listing_repository.dart';

class HomeListingsState {
  const HomeListingsState({
    this.listings = const [],
    this.page = 1,
    this.totalPages = 0,
    this.total = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  final List<Listing> listings;
  final int page;
  final int totalPages;
  final int total;
  final bool isLoading;
  final bool isLoadingMore;
  final Object? error;

  bool get hasMore => page < totalPages;

  HomeListingsState copyWith({
    List<Listing>? listings,
    int? page,
    int? totalPages,
    int? total,
    bool? isLoading,
    bool? isLoadingMore,
    Object? error,
    bool clearError = false,
  }) {
    return HomeListingsState(
      listings: listings ?? this.listings,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      total: total ?? this.total,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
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

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _repo.list(page: 1);
      state = HomeListingsState(
        listings: result.data,
        page: result.page,
        totalPages: result.totalPages,
        total: result.total,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore || state.isLoading) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.page + 1;
      final result = await _repo.list(page: nextPage);
      state = state.copyWith(
        listings: [...state.listings, ...result.data],
        page: result.page,
        totalPages: result.totalPages,
        total: result.total,
        isLoadingMore: false,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e);
    }
  }
}

final homeListingsProvider =
    StateNotifierProvider<HomeListingsNotifier, HomeListingsState>((ref) {
  return HomeListingsNotifier(ref.watch(listingRepositoryProvider));
});
