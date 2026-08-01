import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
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

  // Verbose request/response logging in debug / profile builds.
  if (!kReleaseMode) {
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        logPrint: (object) => debugPrint(object.toString()),
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          debugPrint(
            '→ ${options.method} ${options.uri}'
            '${options.queryParameters.isEmpty ? '' : ' query=${options.queryParameters}'}',
          );
          handler.next(options);
        },
        onResponse: (response, handler) {
          debugPrint(
            '← ${response.statusCode} ${response.requestOptions.method} '
            '${response.requestOptions.uri}',
          );
          handler.next(response);
        },
        onError: (error, handler) {
          _logDioError(error);
          handler.next(error);
        },
      ),
    );
  }

  return dio;
});

void _logDioError(DioException error) {
  final options = error.requestOptions;
  final status = error.response?.statusCode;
  final data = error.response?.data;

  debugPrint('✖ API ERROR');
  debugPrint('  type: ${error.type}');
  debugPrint('  method: ${options.method}');
  debugPrint('  url: ${options.uri}');
  if (status != null) debugPrint('  status: $status');
  if (error.message != null) debugPrint('  message: ${error.message}');

  if (data != null) {
    try {
      final pretty = const JsonEncoder.withIndent('  ').convert(data);
      debugPrint('  body:\n$pretty');
    } catch (_) {
      debugPrint('  body: $data');
    }
  }

  final mapped = mapDioError(error);
  debugPrint(
    '  mapped: [${mapped.statusCode ?? '-'}] ${mapped.code} — ${mapped.message}',
  );
  if (mapped.details != null) {
    debugPrint('  details: ${mapped.details}');
  }
}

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
