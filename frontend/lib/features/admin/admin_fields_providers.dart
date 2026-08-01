import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/field_definition.dart';
import '../../shared/models/field_type.dart';
import '../../shared/repositories/field_repository.dart';
import 'admin_providers.dart';

final categoryFieldsProvider = FutureProvider.autoDispose
    .family<List<FieldDefinition>, String>((ref, categoryId) async {
  // Prefer nested fields from category detail (same source of truth).
  final category = await ref.watch(categoryDetailProvider(categoryId).future);
  if (category.fields.isNotEmpty) return category.fields;
  return ref.watch(fieldRepositoryProvider).listForCategory(categoryId);
});

class AdminFieldActions {
  AdminFieldActions(this._ref);

  final Ref _ref;

  FieldRepository get _repo => _ref.read(fieldRepositoryProvider);

  Future<void> create(
    String categoryId, {
    required String fieldKey,
    required String label,
    required FieldType type,
    bool required = false,
    String? placeholder,
    List<FieldOption>? options,
    int? displayOrder,
    String? dependsOnFieldKey,
    String? dependsOnValue,
  }) async {
    await _repo.create(
      categoryId,
      fieldKey: fieldKey,
      label: label,
      type: type,
      required: required,
      placeholder: placeholder,
      options: options,
      displayOrder: displayOrder,
      dependsOnFieldKey: dependsOnFieldKey,
      dependsOnValue: dependsOnValue,
    );
    _invalidate(categoryId);
  }

  Future<void> update(
    String categoryId,
    String fieldId, {
    String? label,
    bool? required,
    String? placeholder,
    int? displayOrder,
  }) async {
    await _repo.update(
      fieldId,
      label: label,
      required: required,
      placeholder: placeholder,
      displayOrder: displayOrder,
    );
    _invalidate(categoryId);
  }

  Future<void> softDelete(String categoryId, String fieldId) async {
    await _repo.softDelete(fieldId);
    _invalidate(categoryId);
  }

  void _invalidate(String categoryId) {
    _ref.invalidate(categoryFieldsProvider(categoryId));
    _ref.invalidate(categoryDetailProvider(categoryId));
  }
}

final adminFieldActionsProvider = Provider<AdminFieldActions>((ref) {
  return AdminFieldActions(ref);
});
