import 'package:flutter_test/flutter_test.dart';
import 'package:futbol_app/core/error/failures.dart';
import 'package:futbol_app/features/matches_list/data/matches_list_data.dart';
import 'package:mocktail/mocktail.dart';

class MockMatchesRemoteDataSource extends Mock
    implements MatchesRemoteDataSource {}

void main() {
  group('MatchModel', () {
    test('mapea marcadores y permite marcadores nulos', () {
      final scheduled = MatchModel.fromJson(_jsonMarcador());

      expect(scheduled.id, 123);
      expect(scheduled.competitionName, 'La Liga');
      expect(scheduled.homeTeam, 'Equipo A');
      expect(scheduled.awayTeam, 'Equipo B');
      expect(scheduled.status, 'SCHEDULED');
      expect(scheduled.homeScore, isNull);
      expect(scheduled.awayScore, isNull);
      expect(scheduled.scoreLabel, 'vs');
    });

    test('muestra el marcador para partidos finalizados', () {
      final match = MatchModel.fromJson(
        _jsonMarcador(status: 'FINISHED', homeScore: 2, awayScore: 1),
      );

      expect(match.scoreLabel, '2 - 1');
      expect(match.localStart, match.utcDate.toLocal());
    });

    test('rechaza JSON inesperado', () {
      expect(
        () => MatchModel.fromJson({'id': 1}),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('MatchesRepositoryImpl', () {
    test('usa el rango amplio, filtra por fecha local y ordena', () async {
      final dataSource = MockMatchesRemoteDataSource();
      final day = DateTime(2026, 12, 15);
      final matches = [
        MatchModel.fromJson(
          _jsonMarcador(
            id: 2,
            utcDate: DateTime(2026, 12, 15, 16).toUtc().toIso8601String(),
          ),
        ),
        MatchModel.fromJson(
          _jsonMarcador(
            id: 1,
            utcDate: DateTime(2026, 12, 15, 10).toUtc().toIso8601String(),
          ),
        ),
        MatchModel.fromJson(
          _jsonMarcador(
            id: 3,
            utcDate: DateTime(2026, 12, 16, 12).toUtc().toIso8601String(),
          ),
        ),
      ];

      when(
        () => dataSource.getMatches(
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
        ),
      ).thenAnswer((_) async => matches);

      final repository = MatchesRepositoryImpl(dataSource: dataSource);
      final result = await repository.getMatchesByDate(day);

      verify(
        () =>
            dataSource.getMatches(dateFrom: '2026-12-14', dateTo: '2026-12-17'),
      ).called(1);
      expect(result.map((match) => match.id), [1, 2]);
    });
  });

  test('convierte respuestas inesperadas en Failure', () async {
    final dataSource = MockMatchesRemoteDataSource();
    when(
      () => dataSource.getMatches(
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
      ),
    ).thenThrow(const FormatException('respuesta inválida'));

    final repository = MatchesRepositoryImpl(dataSource: dataSource);

    await expectLater(
      repository.getMatchesByDate(DateTime(2026, 12, 15)),
      throwsA(
        isA<Failure>().having(
          (failure) => failure.message,
          'mensaje',
          contains('formato'),
        ),
      ),
    );
  });
}

Map<String, dynamic> _jsonMarcador({
  int id = 123,
  String status = 'SCHEDULED',
  int? homeScore,
  int? awayScore,
  String utcDate = '2026-12-15T20:00:00Z',
}) {
  return {
    'id': id,
    'competition': {'name': 'La Liga'},
    'homeTeam': {'name': 'Equipo A'},
    'awayTeam': {'name': 'Equipo B'},
    'status': status,
    'utcDate': utcDate,
    'score': {
      'fullTime': {'home': homeScore, 'away': awayScore},
    },
  };
}
