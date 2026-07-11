class Team {
  final String id;
  final String name;
  final String description;
  final int memberCount;

  Team({
    required this.id,
    required this.name,
    required this.description,
    required this.memberCount,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      memberCount: json['memberCount'] ?? 0,
    );
  }
}
