import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/player_model.dart';
import '../models/team_model.dart';
import '../models/match_model.dart';

class FootballApiService {
  late final Dio _dio;
  final String _baseUrl = 'https://api-football-v1.p.rapidapi.com/v3';
  late final String _apiKey;

  FootballApiService() {
    _apiKey = dotenv.env['FOOTBALL_API_KEY'] ?? '';
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        headers: {
          'x-rapidapi-host': 'api-football-v1.p.rapidapi.com',
          'x-rapidapi-key': _apiKey,
        },
      ),
    );
  }

  // Get teams from a specific league
  Future<List<Team>> getTeams({required int leagueId, int season = 2024}) async {
    try {
      final response = await _dio.get('/teams', queryParameters: {
        'league': leagueId,
        'season': season,
      });

      if (response.statusCode == 200 && response.data['response'] != null) {
        final List<dynamic> teamsData = response.data['response'];
        return teamsData.map((json) => Team.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error fetching teams: $e');
    }
  }

  // Get players from a specific team
  Future<List<Player>> getPlayersByTeam({
    required int teamId,
    int season = 2024,
  }) async {
    try {
      final response = await _dio.get('/players', queryParameters: {
        'team': teamId,
        'season': season,
      });

      if (response.statusCode == 200 && response.data['response'] != null) {
        final List<dynamic> playersData = response.data['response'];
        return playersData.map((json) => Player.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error fetching players: $e');
    }
  }

  // Get players from a league
  Future<List<Player>> getPlayersByLeague({
    required int leagueId,
    int season = 2024,
    int page = 1,
  }) async {
    try {
      final response = await _dio.get('/players', queryParameters: {
        'league': leagueId,
        'season': season,
        'page': page,
      });

      if (response.statusCode == 200 && response.data['response'] != null) {
        final List<dynamic> playersData = response.data['response'];
        return playersData.map((json) => Player.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error fetching players: $e');
    }
  }

  // Search for a player
  Future<List<Player>> searchPlayer(String name) async {
    try {
      final response = await _dio.get('/players', queryParameters: {
        'search': name,
      });

      if (response.statusCode == 200 && response.data['response'] != null) {
        final List<dynamic> playersData = response.data['response'];
        return playersData.map((json) => Player.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error searching player: $e');
    }
  }

  // Get fixtures (matches) for a league
  Future<List<Match>> getFixtures({
    required int leagueId,
    int season = 2024,
    String? date,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'league': leagueId,
        'season': season,
      };
      
      if (date != null) {
        queryParams['date'] = date;
      }

      final response = await _dio.get('/fixtures', queryParameters: queryParams);

      if (response.statusCode == 200 && response.data['response'] != null) {
        final List<dynamic> fixturesData = response.data['response'];
        return fixturesData.map((json) => Match.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error fetching fixtures: $e');
    }
  }

  // Get live matches
  Future<List<Match>> getLiveMatches() async {
    try {
      final response = await _dio.get('/fixtures', queryParameters: {
        'live': 'all',
      });

      if (response.statusCode == 200 && response.data['response'] != null) {
        final List<dynamic> matchesData = response.data['response'];
        return matchesData.map((json) => Match.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error fetching live matches: $e');
    }
  }

  // Get player statistics
  Future<Player?> getPlayerStats({
    required int playerId,
    int season = 2024,
  }) async {
    try {
      final response = await _dio.get('/players', queryParameters: {
        'id': playerId,
        'season': season,
      });

      if (response.statusCode == 200 &&
          response.data['response'] != null &&
          response.data['response'].isNotEmpty) {
        return Player.fromJson(response.data['response'][0]);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching player stats: $e');
    }
  }

  // Get standings for a league
  Future<List<dynamic>> getStandings({
    required int leagueId,
    int season = 2024,
  }) async {
    try {
      final response = await _dio.get('/standings', queryParameters: {
        'league': leagueId,
        'season': season,
      });

      if (response.statusCode == 200 && response.data['response'] != null) {
        return response.data['response'];
      }
      return [];
    } catch (e) {
      throw Exception('Error fetching standings: $e');
    }
  }
}
