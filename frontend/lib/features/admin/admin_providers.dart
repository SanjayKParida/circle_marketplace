import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/category.dart';
import '../../shared/repositories/category_repository.dart';
import '../sell/sell_providers.dart';

final adminCategoriesProvider = categoriesProvider;

class AdminCategoryActions {
  AdminCategoryActions(this._ref);

  final Ref _ref;

  CategoryRepository get _repo => _ref.read(categoryRepositoryProvider);

  Future<void> create({required String name, String? description}) async {
    await _repo.create(name: name, description: description);
    _ref.invalidate(adminCategoriesProvider);
  }

  Future<void> softDelete(String id) async {
    await _repo.softDelete(id);
    _ref.invalidate(adminCategoriesProvider);
  }
}

final adminCategoryActionsProvider = Provider<AdminCategoryActions>((ref) {
  return AdminCategoryActions(ref);
});

final categoryDetailProvider =
    FutureProvider.autoDispose.family<Category, String>((ref, id) async {
  return ref.watch(categoryRepositoryProvider).getById(id);
});
