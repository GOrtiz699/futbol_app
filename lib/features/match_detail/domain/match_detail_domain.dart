class MatchDetail {
  const MatchDetail({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    required this.status,
    required this.utcDate,
    required this.homeScore,
    required this.awayScore,
    required this.competitionName,
    required this.country,
    required this.matchday,
    required this.venue,
  });

  final int id;
  final String homeTeam;
  final String awayTeam;
  final String status;
  final DateTime utcDate;
  final int? homeScore;
  final int? awayScore;
  final String competitionName;
  final String? country;
  final int? matchday;
  final String? venue;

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

abstract class MatchDetailRepository {
  Future<MatchDetail> getMatchById(int id);
}
