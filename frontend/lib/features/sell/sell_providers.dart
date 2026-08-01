import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/category.dart';
import '../../shared/repositories/category_repository.dart';

final categoriesProvider =
    FutureProvider.autoDispose<List<Category>>((ref) async {
  return ref.watch(categoryRepositoryProvider).listActive();
});
