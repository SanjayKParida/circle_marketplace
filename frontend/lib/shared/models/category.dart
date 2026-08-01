import 'field_definition.dart';

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    required this.isActive,
    this.fields = const [],
  });

  final String id;
  final String name;
  final String slug;
  final String? description;
  final bool isActive;
  final List<FieldDefinition> fields;

  factory Category.fromJson(Map<String, dynamic> json) {
    final rawFields = json['fields'];
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      fields: rawFields is List
          ? rawFields
                .whereType<Map<String, dynamic>>()
                .map(FieldDefinition.fromJson)
                .toList()
          : const [],
    );
  }
}
