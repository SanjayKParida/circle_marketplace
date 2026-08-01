import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/listing.dart';
import '../../shared/repositories/listing_repository.dart';

final listingDetailProvider =
    FutureProvider.autoDispose.family<Listing, String>((ref, id) async {
  return ref.watch(listingRepositoryProvider).getById(id);
});

final similarListingsProvider = FutureProvider.autoDispose
    .family<List<Listing>, String>((ref, categoryId) async {
  final page = await ref.watch(listingRepositoryProvider).list(
        categoryId: categoryId,
        pageSize: 8,
      );
  return page.data;
});
