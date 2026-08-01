import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/dio_client.dart';

class AdminStats {
  const AdminStats({
    required this.categories,
    required this.fields,
    required this.listings,
    required this.drafts,
  });

  final int categories;
  final int fields;
  final int listings;
  final int drafts;

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      categories: (json['categories'] as num?)?.toInt() ?? 0,
      fields: (json['fields'] as num?)?.toInt() ?? 0,
      listings: (json['listings'] as num?)?.toInt() ?? 0,
      drafts: (json['drafts'] as num?)?.toInt() ?? 0,
    );
  }
}

final statsRepositoryProvider = Provider<StatsRepository>((ref) {
  return StatsRepository(ref.watch(dioProvider));
});

class StatsRepository {
  StatsRepository(this._dio);

  final Dio _dio;

  Future<AdminStats> fetch() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/stats');
      return unwrapData(
        response,
        (data) => AdminStats.fromJson(data as Map<String, dynamic>),
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }
}

final adminStatsProvider = FutureProvider.autoDispose<AdminStats>((ref) async {
  return ref.watch(statsRepositoryProvider).fetch();
});
