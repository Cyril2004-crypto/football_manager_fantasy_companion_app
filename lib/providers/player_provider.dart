import 'package:flutter/foundation.dart';
import '../models/player_model.dart';
import '../services/football_api_service.dart';

class PlayerProvider extends ChangeNotifier {
  final FootballApiService _apiService = FootballApiService();

  List<Player> _players = [];
  List<Player> _filteredPlayers = [];
  bool _isLoading = false;
  String _errorMessage = '';
  String _searchQuery = '';
  String _selectedPosition = 'All';

  List<Player> get players => _filteredPlayers.isEmpty && _searchQuery.isEmpty && _selectedPosition == 'All'
      ? _players
      : _filteredPlayers;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedPosition => _selectedPosition;

  // Fetch players from a league (e.g., Premier League = 39)
  Future<void> fetchPlayers({int leagueId = 39, int page = 1}) async {
    try {
      _isLoading = true;
      notifyListeners();

      final fetchedPlayers = await _apiService.getPlayersByLeague(
        leagueId: leagueId,
        page: page,
      );

      if (page == 1) {
        _players = fetchedPlayers;
      } else {
        _players.addAll(fetchedPlayers);
      }

      _applyFilters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Fetch players from a specific team
  Future<void> fetchPlayersByTeam(int teamId) async {
    try {
      _isLoading = true;
      notifyListeners();

      _players = await _apiService.getPlayersByTeam(teamId: teamId);
      _applyFilters();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Search players
  Future<void> searchPlayers(String query) async {
    if (query.isEmpty) {
      _searchQuery = '';
      _applyFilters();
      notifyListeners();
      return;
    }

    try {
      _isLoading = true;
      _searchQuery = query;
      notifyListeners();

      final searchResults = await _apiService.searchPlayer(query);
      _players = searchResults;
      _applyFilters();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Filter by position
  void filterByPosition(String position) {
    _selectedPosition = position;
    _applyFilters();
    notifyListeners();
  }

  // Apply all filters
  void _applyFilters() {
    _filteredPlayers = _players.where((player) {
      final matchesPosition = _selectedPosition == 'All' ||
          player.position.toLowerCase().contains(_selectedPosition.toLowerCase());
      
      final matchesSearch = _searchQuery.isEmpty ||
          player.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          player.team.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchesPosition && matchesSearch;
    }).toList();
  }

  // Get player details
  Future<Player?> getPlayerStats(int playerId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final player = await _apiService.getPlayerStats(playerId: playerId);

      _isLoading = false;
      notifyListeners();
      return player;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Sort players
  void sortPlayers(String sortBy) {
    switch (sortBy) {
      case 'price_asc':
        _filteredPlayers.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        _filteredPlayers.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'points_desc':
        _filteredPlayers.sort((a, b) => b.points.compareTo(a.points));
        break;
      case 'name_asc':
        _filteredPlayers.sort((a, b) => a.name.compareTo(b.name));
        break;
      default:
        break;
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _selectedPosition = 'All';
    _applyFilters();
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
