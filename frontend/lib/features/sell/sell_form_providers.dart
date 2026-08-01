import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/local_store.dart';
import '../../shared/models/field_definition.dart';
import '../../shared/models/sell_prefill.dart';
import '../../shared/repositories/category_repository.dart';
import '../../shared/repositories/field_repository.dart';
import '../../shared/repositories/listing_repository.dart';

class SellFormState {
  const SellFormState({
    this.fields = const [],
    this.categoryName = '',
    this.title = '',
    this.description = '',
    this.price = '',
    this.condition = 'Good',
    this.sellerName = '',
    this.imageUrl = '',
    this.fieldValues = const {},
    this.isLoadingFields = true,
    this.isSubmitting = false,
    this.showErrors = false,
    this.isDirty = false,
    this.draftPromptPending = false,
    this.formEpoch = 0,
    this.error,
  });

  final List<FieldDefinition> fields;
  final String categoryName;
  final String title;
  final String description;
  final String price;
  final String condition;
  final String sellerName;
  final String imageUrl;
  final Map<String, dynamic> fieldValues;
  final bool isLoadingFields;
  final bool isSubmitting;
  final bool showErrors;
  final bool isDirty;
  final bool draftPromptPending;
  final int formEpoch;
  final Object? error;

  SellPrefill get asPrefill => SellPrefill(
        title: title,
        description: description,
        price: price,
        condition: condition,
        sellerName: sellerName,
        imageUrl: imageUrl,
        fieldValues: fieldValues,
      );

  SellFormState copyWith({
    List<FieldDefinition>? fields,
    String? categoryName,
    String? title,
    String? description,
    String? price,
    String? condition,
    String? sellerName,
    String? imageUrl,
    Map<String, dynamic>? fieldValues,
    bool? isLoadingFields,
    bool? isSubmitting,
    bool? showErrors,
    bool? isDirty,
    bool? draftPromptPending,
    int? formEpoch,
    Object? error,
    bool clearError = false,
  }) {
    return SellFormState(
      fields: fields ?? this.fields,
      categoryName: categoryName ?? this.categoryName,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      condition: condition ?? this.condition,
      sellerName: sellerName ?? this.sellerName,
      imageUrl: imageUrl ?? this.imageUrl,
      fieldValues: fieldValues ?? this.fieldValues,
      isLoadingFields: isLoadingFields ?? this.isLoadingFields,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      showErrors: showErrors ?? this.showErrors,
      isDirty: isDirty ?? this.isDirty,
      draftPromptPending: draftPromptPending ?? this.draftPromptPending,
      formEpoch: formEpoch ?? this.formEpoch,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class SellFormNotifier extends StateNotifier<SellFormState> {
  SellFormNotifier({
    required this.categoryId,
    required CategoryRepository categories,
    required FieldRepository fields,
    required ListingRepository listings,
    required LocalStore localStore,
    this.prefill,
  })  : _categories = categories,
        _fields = fields,
        _listings = listings,
        _localStore = localStore,
        super(const SellFormState()) {
    _load();
  }

  final String categoryId;
  final SellPrefill? prefill;
  final CategoryRepository _categories;
  final FieldRepository _fields;
  final ListingRepository _listings;
  final LocalStore _localStore;
  Timer? _draftTimer;
  SellPrefill? _pendingDraft;

  Future<void> _load() async {
    state = state.copyWith(isLoadingFields: true, clearError: true);
    try {
      final category = await _categories.getById(categoryId);
      final fields = category.fields.isNotEmpty
          ? category.fields
          : await _fields.listForCategory(categoryId);

      final defaults = <String, dynamic>{};
      for (final f in fields) {
        if (f.defaultValue != null && f.defaultValue!.isNotEmpty) {
          defaults[f.fieldKey] = f.defaultValue;
        }
      }

      state = state.copyWith(
        fields: fields,
        categoryName: category.name,
        fieldValues: defaults,
        isLoadingFields: false,
      );

      if (prefill != null && prefill!.hasContent) {
        applyPrefill(prefill!);
      } else {
        final draft = await _localStore.loadDraft(categoryId);
        if (draft != null && draft.hasContent) {
          _pendingDraft = draft;
          state = state.copyWith(draftPromptPending: true);
        }
      }
    } catch (e) {
      state = state.copyWith(isLoadingFields: false, error: e);
    }
  }

  void applyPrefill(SellPrefill p) {
    state = state.copyWith(
      title: p.title,
      description: p.description,
      price: p.price,
      condition: p.condition.isEmpty ? state.condition : p.condition,
      sellerName: p.sellerName,
      imageUrl: p.imageUrl,
      fieldValues: p.fieldValues,
      isDirty: p.fromDuplicate || p.fromDraft,
      draftPromptPending: false,
      formEpoch: state.formEpoch + 1,
    );
  }

  void resumeDraft() {
    final draft = _pendingDraft;
    if (draft == null) {
      state = state.copyWith(draftPromptPending: false);
      return;
    }
    applyPrefill(draft);
  }

  void discardDraftPrompt() {
    _pendingDraft = null;
    state = state.copyWith(draftPromptPending: false);
    _localStore.clearDraft(categoryId);
  }

  void setTitle(String v) => _touch(state.copyWith(title: v));
  void setDescription(String v) => _touch(state.copyWith(description: v));
  void setPrice(String v) => _touch(state.copyWith(price: v));
  void setCondition(String v) => _touch(state.copyWith(condition: v));
  void setSellerName(String v) => _touch(state.copyWith(sellerName: v));
  void setImageUrl(String v) => _touch(state.copyWith(imageUrl: v));

  void setFieldValue(String key, dynamic value) {
    final next = Map<String, dynamic>.from(state.fieldValues);
    if (value == null) {
      next.remove(key);
    } else {
      next[key] = value;
    }
    for (final f in state.fields) {
      if (!f.isVisible(next)) {
        next.remove(f.fieldKey);
      }
    }
    _touch(state.copyWith(fieldValues: next));
  }

  void _touch(SellFormState next) {
    state = next.copyWith(isDirty: true);
    _scheduleDraftSave();
  }

  void _scheduleDraftSave() {
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 450), () {
      _localStore.saveDraft(categoryId, state.asPrefill);
    });
  }

  Future<void> clearDraft() => _localStore.clearDraft(categoryId);

  /// Returns created listing id on success.
  Future<String?> submit({
    required String? Function() validateDynamic,
  }) async {
    state = state.copyWith(showErrors: true, clearError: true);

    if (state.title.trim().isEmpty) {
      state = state.copyWith(error: 'Title is required');
      return null;
    }
    final price = double.tryParse(state.price.trim());
    if (price == null || price < 0) {
      state = state.copyWith(error: 'Enter a valid price');
      return null;
    }
    if (state.condition.trim().isEmpty) {
      state = state.copyWith(error: 'Condition is required');
      return null;
    }

    final dynamicError = validateDynamic();
    if (dynamicError != null) {
      state = state.copyWith(error: dynamicError);
      return null;
    }

    state = state.copyWith(isSubmitting: true);
    try {
      final listing = await _listings.create(
        categoryId: categoryId,
        title: state.title.trim(),
        description: state.description.trim().isEmpty
            ? null
            : state.description.trim(),
        price: price,
        condition: state.condition.trim(),
        sellerName: state.sellerName.trim().isEmpty
            ? null
            : state.sellerName.trim(),
        fieldValues: state.fieldValues,
      );

      final url = state.imageUrl.trim();
      if (url.isNotEmpty) {
        await _listings.addImage(listing.id, url: url);
      }

      await clearDraft();
      state = state.copyWith(isSubmitting: false, isDirty: false);
      return listing.id;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: e);
      return null;
    }
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    super.dispose();
  }
}

/// Family key so duplicate prefill gets a fresh notifier instance.
class SellFormArgs {
  const SellFormArgs(this.categoryId, {this.prefill});

  final String categoryId;
  final SellPrefill? prefill;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SellFormArgs &&
          categoryId == other.categoryId &&
          identical(prefill, other.prefill);

  @override
  int get hashCode => Object.hash(categoryId, identityHashCode(prefill));
}

final sellFormProvider = StateNotifierProvider.autoDispose
    .family<SellFormNotifier, SellFormState, SellFormArgs>((ref, args) {
  return SellFormNotifier(
    categoryId: args.categoryId,
    prefill: args.prefill,
    categories: ref.watch(categoryRepositoryProvider),
    fields: ref.watch(fieldRepositoryProvider),
    listings: ref.watch(listingRepositoryProvider),
    localStore: ref.watch(localStoreProvider),
  );
});
