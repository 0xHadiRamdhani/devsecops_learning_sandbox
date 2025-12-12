import 'dart:convert';

class User {
  final int id;
  final String username;
  final String email;
  final int points;
  final int level;
  final List<String> badges;
  final DateTime createdAt;
  final String? token;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.points,
    required this.level,
    required this.badges,
    required this.createdAt,
    this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      points: json['points'] ?? 0,
      level: json['level'] ?? 1,
      badges: json['badges'] != null && json['badges'].toString().isNotEmpty
          ? List<String>.from(jsonDecode(json['badges'].toString()) ?? [])
          : [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'points': points,
      'level': level,
      'badges': badges.isNotEmpty ? jsonEncode(badges) : '[]',
      'created_at': createdAt.toIso8601String(),
      'token': token,
    };
  }

  User copyWith({
    int? id,
    String? username,
    String? email,
    int? points,
    int? level,
    List<String>? badges,
    DateTime? createdAt,
    String? token,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      points: points ?? this.points,
      level: level ?? this.level,
      badges: badges ?? this.badges,
      createdAt: createdAt ?? this.createdAt,
      token: token ?? this.token,
    );
  }

  // Helper methods
  bool get isAuthenticated => token != null && token!.isNotEmpty;

  String get displayName => username.isNotEmpty ? username : 'User';

  String get levelText => 'Level $level';

  String get pointsText => '$points points';

  String get formattedPoints {
    if (points >= 1000) {
      return '${(points / 1000).toStringAsFixed(1)}K';
    }
    return points.toString();
  }

  int get pointsToNextLevel {
    return (level * 100) - points;
  }

  double get levelProgress {
    final currentLevelPoints = (level - 1) * 100;
    final nextLevelPoints = level * 100;
    final progress =
        (points - currentLevelPoints) / (nextLevelPoints - currentLevelPoints);
    return progress.clamp(0.0, 1.0);
  }

  List<String> get unlockedBadges {
    return badges.where((badge) => badge.isNotEmpty).toList();
  }

  int get unlockedBadgesCount => unlockedBadges.length;

  bool hasBadge(String badgeName) {
    return badges.contains(badgeName);
  }

  User addBadge(String badgeName) {
    if (!hasBadge(badgeName)) {
      final newBadges = List<String>.from(badges)..add(badgeName);
      return copyWith(badges: newBadges);
    }
    return this;
  }

  User removeBadge(String badgeName) {
    if (hasBadge(badgeName)) {
      final newBadges = List<String>.from(badges)..remove(badgeName);
      return copyWith(badges: newBadges);
    }
    return this;
  }

  User addPoints(int pointsToAdd) {
    final newPoints = points + pointsToAdd;
    final newLevel = (newPoints ~/ 100) + 1;
    return copyWith(points: newPoints, level: newLevel);
  }

  User removePoints(int pointsToRemove) {
    final newPoints = (points - pointsToRemove).clamp(0, points);
    final newLevel = (newPoints ~/ 100) + 1;
    return copyWith(points: newPoints, level: newLevel);
  }

  @override
  String toString() {
    return 'User(id: $id, username: $username, email: $email, points: $points, level: $level, badges: $badges)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User &&
        other.id == id &&
        other.username == username &&
        other.email == email;
  }

  @override
  int get hashCode {
    return id.hashCode ^ username.hashCode ^ email.hashCode;
  }
}

// Helper function for JSON decoding
dynamic jsonDecode(String source) {
  // Simple JSON decoder for basic use cases
  if (source.startsWith('[') && source.endsWith(']')) {
    // Array
    final content = source.substring(1, source.length - 1);
    if (content.isEmpty) return [];
    return content.split(',').map((e) => e.trim().replaceAll('"', '')).toList();
  }
  return [];
}
