import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/match_detail_domain.dart';

class MatchDetailPage extends StatefulWidget {
  const MatchDetailPage({
    super.key,
    required this.matchId,
    required this.repository,
  });

  final int matchId;
  final MatchDetailRepository repository;

  @override
  State<MatchDetailPage> createState() => _MatchDetailPageState();
}

class _MatchDetailPageState extends State<MatchDetailPage> {
  late Future<MatchDetail> _future;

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

  @override
  void initState() {
    super.initState();
    _future = widget.repository.getMatchById(widget.matchId);
  }

  void _reintentar() {
    setState(() {
      _future = widget.repository.getMatchById(widget.matchId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del partido')),
      body: FutureBuilder<MatchDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.verdePrincipal),
            );
          }

          if (snapshot.hasError) {
            final error = snapshot.error;
            final message = error is Failure
                ? error.message
                : 'No se pudo cargar el detalle del partido.';

            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: theme.colorScheme.error,
                      size: 44,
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

          final detail = snapshot.data;
          if (detail == null) {
            return const Center(
              child: Text('No se pudo cargar el detalle del partido.'),
            );
          }

          final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
          final country = detail.country?.trim();
          final competitionLabel = country == null || country.isEmpty
              ? detail.competitionName
              : '${detail.competitionName} · $country';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  competitionLabel,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  color: AppTheme.tarjeta,
                  margin: EdgeInsets.zero,
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 20,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: AppTheme.divisor,
                                child: Text(
                                  _teamInitial(detail.homeTeam),
                                  style: const TextStyle(
                                    color: AppTheme.textoPrincipal,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                detail.homeTeam,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 92,
                          child: Column(
                            children: [
                              Text(
                                detail.scoreLabel,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: AppTheme.verdePrincipal,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Chip(
                                label: Text(_statusLabel(detail.status)),
                                visualDensity: VisualDensity.compact,
                                backgroundColor: AppTheme.divisor,
                                side: BorderSide.none,
                                labelStyle: const TextStyle(
                                  color: AppTheme.textoPrincipal,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: AppTheme.divisor,
                                child: Text(
                                  _teamInitial(detail.awayTeam),
                                  style: const TextStyle(
                                    color: AppTheme.textoPrincipal,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                detail.awayTeam,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  color: AppTheme.tarjeta,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              color: AppTheme.verdePrincipal,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                dateFormat.format(detail.localStart),
                                style: theme.textTheme.bodyLarge,
                              ),
                            ),
                          ],
                        ),
                        if (detail.venue != null &&
                            detail.venue!.trim().isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.stadium,
                                color: AppTheme.verdePrincipal,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  detail.venue!.trim(),
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (detail.matchday != null) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.format_list_numbered,
                                color: AppTheme.verdePrincipal,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Jornada ${detail.matchday}',
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
