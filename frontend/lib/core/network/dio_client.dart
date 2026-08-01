import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';
import 'api_exception.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onError: (error, handler) {
        handler.next(error);
      },
    ),
  );

  return dio;
});

ApiException mapDioError(Object error) {
  if (error is ApiException) return error;

  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final err = data['error'];
      if (err is Map<String, dynamic>) {
        return ApiException(
          message: err['message']?.toString() ?? 'Request failed',
          code: err['code']?.toString() ?? 'REQUEST_FAILED',
          statusCode: error.response?.statusCode,
          details: err['details'],
        );
      }
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: 'Connection timed out. Is the backend running?',
          code: 'TIMEOUT',
        );
      case DioExceptionType.connectionError:
        return ApiException(
          message:
              'Cannot reach API at ${Env.apiBaseUrl}. Check API_BASE_URL and that the server is up.',
          code: 'CONNECTION_ERROR',
        );
      default:
        return ApiException(
          message: error.message ?? 'Network request failed',
          code: 'NETWORK_ERROR',
          statusCode: error.response?.statusCode,
        );
    }
  }

  return ApiException(message: error.toString());
}

T unwrapData<T>(Response<dynamic> response, T Function(dynamic json) parse) {
  final body = response.data;
  if (body is Map<String, dynamic> && body.containsKey('data')) {
    return parse(body['data']);
  }
  return parse(body);
}
