@Tags(['smoke'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:futbol_app/core/network/dio_client.dart';

class Tags {
  const Tags(this.tags);

  final List<String> tags;
}

void main() {
  test('Valida la API con el primer partido de hoy', () async {
    const apiKey = String.fromEnvironment('API_KEY');
    if (apiKey.isEmpty) {
      markTestSkipped('Ejecuta con --dart-define=API_KEY=tu_clave');
      return;
    }

    final hoy = DateTime.now();
    final manana = hoy.add(const Duration(days: 1));
    final dateFrom = _formatDate(hoy);
    final dateTo = _formatDate(manana);

    final client = DioClient();
    final matchesResponse = await client.dio.get(
      '/matches',
      queryParameters: {'dateFrom': dateFrom, 'dateTo': dateTo},
    );

    // ignore: avoid_print
    print('GET /matches - status: ${matchesResponse.statusCode}');
    final matchesJson = matchesResponse.data;
    if (matchesJson is Map) {
      // ignore: avoid_print
      print('Claves de /matches: ${matchesJson.keys.toList()}');
    }

    final matches = matchesJson is Map ? matchesJson['matches'] : null;
    expect(matches, isA<List>());
    expect((matches as List).isNotEmpty, isTrue);

    final primerPartido = matches.first;
    expect(primerPartido, isA<Map>());
    final matchId = (primerPartido as Map)['id'];
    expect(matchId, isNotNull);

    final detailResponse = await client.dio.get('/matches/$matchId');

    // ignore: avoid_print
    print('GET /matches/$matchId - status: ${detailResponse.statusCode}');
    final detailJson = detailResponse.data;
    if (detailJson is Map) {
      // ignore: avoid_print
      print('Claves de /matches/$matchId: ${detailJson.keys.toList()}');
    }
  });
}

String _formatDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
