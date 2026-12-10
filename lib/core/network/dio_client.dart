import 'package:dio/dio.dart';

import '../error/failures.dart';

class DioClient {
  DioClient({Dio? dio}) : dio = dio ?? Dio(_baseOptions()) {
    if (dio != null) {
      const apiKey = String.fromEnvironment('API_KEY');
      this.dio.options.baseUrl = baseUrl;
      this.dio.options.headers['X-Auth-Token'] = apiKey;
      this.dio.options.connectTimeout = const Duration(seconds: 10);
      this.dio.options.receiveTimeout = const Duration(seconds: 10);
    }
    this.dio.interceptors.add(_FailureInterceptor());
  }

  static const String baseUrl = 'https://api.football-data.org/v4';

  final Dio dio;

  static BaseOptions _baseOptions() {
    const apiKey = String.fromEnvironment('API_KEY');

    return BaseOptions(
      baseUrl: baseUrl,
      headers: {'X-Auth-Token': apiKey},
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    );
  }
}

class _FailureInterceptor extends Interceptor {
  @override
  void onError(DioException error, ErrorInterceptorHandler handler) {
    final Failure failure;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        failure = const Failure.timeout();
        break;
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        switch (statusCode) {
          case 401:
            failure = const Failure.invalidApiKey();
            break;
          case 403:
            failure = const Failure.competitionUnavailable();
            break;
          case 429:
            failure = const Failure.rateLimit();
            break;
          default:
            failure = Failure(
              'No se pudo completar la solicitud '
              '(código $statusCode).',
            );
        }
        break;
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        failure = const Failure.network();
        break;
      case DioExceptionType.cancel:
        failure = const Failure('La solicitud fue cancelada.');
        break;
      case DioExceptionType.badCertificate:
        failure = const Failure(
          'No se pudo verificar la seguridad de la conexión.',
        );
        break;
    }

    handler.reject(
      DioException(
        requestOptions: error.requestOptions,
        response: error.response,
        type: error.type,
        error: failure,
        stackTrace: error.stackTrace,
        message: failure.message,
      ),
    );
  }
}
