import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'failures.dart';

Failure failureFromDioException(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return const Failure.timeout();
    case DioExceptionType.connectionError:
    case DioExceptionType.unknown:
      return const Failure.network();
    default:
      break;
  }

  switch (error.response?.statusCode) {
    case 401:
      return const Failure.invalidApiKey();
    case 403:
      return const Failure.competitionUnavailable();
    case 429:
      return const Failure.rateLimit();
    default:
      return const Failure.server();
  }
}

void logApiError({
  required String feature,
  required String type,
  required int? statusCode,
  required String detail,
}) {
  debugPrint(
    '[$feature] tipo=$type '
    'status=${statusCode ?? 'n/a'} detalle=$detail',
  );
}
