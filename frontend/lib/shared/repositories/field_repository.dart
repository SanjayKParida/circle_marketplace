import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/dio_client.dart';
import '../models/field_definition.dart';
import '../models/field_type.dart';

final fieldRepositoryProvider = Provider<FieldRepository>((ref) {
  return FieldRepository(ref.watch(dioProvider));
});

class FieldRepository {
  FieldRepository(this._dio);

  final Dio _dio;

  Future<List<FieldDefinition>> listForCategory(
    String categoryId, {
    bool includeInactive = false,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/categories/$categoryId/fields',
        queryParameters: {
          if (includeInactive) 'includeInactive': true,
        },
      );
      return unwrapData(response, (data) {
        if (data is! List) return <FieldDefinition>[];
        return data
            .whereType<Map<String, dynamic>>()
            .map(FieldDefinition.fromJson)
            .toList();
      });
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<FieldDefinition> create(
    String categoryId, {
    required String fieldKey,
    required String label,
    required FieldType type,
    bool required = false,
    String? placeholder,
    String? defaultValue,
    List<FieldOption>? options,
    FieldValidation? validation,
    String? dependsOnFieldKey,
    String? dependsOnValue,
    int? displayOrder,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/categories/$categoryId/fields',
        data: {
          'fieldKey': fieldKey,
          'label': label,
          'type': type.apiValue,
          'required': required,
          if (placeholder != null) 'placeholder': placeholder,
          if (defaultValue != null) 'defaultValue': defaultValue,
          if (options != null) 'options': options.map((o) => o.toJson()).toList(),
          if (validation?.toJson() != null) 'validation': validation!.toJson(),
          if (dependsOnFieldKey != null) 'dependsOnFieldKey': dependsOnFieldKey,
          if (dependsOnValue != null) 'dependsOnValue': dependsOnValue,
          if (displayOrder != null) 'displayOrder': displayOrder,
        },
      );
      return unwrapData(
        response,
        (data) => FieldDefinition.fromJson(data as Map<String, dynamic>),
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<FieldDefinition> update(
    String id, {
    String? fieldKey,
    String? label,
    FieldType? type,
    bool? required,
    String? placeholder,
    String? defaultValue,
    List<FieldOption>? options,
    FieldValidation? validation,
    String? dependsOnFieldKey,
    String? dependsOnValue,
    int? displayOrder,
    bool? isActive,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/api/fields/$id',
        data: {
          if (fieldKey != null) 'fieldKey': fieldKey,
          if (label != null) 'label': label,
          if (type != null) 'type': type.apiValue,
          if (required != null) 'required': required,
          if (placeholder != null) 'placeholder': placeholder,
          if (defaultValue != null) 'defaultValue': defaultValue,
          if (options != null) 'options': options.map((o) => o.toJson()).toList(),
          if (validation != null) 'validation': validation.toJson(),
          if (dependsOnFieldKey != null) 'dependsOnFieldKey': dependsOnFieldKey,
          if (dependsOnValue != null) 'dependsOnValue': dependsOnValue,
          if (displayOrder != null) 'displayOrder': displayOrder,
          if (isActive != null) 'isActive': isActive,
        },
      );
      return unwrapData(
        response,
        (data) => FieldDefinition.fromJson(data as Map<String, dynamic>),
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> softDelete(String id) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/api/fields/$id');
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> hardDelete(String id) async {
    try {
      await _dio.delete<Map<String, dynamic>>(
        '/api/fields/$id',
        queryParameters: const {'hard': true},
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<List<FieldDefinition>> reorder(
    String categoryId,
    List<String> orderedIds,
  ) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/api/categories/$categoryId/fields/reorder',
        data: {'orderedIds': orderedIds},
      );
      return unwrapData(response, (data) {
        if (data is! List) return <FieldDefinition>[];
        return data
            .whereType<Map<String, dynamic>>()
            .map(FieldDefinition.fromJson)
            .toList();
      });
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
