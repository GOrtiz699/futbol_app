class MatchSummary {
  const MatchSummary({
    required this.id,
    required this.competitionName,
    required this.homeTeam,
    required this.awayTeam,
    required this.status,
    required this.utcDate,
    required this.homeScore,
    required this.awayScore,
  });

  final int id;
  final String competitionName;
  final String homeTeam;
  final String awayTeam;
  final String status;
  final DateTime utcDate;
  final int? homeScore;
  final int? awayScore;

  String get scoreLabel {
    const scheduledStatuses = {'SCHEDULED', 'TIMED', 'POSTPONED', 'CANCELLED'};

    if (scheduledStatuses.contains(status) ||
        homeScore == null ||
        awayScore == null) {
      return 'vs';
    }

    return '$homeScore - $awayScore';
  }

  DateTime get localStart => utcDate.toLocal();
}

abstract class MatchesRepository {
  Future<List<MatchSummary>> getMatchesByDate(DateTime day);
}
