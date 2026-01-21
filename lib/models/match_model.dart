class Match {
  final String id;
  final String homeTeam;
  final String awayTeam;
  final String homeTeamLogo;
  final String awayTeamLogo;
  final int homeScore;
  final int awayScore;
  final String status;
  final DateTime matchDate;
  final String venue;
  final int? elapsed;

  Match({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    required this.homeTeamLogo,
    required this.awayTeamLogo,
    required this.homeScore,
    required this.awayScore,
    required this.status,
    required this.matchDate,
    this.venue = '',
    this.elapsed,
  });

  factory Match.fromJson(Map<String, dynamic> json) {
    final fixture = json['fixture'] ?? {};
    final teams = json['teams'] ?? {};
    final goals = json['goals'] ?? {};
    final score = json['score'] ?? {};

    return Match(
      id: fixture['id']?.toString() ?? json['id']?.toString() ?? '',
      homeTeam: teams['home']?['name'] ?? json['homeTeam'] ?? '',
      awayTeam: teams['away']?['name'] ?? json['awayTeam'] ?? '',
      homeTeamLogo: teams['home']?['logo'] ?? json['homeTeamLogo'] ?? '',
      awayTeamLogo: teams['away']?['logo'] ?? json['awayTeamLogo'] ?? '',
      homeScore: goals['home'] ?? json['homeScore'] ?? 0,
      awayScore: goals['away'] ?? json['awayScore'] ?? 0,
      status: fixture['status']?['short'] ?? json['status'] ?? 'NS',
      matchDate: DateTime.tryParse(fixture['date'] ?? json['matchDate'] ?? '') ?? DateTime.now(),
      venue: fixture['venue']?['name'] ?? json['venue'] ?? '',
      elapsed: fixture['status']?['elapsed'] ?? json['elapsed'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'homeTeam': homeTeam,
      'awayTeam': awayTeam,
      'homeTeamLogo': homeTeamLogo,
      'awayTeamLogo': awayTeamLogo,
      'homeScore': homeScore,
      'awayScore': awayScore,
      'status': status,
      'matchDate': matchDate.toIso8601String(),
      'venue': venue,
      'elapsed': elapsed,
    };
  }

  bool get isLive => status == 'LIVE' || status == '1H' || status == '2H' || status == 'HT';
  bool get isFinished => status == 'FT' || status == 'AET' || status == 'PEN';
  bool get isScheduled => status == 'NS' || status == 'TBD' || status == 'PST';

  Match copyWith({
    String? id,
    String? homeTeam,
    String? awayTeam,
    String? homeTeamLogo,
    String? awayTeamLogo,
    int? homeScore,
    int? awayScore,
    String? status,
    DateTime? matchDate,
    String? venue,
    int? elapsed,
  }) {
    return Match(
      id: id ?? this.id,
      homeTeam: homeTeam ?? this.homeTeam,
      awayTeam: awayTeam ?? this.awayTeam,
      homeTeamLogo: homeTeamLogo ?? this.homeTeamLogo,
      awayTeamLogo: awayTeamLogo ?? this.awayTeamLogo,
      homeScore: homeScore ?? this.homeScore,
      awayScore: awayScore ?? this.awayScore,
      status: status ?? this.status,
      matchDate: matchDate ?? this.matchDate,
      venue: venue ?? this.venue,
      elapsed: elapsed ?? this.elapsed,
    );
  }
}
