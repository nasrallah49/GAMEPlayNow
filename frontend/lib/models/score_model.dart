class LeaderboardEntry {
  final String id;
  final String gameId;
  final String userId;
  final int points;
  final int? rank;
  final String submittedAt;
  final String? pseudo;
  final String? avatarUrl;

  LeaderboardEntry({
    required this.id,
    required this.gameId,
    required this.userId,
    required this.points,
    this.rank,
    required this.submittedAt,
    this.pseudo,
    this.avatarUrl,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      id: json['id'],
      gameId: json['game_id'],
      userId: json['user_id'],
      points: json['points'],
      rank: json['rank'],
      submittedAt: json['submitted_at'],
      pseudo: json['pseudo'],
      avatarUrl: json['avatar_url'],
    );
  }
}
