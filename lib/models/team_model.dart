class Team {
  final String id;
  final String name;
  final String logo;
  final String country;
  final String founded;
  final String venue;

  Team({
    required this.id,
    required this.name,
    required this.logo,
    this.country = '',
    this.founded = '',
    this.venue = '',
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id']?.toString() ?? json['team']?['id']?.toString() ?? '',
      name: json['name'] ?? json['team']?['name'] ?? '',
      logo: json['logo'] ?? json['team']?['logo'] ?? '',
      country: json['country'] ?? json['team']?['country'] ?? '',
      founded: json['founded']?.toString() ?? json['team']?['founded']?.toString() ?? '',
      venue: json['venue'] ?? json['venue']?['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logo': logo,
      'country': country,
      'founded': founded,
      'venue': venue,
    };
  }

  Team copyWith({
    String? id,
    String? name,
    String? logo,
    String? country,
    String? founded,
    String? venue,
  }) {
    return Team(
      id: id ?? this.id,
      name: name ?? this.name,
      logo: logo ?? this.logo,
      country: country ?? this.country,
      founded: founded ?? this.founded,
      venue: venue ?? this.venue,
    );
  }
}
