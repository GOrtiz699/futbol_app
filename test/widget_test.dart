// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:futbol_app/main.dart';
import 'package:futbol_app/features/match_detail/domain/match_detail_domain.dart';
import 'package:futbol_app/features/matches_list/domain/matches_list_domain.dart';
import 'package:futbol_app/features/matches_list/presentation/pages/matches_list_page.dart';

void main() {
  testWidgets('La pantalla inicial muestra partidos vacíos', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      FutbolApp(
        repository: _FakeMatchesRepository([]),
        detailRepository: _FakeMatchDetailRepository(),
      ),
    );
    await tester.pump();

    expect(find.text('Partidos'), findsOneWidget);
    expect(
      find.text('No hay partidos programados en esta fecha'),
      findsOneWidget,
    );
  });

  testWidgets('Agrupa partidos por liga', (WidgetTester tester) async {
    final matches = [
      MatchSummary(
        id: 1,
        competitionName: 'La Liga',
        homeTeam: 'Equipo A',
        awayTeam: 'Equipo B',
        status: 'TIMED',
        utcDate: DateTime.utc(2026, 12, 15, 20),
        homeScore: null,
        awayScore: null,
      ),
    ];

    await tester.pumpWidget(
      FutbolApp(
        repository: _FakeMatchesRepository(matches),
        detailRepository: _FakeMatchDetailRepository(),
      ),
    );
    await tester.pump();

    expect(find.text('La Liga'), findsOneWidget);
    expect(find.text('Equipo A'), findsOneWidget);
    expect(find.text('Equipo B'), findsOneWidget);
    expect(find.text('vs'), findsOneWidget);
  });

  testWidgets('Muestra error y permite reintentar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      FutbolApp(
        repository: _FakeMatchesRepository([], shouldFail: true),
        detailRepository: _FakeMatchDetailRepository(),
      ),
    );
    await tester.pump();

    expect(
      find.text('No se pudo cargar la lista de partidos.'),
      findsOneWidget,
    );
    expect(find.text('Reintentar'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pump();
  });

  testWidgets('Cancelar el picker conserva la fecha y no repite la carga', (
    WidgetTester tester,
  ) async {
    final repository = _FakeMatchesRepository([]);

    await tester.pumpWidget(
      MaterialApp(
        home: MatchesListPage(
          repository: repository,
          detailRepository: _FakeMatchDetailRepository(),
          now: () => DateTime(2026, 12, 10, 15),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('10/12/2026'), findsOneWidget);
    expect(repository.requestedDays, [DateTime(2026, 12, 10)]);

    await tester.tap(find.byTooltip('Seleccionar fecha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(repository.requestedDays, [DateTime(2026, 12, 10)]);
    expect(find.text('10/12/2026'), findsOneWidget);
  });

  testWidgets('Reintentar usa la fecha seleccionada', (
    WidgetTester tester,
  ) async {
    final repository = _FakeMatchesRepository([], shouldFail: true);

    await tester.pumpWidget(
      MaterialApp(
        home: MatchesListPage(
          repository: repository,
          detailRepository: _FakeMatchDetailRepository(),
          now: () => DateTime(2026, 12, 10, 15),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Reintentar'));
    await tester.pump();

    expect(repository.requestedDays.length, 2);
    expect(repository.requestedDays.first, repository.requestedDays.last);
  });

  testWidgets('Navegar al detalle y volver conserva la fecha y no recarga', (
    WidgetTester tester,
  ) async {
    final repository = _FakeMatchesRepository([
      MatchSummary(
        id: 42,
        competitionName: 'La Liga',
        homeTeam: 'Equipo A',
        awayTeam: 'Equipo B',
        status: 'TIMED',
        utcDate: DateTime.utc(2026, 12, 15, 20),
        homeScore: null,
        awayScore: null,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: MatchesListPage(
          repository: repository,
          detailRepository: _FakeMatchDetailRepository(),
          now: () => DateTime(2026, 12, 10, 15),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Equipo A'));
    await tester.pumpAndSettle();
    expect(find.text('Detalle del partido'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('10/12/2026'), findsOneWidget);
    expect(find.text('Equipo A'), findsOneWidget);
    expect(repository.requestedDays, [DateTime(2026, 12, 10)]);
  });
}

class _FakeMatchesRepository implements MatchesRepository {
  _FakeMatchesRepository(this.matches, {this.shouldFail = false});

  final List<MatchSummary> matches;
  final bool shouldFail;
  int _calls = 0;
  final requestedDays = <DateTime>[];

  @override
  Future<List<MatchSummary>> getMatchesByDate(DateTime day) async {
    _calls++;
    requestedDays.add(DateTime(day.year, day.month, day.day));
    if (shouldFail && _calls == 1) {
      throw Exception('Error de prueba');
    }
    return matches;
  }
}

class _FakeMatchDetailRepository implements MatchDetailRepository {
  @override
  Future<MatchDetail> getMatchById(int id) async {
    return MatchDetail(
      id: id,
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
    );
  }
}
