import 'package:flutter_test/flutter_test.dart';
import 'package:futbol_app/core/error/failures.dart';
import 'package:futbol_app/features/match_detail/data/match_detail_data.dart';
import 'package:futbol_app/features/match_detail/domain/match_detail_domain.dart';
import 'package:futbol_app/features/match_detail/presentation/pages/match_detail_page.dart';
import 'package:mocktail/mocktail.dart';
import 'package:material_ui/material_ui.dart';

class MockMatchDetailRepository extends Mock implements MatchDetailRepository {}

void main() {
  group('MatchDetailModel', () {
    test('mapea campos opcionales ausentes', () {
      final detail = MatchDetailModel.fromJson({
        'id': 42,
        'utcDate': '2026-12-15T20:00:00Z',
        'status': 'TIMED',
        'homeTeam': {'name': 'Equipo A'},
        'awayTeam': {'name': 'Equipo B'},
        'competition': {'name': 'La Liga'},
      });

      expect(detail.country, isNull);
      expect(detail.matchday, isNull);
      expect(detail.venue, isNull);
      expect(detail.homeScore, isNull);
      expect(detail.awayScore, isNull);
      expect(detail.scoreLabel, 'vs');
    });

    test('rechaza campos obligatorios ausentes', () {
      expect(
        () => MatchDetailModel.fromJson({
          'id': 42,
          'utcDate': '2026-12-15T20:00:00Z',
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });

  test('convierte respuesta inesperada en Failure', () async {
    final dataSource = MockMatchDetailDataSource();
    when(() => dataSource.getMatchById(any()))
        .thenThrow(const FormatException('respuesta inválida'));

    final repository = MatchDetailRepositoryImpl(dataSource: dataSource);

    await expectLater(repository.getMatchById(42), throwsA(isA<Failure>()));
  });

  testWidgets('oculta jornada y estadio vacíos', (tester) async {
    final repository = MockMatchDetailRepository();
    when(() => repository.getMatchById(42)).thenAnswer(
      (_) async => MatchDetail(
        id: 42,
        homeTeam: 'Equipo A',
        awayTeam: 'Equipo B',
        status: 'TIMED',
        utcDate: DateTime.utc(2026, 12, 15, 20),
        homeScore: null,
        awayScore: null,
        competitionName: 'La Liga',
        country: null,
        matchday: null,
        venue: null,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: MatchDetailPage(matchId: 42, repository: repository)),
    );
    await tester.pump();

    expect(find.text('La Liga'), findsOneWidget);
    expect(find.textContaining('Jornada'), findsNothing);
    expect(find.text(''), findsNothing);
  });
}

class MockMatchDetailDataSource extends Mock
    implements MatchDetailRemoteDataSource {}
