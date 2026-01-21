import 'package:flutter/foundation.dart';
import '../models/match_model.dart';
import '../services/football_api_service.dart';

class MatchProvider extends ChangeNotifier {
  final FootballApiService _apiService = FootballApiService();

  List<Match> _fixtures = [];
  List<Match> _liveMatches = [];
  bool _isLoading = false;
  bool _isLoadingLive = false;
  String _errorMessage = '';

  List<Match> get fixtures => _fixtures;
  List<Match> get liveMatches => _liveMatches;
  bool get isLoading => _isLoading;
  bool get isLoadingLive => _isLoadingLive;
  String get errorMessage => _errorMessage;

  // Fetch fixtures for a league
  Future<void> fetchFixtures({
    int leagueId = 39,
    String? date,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      _fixtures = await _apiService.getFixtures(
        leagueId: leagueId,
        date: date,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Fetch live matches
  Future<void> fetchLiveMatches() async {
    try {
      _isLoadingLive = true;
      notifyListeners();

      _liveMatches = await _apiService.getLiveMatches();

      _isLoadingLive = false;
      notifyListeners();
    } catch (e) {
      _isLoadingLive = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Get upcoming fixtures
  List<Match> get upcomingFixtures {
    return _fixtures
        .where((match) => match.isScheduled)
        .toList()
      ..sort((a, b) => a.matchDate.compareTo(b.matchDate));
  }

  // Get finished matches
  List<Match> get finishedMatches {
    return _fixtures
        .where((match) => match.isFinished)
        .toList()
      ..sort((a, b) => b.matchDate.compareTo(a.matchDate));
  }

  // Get today's fixtures
  List<Match> get todayFixtures {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    return _fixtures.where((match) {
      final matchDay = DateTime(
        match.matchDate.year,
        match.matchDate.month,
        match.matchDate.day,
      );
      return matchDay == today;
    }).toList()
      ..sort((a, b) => a.matchDate.compareTo(b.matchDate));
  }

  // Auto-refresh live matches
  void startLiveMatchesRefresh() {
    Future.delayed(const Duration(seconds: 30), () {
      fetchLiveMatches();
      if (_liveMatches.isNotEmpty) {
        startLiveMatchesRefresh();
      }
    });
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
