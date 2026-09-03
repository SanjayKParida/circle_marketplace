import 'field_type.dart';

class FieldOption {
  const FieldOption({required this.label, required this.value});

  final String label;
  final String value;

  factory FieldOption.fromJson(Map<String, dynamic> json) {
    return FieldOption(
      label: json['label']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'label': label, 'value': value};
}

class FieldValidation {
  const FieldValidation({
    this.min,
    this.max,
    this.minLength,
    this.maxLength,
  });

  final num? min;
  final num? max;
  final int? minLength;
  final int? maxLength;

  factory FieldValidation.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const FieldValidation();
    return FieldValidation(
      min: json['min'] as num?,
      max: json['max'] as num?,
      minLength: (json['minLength'] as num?)?.toInt(),
      maxLength: (json['maxLength'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic>? toJson() {
    final map = <String, dynamic>{};
    if (min != null) map['min'] = min;
    if (max != null) map['max'] = max;
    if (minLength != null) map['minLength'] = minLength;
    if (maxLength != null) map['maxLength'] = maxLength;
    return map.isEmpty ? null : map;
  }
}

class FieldDefinition {
  const FieldDefinition({
    required this.id,
    required this.categoryId,
    required this.fieldKey,
    required this.label,
    required this.type,
    required this.required,
    this.placeholder,
    this.defaultValue,
    this.options = const [],
    this.validation = const FieldValidation(),
    this.dependsOnFieldKey,
    this.dependsOnValue,
    required this.displayOrder,
    required this.isActive,
  });

  final String id;
  final String categoryId;
  final String fieldKey;
  final String label;
  final FieldType type;
  final bool required;
  final String? placeholder;
  final String? defaultValue;
  final List<FieldOption> options;
  final FieldValidation validation;
  final String? dependsOnFieldKey;
  final String? dependsOnValue;
  final int displayOrder;
  final bool isActive;

  bool get hasDependency =>
      dependsOnFieldKey != null && dependsOnFieldKey!.isNotEmpty;

  bool isVisible(Map<String, dynamic> values) {
    if (!hasDependency) return true;
    final key = dependsOnFieldKey!;
    final expected = dependsOnValue;
    final actual = values[key];

    // If expected is null, only visible when actual is null.
    if (expected == null) return actual == null;
    if (actual == null) return false;

    final expTrim = expected.trim();

    // If the current value is numeric and the expected parses as a number,
    // compare numerically (handles admin-entered '20' vs actual 20).
    if (actual is num) {
      final parsed = double.tryParse(expTrim);
      if (parsed != null) {
        return actual.toDouble() == parsed;
      }
    }

    // Handle boolean textual forms.
    if (actual is bool) {
      final lower = expTrim.toLowerCase();
      if (lower == 'true' || lower == 'false') {
        return actual == (lower == 'true');
      }
    }

    // Fallback to comparing trimmed string forms.
    return actual.toString().trim() == expTrim;
  }

  factory FieldDefinition.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    final rawValidation = json['validation'];
    return FieldDefinition(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      fieldKey: json['fieldKey'] as String,
      label: json['label'] as String,
      type: FieldType.fromApi(json['type'] as String),
      required: json['required'] as bool? ?? false,
      placeholder: json['placeholder'] as String?,
      defaultValue: json['defaultValue'] as String?,
      options: rawOptions is List
          ? rawOptions
                .whereType<Map<String, dynamic>>()
                .map(FieldOption.fromJson)
                .toList()
          : const [],
      validation: FieldValidation.fromJson(
        rawValidation is Map<String, dynamic> ? rawValidation : null,
      ),
      dependsOnFieldKey: json['dependsOnFieldKey'] as String?,
      dependsOnValue: json['dependsOnValue'] as String?,
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}
