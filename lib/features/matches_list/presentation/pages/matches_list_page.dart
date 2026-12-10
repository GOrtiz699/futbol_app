import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../match_detail/domain/match_detail_domain.dart';
import '../../../match_detail/presentation/pages/match_detail_page.dart';
import '../../domain/matches_list_domain.dart';

class MatchesListPage extends StatefulWidget {
  const MatchesListPage({
    super.key,
    required this.repository,
    required this.detailRepository,
    this.now,
  });

  final MatchesRepository repository;
  final MatchDetailRepository detailRepository;
  final DateTime Function()? now;

  @override
  State<MatchesListPage> createState() => _MatchesListPageState();
}

class _MatchesListPageState extends State<MatchesListPage> {
  late DateTime _selectedDate;
  late Future<List<MatchSummary>> _future;

  @override
  void initState() {
    super.initState();
    _selectedDate = _normalizeDate((widget.now ?? DateTime.now).call());
    _future = widget.repository.getMatchesByDate(_selectedDate);
  }

  void _reintentar() {
    setState(() {
      _future = widget.repository.getMatchesByDate(_selectedDate);
    });
  }

  static DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  bool _sameDate(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'IN_PLAY':
      case 'PAUSED':
        return 'En juego';
      case 'FINISHED':
        return 'Finalizado';
      case 'SCHEDULED':
      case 'TIMED':
        return 'Programado';
      case 'POSTPONED':
        return 'Aplazado';
      case 'CANCELLED':
        return 'Cancelado';
      default:
        return status;
    }
  }

  String _teamInitial(String teamName) {
    final name = teamName.trim();
    return name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
  }

  Future<void> _seleccionarFecha() async {
    final today = _normalizeDate((widget.now ?? DateTime.now).call());
    final chosen = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: today.subtract(const Duration(days: 30)),
      lastDate: today.add(const Duration(days: 30)),
    );

    if (chosen == null) {
      return;
    }

    final selectedDate = _normalizeDate(chosen);
    if (_sameDate(selectedDate, _selectedDate)) {
      return;
    }

    setState(() {
      _selectedDate = selectedDate;
      _future = widget.repository.getMatchesByDate(selectedDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.sports_soccer),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('FOOTBALL APP', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Seleccionar fecha',
            icon: const Icon(Icons.calendar_today),
            onPressed: _seleccionarFecha,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Partidos',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  dateFormat.format(_selectedDate),
                  style: TextStyle(
                    color: AppTheme.verdePrincipal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<MatchSummary>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.verdePrincipal,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  final error = snapshot.error;
                  final message = error is Failure
                      ? error.message
                      : 'No se pudo cargar la lista de partidos.';

                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: theme.colorScheme.error,
                            size: 40,
                          ),
                          const SizedBox(height: 16),
                          Text(message, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _reintentar,
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final matches = snapshot.data ?? [];
                if (matches.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.sports_soccer_outlined,
                            size: 48,
                            color: AppTheme.textoSecundario,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No hay partidos programados en esta fecha',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final groupedMatches = <String, List<MatchSummary>>{};
                for (final match in matches) {
                  groupedMatches
                      .putIfAbsent(match.competitionName, () => [])
                      .add(match);
                }

                final competitionNames = groupedMatches.keys.toList()..sort();
                final timeFormat = DateFormat.Hm();

                return ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${matches.length} ${matches.length == 1 ? 'partido' : 'partidos'}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ),
                    for (final competitionName in competitionNames) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.emoji_events,
                              color: AppTheme.verdePrincipal,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                competitionName,
                                style: theme.textTheme.titleMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (final match
                          in (groupedMatches[competitionName]!..sort(
                            (a, b) => a.localStart.compareTo(b.localStart),
                          )))
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => MatchDetailPage(
                                  matchId: match.id,
                                  repository: widget.detailRepository,
                                ),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Card(
                            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 18,
                                              backgroundColor: AppTheme.divisor,
                                              child: Text(
                                                _teamInitial(match.homeTeam),
                                                style: const TextStyle(
                                                  color:
                                                      AppTheme.textoPrincipal,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                match.homeTeam,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.left,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        width: 72,
                                        child: Text(
                                          match.scoreLabel,
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.headlineMedium
                                              ?.copyWith(
                                                color: AppTheme.verdePrincipal,
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                match.awayTeam,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.right,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            CircleAvatar(
                                              radius: 18,
                                              backgroundColor: AppTheme.divisor,
                                              child: Text(
                                                _teamInitial(match.awayTeam),
                                                style: const TextStyle(
                                                  color:
                                                      AppTheme.textoPrincipal,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      Text(
                                        timeFormat.format(match.localStart),
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: AppTheme.textoSecundario,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      Chip(
                                        label: Text(_statusLabel(match.status)),
                                        visualDensity: VisualDensity.compact,
                                        backgroundColor: AppTheme.divisor,
                                        labelStyle: const TextStyle(
                                          color: AppTheme.textoPrincipal,
                                          fontSize: 12,
                                        ),
                                        side: BorderSide.none,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
