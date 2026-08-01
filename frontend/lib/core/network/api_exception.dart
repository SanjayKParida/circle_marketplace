class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.code = 'UNKNOWN',
    this.statusCode,
    this.details,
  });

  final String message;
  final String code;
  final int? statusCode;
  final dynamic details;

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}
