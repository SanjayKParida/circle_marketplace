import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/models/sell_prefill.dart';

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) {
  return SharedPreferences.getInstance();
});

final localStoreProvider = Provider<LocalStore>((ref) {
  return LocalStore();
});

/// Local-only drafts + favorites (SharedPreferences).
class LocalStore {
  static const _favoritesKey = 'favorite_listing_ids';
  static String _draftKey(String categoryId) => 'sell_draft_$categoryId';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<Set<String>> favoriteIds() async {
    final prefs = await _prefs;
    return prefs.getStringList(_favoritesKey)?.toSet() ?? {};
  }

  Future<bool> isFavorite(String listingId) async {
    final ids = await favoriteIds();
    return ids.contains(listingId);
  }

  Future<bool> toggleFavorite(String listingId) async {
    final prefs = await _prefs;
    final ids = prefs.getStringList(_favoritesKey)?.toSet() ?? <String>{};
    if (ids.contains(listingId)) {
      ids.remove(listingId);
    } else {
      ids.add(listingId);
    }
    await prefs.setStringList(_favoritesKey, ids.toList());
    return ids.contains(listingId);
  }

  Future<SellPrefill?> loadDraft(String categoryId) async {
    final prefs = await _prefs;
    final raw = prefs.getString(_draftKey(categoryId));
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return null;
      final draft = SellPrefill.fromJson(map);
      return draft.hasContent ? draft : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDraft(String categoryId, SellPrefill draft) async {
    final prefs = await _prefs;
    if (!draft.hasContent) {
      await prefs.remove(_draftKey(categoryId));
      return;
    }
    await prefs.setString(_draftKey(categoryId), jsonEncode(draft.toJson()));
  }

  Future<void> clearDraft(String categoryId) async {
    final prefs = await _prefs;
    await prefs.remove(_draftKey(categoryId));
  }
}
