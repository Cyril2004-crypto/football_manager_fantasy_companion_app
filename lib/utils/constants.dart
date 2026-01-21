class Constants {
  // API Configuration
  static const String footballApiBaseUrl = 'https://api-football-v1.p.rapidapi.com/v3';
  static const String footballApiHost = 'api-football-v1.p.rapidapi.com';

  // League IDs (API-Football)
  static const int premierLeagueId = 39;
  static const int championsLeagueId = 2;
  static const int laLigaId = 140;
  static const int bundesligaId = 78;
  static const int serieAId = 135;
  static const int ligue1Id = 61;

  // Season
  static const int currentSeason = 2024;

  // Fantasy Team Constraints
  static const double maxBudget = 100.0;
  static const int maxPlayers = 11;
  static const int maxGoalkeepers = 1;
  static const int maxDefenders = 5;
  static const int maxMidfielders = 5;
  static const int maxForwards = 3;
  static const int minDefenders = 3;
  static const int minMidfielders = 2;
  static const int minForwards = 1;

  // Positions
  static const List<String> positions = [
    'All',
    'Goalkeeper',
    'Defender',
    'Midfielder',
    'Attacker',
  ];

  // Formations
  static const List<String> formations = [
    '4-3-3',
    '4-4-2',
    '3-5-2',
    '3-4-3',
    '4-2-3-1',
    '5-3-2',
  ];

  // Match Status
  static const String matchStatusNotStarted = 'NS';
  static const String matchStatusFirstHalf = '1H';
  static const String matchStatusHalfTime = 'HT';
  static const String matchStatusSecondHalf = '2H';
  static const String matchStatusFinished = 'FT';
  static const String matchStatusLive = 'LIVE';

  // Error Messages
  static const String networkError = 'Network error. Please check your connection.';
  static const String genericError = 'Something went wrong. Please try again.';
  static const String authError = 'Authentication failed. Please try again.';
  static const String teamFullError = 'Team is full. Maximum 11 players allowed.';
  static const String budgetExceededError = 'Budget exceeded. Maximum budget is 100.0';
  static const String playerExistsError = 'Player already in team.';

  // Cache Duration
  static const Duration cacheDuration = Duration(hours: 1);
  
  // Refresh Intervals
  static const Duration liveMatchRefreshInterval = Duration(seconds: 30);
  static const Duration fixturesRefreshInterval = Duration(minutes: 5);
}
