import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:futbol_app/core/error/failures.dart';
import 'package:futbol_app/core/network/dio_client.dart';

void main() {
  group('DioClient', () {
    test('configura la API, el token y los timeouts', () {
      final client = DioClient();

      expect(client.dio.options.baseUrl, DioClient.baseUrl);
      expect(
        client.dio.options.headers['X-Auth-Token'],
        const String.fromEnvironment('API_KEY'),
      );
      expect(client.dio.options.connectTimeout, const Duration(seconds: 10));
      expect(client.dio.options.receiveTimeout, const Duration(seconds: 10));
      expect(client.dio.interceptors, isNotEmpty);
    });

    for (final testCase in [
      (statusCode: 401, message: 'clave de API'),
      (statusCode: 403, message: 'competición'),
      (statusCode: 429, message: 'límite de solicitudes'),
    ]) {
      test('traduce el código ${testCase.statusCode} a Failure', () async {
        final dio = Dio(
          BaseOptions(
            baseUrl: 'https://example.com',
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
          ),
        );
        final client = DioClient(dio: dio);
        dio.httpClientAdapter = _AdapterQueResponde(
          statusCode: testCase.statusCode,
        );

        try {
          await client.dio.get('/matches');
          fail('Se esperaba una DioException');
        } on DioException catch (error) {
          expect(error.error, isA<Failure>());
          expect((error.error as Failure).message, contains(testCase.message));
        }
      });
    }

    test('traduce los timeouts a Failure', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
      final client = DioClient(dio: dio);
      dio.httpClientAdapter = _AdapterTimeout();

      try {
        await client.dio.get('/matches');
        fail('Se esperaba una DioException');
      } on DioException catch (error) {
        expect(error.error, isA<Failure>());
        expect((error.error as Failure).message, contains('tardó'));
      }
    });
  });
}

class _AdapterQueResponde implements HttpClientAdapter {
  _AdapterQueResponde({required this.statusCode});

  final int statusCode;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      '{}',
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _AdapterTimeout implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw DioException(
      requestOptions: options,
      type: DioExceptionType.receiveTimeout,
    );
  }

  @override
  void close({bool force = false}) {}
}
