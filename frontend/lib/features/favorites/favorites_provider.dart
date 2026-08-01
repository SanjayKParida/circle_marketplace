import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/local_store.dart';

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) {
  return FavoritesNotifier(ref.watch(localStoreProvider));
});

class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier(this._store) : super(const {}) {
    _load();
  }

  final LocalStore _store;

  Future<void> _load() async {
    state = await _store.favoriteIds();
  }

  Future<void> toggle(String listingId) async {
    final on = await _store.toggleFavorite(listingId);
    final next = Set<String>.from(state);
    if (on) {
      next.add(listingId);
    } else {
      next.remove(listingId);
    }
    state = next;
  }

  bool isFavorite(String listingId) => state.contains(listingId);
}
