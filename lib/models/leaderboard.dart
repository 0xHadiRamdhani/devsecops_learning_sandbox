import 'dart:convert';
import 'package:flutter/material.dart';

class LeaderboardEntry {
  final int id;
  final String username;
  final int points;
  final int level;
  final List<String> badges;
  final DateTime? lastActive;

  LeaderboardEntry({
    required this.id,
    required this.username,
    required this.points,
    required this.level,
    required this.badges,
    this.lastActive,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      points: json['points'] ?? 0,
      level: json['level'] ?? 1,
      badges: json['badges'] != null && json['badges'].toString().isNotEmpty
          ? List<String>.from(jsonDecode(json['badges'].toString()) ?? [])
          : [],
      lastActive: json['last_active'] != null
          ? DateTime.parse(json['last_active'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'points': points,
      'level': level,
      'badges': badges.isNotEmpty ? jsonEncode(badges) : '[]',
      'last_active': lastActive?.toIso8601String(),
    };
  }

  LeaderboardEntry copyWith({
    int? id,
    String? username,
    int? points,
    int? level,
    List<String>? badges,
    DateTime? lastActive,
  }) {
    return LeaderboardEntry(
      id: id ?? this.id,
      username: username ?? this.username,
      points: points ?? this.points,
      level: level ?? this.level,
      badges: badges ?? this.badges,
      lastActive: lastActive ?? this.lastActive,
    );
  }

  // Helper methods
  String get displayName => username.isNotEmpty ? username : 'Anonymous';

  String get levelText => 'Level $level';

  String get pointsText => '$points points';

  String get formattedPoints {
    if (points >= 1000) {
      return '${(points / 1000).toStringAsFixed(1)}K';
    }
    return points.toString();
  }

  String get rankIcon {
    if (level >= 10) return '👑';
    if (level >= 7) return '💎';
    if (level >= 5) return '🏆';
    if (level >= 3) return '🥇';
    return '🥉';
  }

  Color get rankColor {
    if (level >= 10) return const Color(0xFFFFD700); // Gold
    if (level >= 7) return const Color(0xFFC0C0C0); // Silver
    if (level >= 5) return const Color(0xFFCD7F32); // Bronze
    if (level >= 3) return const Color(0xFF4CAF50); // Green
    return const Color(0xFF9E9E9E); // Grey
  }

  int get badgeCount => badges.length;

  bool get hasBadges => badges.isNotEmpty;

  String get lastActiveText {
    if (lastActive == null) return 'Never';

    final now = DateTime.now();
    final difference = now.difference(lastActive!);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  @override
  String toString() {
    return 'LeaderboardEntry(id: $id, username: $username, points: $points, level: $level)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LeaderboardEntry && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class LeaderboardData {
  final List<LeaderboardEntry> entries;
  final int totalUsers;
  final int currentUserRank;
  final int currentUserPoints;
  final DateTime lastUpdated;

  LeaderboardData({
    required this.entries,
    required this.totalUsers,
    required this.currentUserRank,
    required this.currentUserPoints,
    required this.lastUpdated,
  });

  factory LeaderboardData.fromJson(Map<String, dynamic> json) {
    return LeaderboardData(
      entries: json['entries'] != null
          ? List<LeaderboardEntry>.from(
              json['entries'].map((e) => LeaderboardEntry.fromJson(e)),
            )
          : [],
      totalUsers: json['total_users'] ?? 0,
      currentUserRank: json['current_user_rank'] ?? 0,
      currentUserPoints: json['current_user_points'] ?? 0,
      lastUpdated: json['last_updated'] != null
          ? DateTime.parse(json['last_updated'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'entries': entries.map((e) => e.toJson()).toList(),
      'total_users': totalUsers,
      'current_user_rank': currentUserRank,
      'current_user_points': currentUserPoints,
      'last_updated': lastUpdated.toIso8601String(),
    };
  }

  LeaderboardData copyWith({
    List<LeaderboardEntry>? entries,
    int? totalUsers,
    int? currentUserRank,
    int? currentUserPoints,
    DateTime? lastUpdated,
  }) {
    return LeaderboardData(
      entries: entries ?? this.entries,
      totalUsers: totalUsers ?? this.totalUsers,
      currentUserRank: currentUserRank ?? this.currentUserRank,
      currentUserPoints: currentUserPoints ?? this.currentUserPoints,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  // Helper methods
  bool get isEmpty => entries.isEmpty;
  bool get isNotEmpty => entries.isNotEmpty;

  int get topUsersCount => entries.length;

  LeaderboardEntry? get topUser => entries.isNotEmpty ? entries.first : null;

  List<LeaderboardEntry> get topThree =>
      entries.length > 3 ? entries.sublist(0, 3) : entries;

  List<LeaderboardEntry> get topTen =>
      entries.length > 10 ? entries.sublist(0, 10) : entries;

  bool get isCurrentUserInTop => currentUserRank > 0 && currentUserRank <= 10;

  String get currentUserRankText {
    if (currentUserRank == 0) return 'Not ranked';
    if (currentUserRank == 1) return '🥇 1st';
    if (currentUserRank == 2) return '🥈 2nd';
    if (currentUserRank == 3) return '🥉 3rd';
    return '#$currentUserRank';
  }

  String get currentUserRankSuffix {
    if (currentUserRank == 0) return '';
    if (currentUserRank == 1) return 'st';
    if (currentUserRank == 2) return 'nd';
    if (currentUserRank == 3) return 'rd';
    return 'th';
  }

  int get pointsToNextRank {
    if (currentUserRank <= 1) return 0;
    if (entries.length >= currentUserRank) {
      final nextRankUser =
          entries[currentUserRank - 2]; // -2 because rank is 1-based
      return (nextRankUser.points - currentUserPoints)
          .clamp(0, double.infinity)
          .toInt();
    }
    return 0;
  }

  String get lastUpdatedText {
    final now = DateTime.now();
    final difference = now.difference(lastUpdated);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  @override
  String toString() {
    return 'LeaderboardData(entries: ${entries.length}, totalUsers: $totalUsers, currentUserRank: $currentUserRank)';
  }
}

class LeaderboardFilter {
  final String? category;
  final String? difficulty;
  final String? timeRange;
  final int? limit;

  LeaderboardFilter({
    this.category,
    this.difficulty,
    this.timeRange,
    this.limit,
  });

  LeaderboardFilter copyWith({
    String? category,
    String? difficulty,
    String? timeRange,
    int? limit,
  }) {
    return LeaderboardFilter(
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      timeRange: timeRange ?? this.timeRange,
      limit: limit ?? this.limit,
    );
  }

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (category != null) params['category'] = category;
    if (difficulty != null) params['difficulty'] = difficulty;
    if (timeRange != null) params['time_range'] = timeRange;
    if (limit != null) params['limit'] = limit;
    return params;
  }

  bool get hasFilters =>
      category != null || difficulty != null || timeRange != null;
}

class LeaderboardEntryComparison {
  final LeaderboardEntry currentUser;
  final LeaderboardEntry? higherRanked;
  final LeaderboardEntry? lowerRanked;

  LeaderboardEntryComparison({
    required this.currentUser,
    this.higherRanked,
    this.lowerRanked,
  });

  int get pointsDifferenceHigher =>
      higherRanked != null ? higherRanked!.points - currentUser.points : 0;

  int get pointsDifferenceLower =>
      lowerRanked != null ? currentUser.points - lowerRanked!.points : 0;

  bool get canOvertakeHigher =>
      higherRanked != null && pointsDifferenceHigher <= 50;
  bool get canBeOvertaken => lowerRanked != null && pointsDifferenceLower <= 50;
}
