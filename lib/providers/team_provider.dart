import 'package:flutter/foundation.dart';
import '../models/fantasy_team_model.dart';
import '../models/player_model.dart';
import '../services/firestore_service.dart';

class TeamProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  FantasyTeam? _fantasyTeam;
  bool _isLoading = false;
  String _errorMessage = '';

  FantasyTeam? get fantasyTeam => _fantasyTeam;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  List<Player> get players => _fantasyTeam?.players ?? [];
  double get totalValue => _fantasyTeam?.totalValue ?? 0.0;
  int get totalPoints => _fantasyTeam?.totalPoints ?? 0;
  bool get isTeamValid => _fantasyTeam?.isValidTeam ?? false;

  Future<void> loadTeam(String userId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final teams = await _firestoreService.getUserFantasyTeams(userId);
      if (teams.isNotEmpty) {
        _fantasyTeam = teams.first;
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> createTeam(String userId, String teamName) async {
    try {
      _isLoading = true;
      notifyListeners();

      final team = FantasyTeam(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        teamName: teamName,
        players: [],
      );

      await _firestoreService.saveFantasyTeam(team);
      _fantasyTeam = team;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> addPlayer(Player player) async {
    if (_fantasyTeam == null) return false;

    try {
      // Check if team is full
      if (_fantasyTeam!.players.length >= 11) {
        _errorMessage = 'Team is full. Maximum 11 players allowed.';
        notifyListeners();
        return false;
      }

      // Check budget constraint
      final newTotalValue = _fantasyTeam!.totalValue + player.price;
      if (newTotalValue > 100.0) {
        _errorMessage = 'Not enough budget. Total budget is 100.0';
        notifyListeners();
        return false;
      }

      // Check position constraints
      final positionCount = _fantasyTeam!.players
          .where((p) => p.position == player.position)
          .length;

      if (player.position == 'Goalkeeper' && positionCount >= 1) {
        _errorMessage = 'Maximum 1 goalkeeper allowed.';
        notifyListeners();
        return false;
      }

      // Check if player already exists
      if (_fantasyTeam!.players.any((p) => p.id == player.id)) {
        _errorMessage = 'Player already in team.';
        notifyListeners();
        return false;
      }

      final updatedPlayers = [..._fantasyTeam!.players, player];
      final updatedTotalValue = newTotalValue;
      final updatedTotalPoints = _fantasyTeam!.totalPoints + player.points;

      _fantasyTeam = _fantasyTeam!.copyWith(
        players: updatedPlayers,
        totalValue: updatedTotalValue,
        totalPoints: updatedTotalPoints,
        updatedAt: DateTime.now(),
      );

      await _firestoreService.saveFantasyTeam(_fantasyTeam!);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> removePlayer(String playerId) async {
    if (_fantasyTeam == null) return;

    try {
      final playerToRemove = _fantasyTeam!.players.firstWhere(
        (p) => p.id == playerId,
      );

      final updatedPlayers = _fantasyTeam!.players
          .where((p) => p.id != playerId)
          .toList();

      _fantasyTeam = _fantasyTeam!.copyWith(
        players: updatedPlayers,
        totalValue: _fantasyTeam!.totalValue - playerToRemove.price,
        totalPoints: _fantasyTeam!.totalPoints - playerToRemove.points,
        updatedAt: DateTime.now(),
      );

      await _firestoreService.saveFantasyTeam(_fantasyTeam!);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateTeamName(String newName) async {
    if (_fantasyTeam == null) return;

    try {
      _fantasyTeam = _fantasyTeam!.copyWith(
        teamName: newName,
        updatedAt: DateTime.now(),
      );

      await _firestoreService.saveFantasyTeam(_fantasyTeam!);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> clearTeam() async {
    if (_fantasyTeam == null) return;

    try {
      _fantasyTeam = _fantasyTeam!.copyWith(
        players: [],
        totalValue: 0.0,
        totalPoints: 0,
        updatedAt: DateTime.now(),
      );

      await _firestoreService.saveFantasyTeam(_fantasyTeam!);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
