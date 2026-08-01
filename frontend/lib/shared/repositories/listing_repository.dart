import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/dio_client.dart';
import '../models/listing.dart';

final listingRepositoryProvider = Provider<ListingRepository>((ref) {
  return ListingRepository(ref.watch(dioProvider));
});

class ListingRepository {
  ListingRepository(this._dio);

  final Dio _dio;

  Future<PaginatedListings> list({
    int page = 1,
    int pageSize = 12,
    String? categoryId,
    String? search,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/listings',
        queryParameters: {
          'page': page,
          'pageSize': pageSize,
          if (categoryId != null) 'categoryId': categoryId,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );
      final body = response.data;
      if (body is! Map<String, dynamic>) {
        return const PaginatedListings(
          data: [],
          page: 1,
          pageSize: 12,
          total: 0,
          totalPages: 0,
        );
      }
      return PaginatedListings.fromJson(body);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Listing> getById(String id) async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>('/api/listings/$id');
      return unwrapData(
        response,
        (data) => Listing.fromJson(
          data as Map<String, dynamic>,
          enriched: true,
        ),
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Listing> create({
    required String categoryId,
    required String title,
    String? description,
    required double price,
    required String condition,
    required Map<String, dynamic> fieldValues,
    String? sellerName,
    String status = 'PUBLISHED',
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/listings',
        data: {
          'categoryId': categoryId,
          'title': title,
          'description': description,
          'price': price,
          'condition': condition,
          'fieldValues': fieldValues,
          'status': status,
          if (sellerName != null && sellerName.isNotEmpty)
            'sellerName': sellerName,
        },
      );
      return unwrapData(
        response,
        (data) => Listing.fromJson(data as Map<String, dynamic>),
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<ListingImage> addImage(
    String listingId, {
    required String url,
    int? displayOrder,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/listings/$listingId/images',
        data: {
          'url': url,
          if (displayOrder != null) 'displayOrder': displayOrder,
        },
      );
      return unwrapData(
        response,
        (data) => ListingImage.fromJson(data as Map<String, dynamic>),
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
