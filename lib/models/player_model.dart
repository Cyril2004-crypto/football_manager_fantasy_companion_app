class Player {
  final String id;
  final String name;
  final String team;
  final String teamId;
  final String position;
  final double price;
  final int points;
  final int goalsScored;
  final int assists;
  final String photo;
  final String nationality;
  final int age;
  final int minutesPlayed;
  final double rating;

  Player({
    required this.id,
    required this.name,
    required this.team,
    required this.teamId,
    required this.position,
    required this.price,
    required this.points,
    this.goalsScored = 0,
    this.assists = 0,
    this.photo = '',
    this.nationality = '',
    this.age = 0,
    this.minutesPlayed = 0,
    this.rating = 0.0,
  });

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? json['player']?['name'] ?? '',
      team: json['team'] ?? json['statistics']?[0]?['team']?['name'] ?? '',
      teamId: json['teamId']?.toString() ?? json['statistics']?[0]?['team']?['id']?.toString() ?? '',
      position: json['position'] ?? json['statistics']?[0]?['games']?['position'] ?? 'Unknown',
      price: (json['price'] ?? 10.0).toDouble(),
      points: json['points'] ?? 0,
      goalsScored: json['goalsScored'] ?? json['statistics']?[0]?['goals']?['total'] ?? 0,
      assists: json['assists'] ?? json['statistics']?[0]?['goals']?['assists'] ?? 0,
      photo: json['photo'] ?? json['player']?['photo'] ?? '',
      nationality: json['nationality'] ?? json['player']?['nationality'] ?? '',
      age: json['age'] ?? json['player']?['age'] ?? 0,
      minutesPlayed: json['minutesPlayed'] ?? json['statistics']?[0]?['games']?['minutes'] ?? 0,
      rating: double.tryParse(json['rating']?.toString() ?? json['statistics']?[0]?['games']?['rating']?.toString() ?? '0.0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'team': team,
      'teamId': teamId,
      'position': position,
      'price': price,
      'points': points,
      'goalsScored': goalsScored,
      'assists': assists,
      'photo': photo,
      'nationality': nationality,
      'age': age,
      'minutesPlayed': minutesPlayed,
      'rating': rating,
    };
  }

  Player copyWith({
    String? id,
    String? name,
    String? team,
    String? teamId,
    String? position,
    double? price,
    int? points,
    int? goalsScored,
    int? assists,
    String? photo,
    String? nationality,
    int? age,
    int? minutesPlayed,
    double? rating,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      team: team ?? this.team,
      teamId: teamId ?? this.teamId,
      position: position ?? this.position,
      price: price ?? this.price,
      points: points ?? this.points,
      goalsScored: goalsScored ?? this.goalsScored,
      assists: assists ?? this.assists,
      photo: photo ?? this.photo,
      nationality: nationality ?? this.nationality,
      age: age ?? this.age,
      minutesPlayed: minutesPlayed ?? this.minutesPlayed,
      rating: rating ?? this.rating,
    );
  }
}
