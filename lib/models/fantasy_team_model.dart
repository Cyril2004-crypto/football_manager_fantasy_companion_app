import 'player_model.dart';

class FantasyTeam {
  final String id;
  final String userId;
  final String teamName;
  final List<Player> players;
  final double totalValue;
  final int totalPoints;
  final String formation;
  final DateTime createdAt;
  final DateTime updatedAt;

  FantasyTeam({
    required this.id,
    required this.userId,
    required this.teamName,
    required this.players,
    this.totalValue = 0.0,
    this.totalPoints = 0,
    this.formation = '4-3-3',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory FantasyTeam.fromJson(Map<String, dynamic> json) {
    return FantasyTeam(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      teamName: json['teamName'] ?? 'My Team',
      players: (json['players'] as List<dynamic>?)
              ?.map((p) => Player.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
      totalValue: (json['totalValue'] ?? 0.0).toDouble(),
      totalPoints: json['totalPoints'] ?? 0,
      formation: json['formation'] ?? '4-3-3',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'teamName': teamName,
      'players': players.map((p) => p.toJson()).toList(),
      'totalValue': totalValue,
      'totalPoints': totalPoints,
      'formation': formation,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  int get goalkeepers =>
      players.where((p) => p.position == 'Goalkeeper').length;
  int get defenders => players.where((p) => p.position == 'Defender').length;
  int get midfielders =>
      players.where((p) => p.position == 'Midfielder').length;
  int get forwards => players.where((p) => p.position == 'Attacker').length;

  bool get isValidTeam => players.length == 11 && goalkeepers == 1;

  FantasyTeam copyWith({
    String? id,
    String? userId,
    String? teamName,
    List<Player>? players,
    double? totalValue,
    int? totalPoints,
    String? formation,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FantasyTeam(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      teamName: teamName ?? this.teamName,
      players: players ?? this.players,
      totalValue: totalValue ?? this.totalValue,
      totalPoints: totalPoints ?? this.totalPoints,
      formation: formation ?? this.formation,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
