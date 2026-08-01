import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/category.dart';
import '../../shared/repositories/category_repository.dart';
import '../../shared/repositories/field_repository.dart';
import '../sell/sell_providers.dart';

final adminCategoriesProvider = categoriesProvider;

class AdminCategoryActions {
  AdminCategoryActions(this._ref);

  final Ref _ref;

  CategoryRepository get _repo => _ref.read(categoryRepositoryProvider);
  FieldRepository get _fields => _ref.read(fieldRepositoryProvider);

  Future<void> create({required String name, String? description}) async {
    await _repo.create(name: name, description: description);
    _ref.invalidate(adminCategoriesProvider);
  }

  Future<void> softDelete(String id) async {
    await _repo.softDelete(id);
    _ref.invalidate(adminCategoriesProvider);
  }

  /// Client-side duplicate: new category + copy of active field definitions.
  Future<Category> duplicate({
    required Category source,
    required String newName,
  }) async {
    final created = await _repo.create(
      name: newName,
      description: source.description == null
          ? 'Copy of ${source.name}'
          : '${source.description} (copy)',
    );

    final fields = source.fields.isNotEmpty
        ? source.fields
        : await _fields.listForCategory(source.id, includeInactive: true);

    final active = fields.where((f) => f.isActive).toList()
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    for (final f in active) {
      await _fields.create(
        created.id,
        fieldKey: f.fieldKey,
        label: f.label,
        type: f.type,
        required: f.required,
        placeholder: f.placeholder,
        defaultValue: f.defaultValue,
        options: f.options.isEmpty ? null : f.options,
        validation: f.validation,
        dependsOnFieldKey: f.dependsOnFieldKey,
        dependsOnValue: f.dependsOnValue,
        displayOrder: f.displayOrder,
      );
    }

    _ref.invalidate(adminCategoriesProvider);
    return created;
  }
}

final adminCategoryActionsProvider = Provider<AdminCategoryActions>((ref) {
  return AdminCategoryActions(ref);
});

final categoryDetailProvider =
    FutureProvider.autoDispose.family<Category, String>((ref, id) async {
  return ref.watch(categoryRepositoryProvider).getById(id);
});
