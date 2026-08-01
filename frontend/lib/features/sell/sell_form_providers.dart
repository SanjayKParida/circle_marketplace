import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/field_definition.dart';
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
  final Object? error;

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
  })  : _categories = categories,
        _fields = fields,
        _listings = listings,
        super(const SellFormState()) {
    _load();
  }

  final String categoryId;
  final CategoryRepository _categories;
  final FieldRepository _fields;
  final ListingRepository _listings;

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
    } catch (e) {
      state = state.copyWith(isLoadingFields: false, error: e);
    }
  }

  void setTitle(String v) => state = state.copyWith(title: v);
  void setDescription(String v) => state = state.copyWith(description: v);
  void setPrice(String v) => state = state.copyWith(price: v);
  void setCondition(String v) => state = state.copyWith(condition: v);
  void setSellerName(String v) => state = state.copyWith(sellerName: v);
  void setImageUrl(String v) => state = state.copyWith(imageUrl: v);

  void setFieldValue(String key, dynamic value) {
    final next = Map<String, dynamic>.from(state.fieldValues);
    if (value == null) {
      next.remove(key);
    } else {
      next[key] = value;
    }
    // Drop values for fields that are no longer visible.
    for (final f in state.fields) {
      if (!f.isVisible(next)) {
        next.remove(f.fieldKey);
      }
    }
    state = state.copyWith(fieldValues: next);
  }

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

      state = state.copyWith(isSubmitting: false);
      return listing.id;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: e);
      return null;
    }
  }
}

final sellFormProvider = StateNotifierProvider.autoDispose
    .family<SellFormNotifier, SellFormState, String>((ref, categoryId) {
  return SellFormNotifier(
    categoryId: categoryId,
    categories: ref.watch(categoryRepositoryProvider),
    fields: ref.watch(fieldRepositoryProvider),
    listings: ref.watch(listingRepositoryProvider),
  );
});
