import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/dio_client.dart';
import '../models/category.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(dioProvider));
});

class CategoryRepository {
  CategoryRepository(this._dio);

  final Dio _dio;

  Future<List<Category>> listActive() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/categories');
      return unwrapData(response, (data) {
        if (data is! List) return <Category>[];
        return data
            .whereType<Map<String, dynamic>>()
            .map(Category.fromJson)
            .toList();
      });
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Category> getById(String id) async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>('/api/categories/$id');
      return unwrapData(
        response,
        (data) => Category.fromJson(data as Map<String, dynamic>),
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Category> create({
    required String name,
    String? description,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/categories',
        data: {
          'name': name,
          if (description != null) 'description': description,
        },
      );
      return unwrapData(
        response,
        (data) => Category.fromJson(data as Map<String, dynamic>),
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Category> update(
    String id, {
    String? name,
    String? description,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/api/categories/$id',
        data: {
          if (name != null) 'name': name,
          if (description != null) 'description': description,
        },
      );
      return unwrapData(
        response,
        (data) => Category.fromJson(data as Map<String, dynamic>),
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> softDelete(String id) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/api/categories/$id');
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
