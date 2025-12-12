import 'dart:convert';
import 'package:flutter/material.dart';

class Challenge {
  final int id;
  final String title;
  final String description;
  final String vulnerabilityType;
  final String difficulty;
  final int points;
  final String vulnerableCode;
  final String expectedPayload;
  final String fixCode;
  final List<String> hints;
  final String learningObjective;
  final DateTime createdAt;

  Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.vulnerabilityType,
    required this.difficulty,
    required this.points,
    required this.vulnerableCode,
    required this.expectedPayload,
    required this.fixCode,
    required this.hints,
    required this.learningObjective,
    required this.createdAt,
  });

  factory Challenge.fromJson(Map<String, dynamic> json) {
    return Challenge(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      vulnerabilityType: json['vulnerability_type'] ?? '',
      difficulty: json['difficulty'] ?? 'easy',
      points: json['points'] ?? 0,
      vulnerableCode: json['vulnerable_code'] ?? '',
      expectedPayload: json['expected_payload'] ?? '',
      fixCode: json['fix_code'] ?? '',
      hints: json['hints'] != null
          ? List<String>.from(jsonDecode(json['hints']) ?? [])
          : [],
      learningObjective:
          json['learning_objective'] ?? 'Learn about security vulnerabilities',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'vulnerability_type': vulnerabilityType,
      'difficulty': difficulty,
      'points': points,
      'vulnerable_code': vulnerableCode,
      'expected_payload': expectedPayload,
      'fix_code': fixCode,
      'hints': jsonEncode(hints),
      'learning_objective': learningObjective,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Challenge copyWith({
    int? id,
    String? title,
    String? description,
    String? vulnerabilityType,
    String? difficulty,
    int? points,
    String? vulnerableCode,
    String? expectedPayload,
    String? fixCode,
    List<String>? hints,
    String? learningObjective,
    DateTime? createdAt,
  }) {
    return Challenge(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      vulnerabilityType: vulnerabilityType ?? this.vulnerabilityType,
      difficulty: difficulty ?? this.difficulty,
      points: points ?? this.points,
      vulnerableCode: vulnerableCode ?? this.vulnerableCode,
      expectedPayload: expectedPayload ?? this.expectedPayload,
      fixCode: fixCode ?? this.fixCode,
      hints: hints ?? this.hints,
      learningObjective: learningObjective ?? this.learningObjective,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Helper methods
  String get vulnerabilityTypeDisplayName {
    return vulnerabilityType.replaceAll('_', ' ').toUpperCase();
  }

  String get difficultyDisplayName {
    return difficulty.toUpperCase();
  }

  Color get difficultyColor {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return const Color(0xFF4CAF50);
      case 'medium':
        return const Color(0xFFFF9800);
      case 'hard':
        return const Color(0xFFF44336);
      case 'expert':
        return const Color(0xFF9C27B0);
      default:
        return const Color(0xFF757575);
    }
  }

  String get vulnerabilityTypeIcon {
    switch (vulnerabilityType.toLowerCase()) {
      case 'sql_injection':
        return '🗃️';
      case 'xss':
        return '🌐';
      case 'authentication_bypass':
        return '🔓';
      case 'weak_hashing':
        return '🔑';
      case 'session_management':
        return '📊';
      case 'input_validation':
        return '✅';
      default:
        return '🛡️';
    }
  }

  String get category {
    return vulnerabilityType.toLowerCase().replaceAll('_', '-');
  }

  bool get isEasy => difficulty.toLowerCase() == 'easy';
  bool get isMedium => difficulty.toLowerCase() == 'medium';
  bool get isHard => difficulty.toLowerCase() == 'hard';
  bool get isExpert => difficulty.toLowerCase() == 'expert';

  int get hintCount => hints.length;

  bool get hasHints => hints.isNotEmpty;

  String getHint(int index) {
    if (index >= 0 && index < hints.length) {
      return hints[index];
    }
    return '';
  }

  @override
  String toString() {
    return 'Challenge(id: $id, title: $title, vulnerabilityType: $vulnerabilityType, difficulty: $difficulty, points: $points)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Challenge && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class ChallengeAttempt {
  final int id;
  final int userId;
  final int challengeId;
  final String status;
  final int attempts;
  final DateTime? completedAt;
  final Challenge? challenge;

  ChallengeAttempt({
    required this.id,
    required this.userId,
    required this.challengeId,
    required this.status,
    required this.attempts,
    this.completedAt,
    this.challenge,
  });

  factory ChallengeAttempt.fromJson(Map<String, dynamic> json) {
    return ChallengeAttempt(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      challengeId: json['challenge_id'] ?? 0,
      status: json['status'] ?? 'pending',
      attempts: json['attempts'] ?? 0,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
      challenge: json['challenge'] != null
          ? Challenge.fromJson(json['challenge'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'challenge_id': challengeId,
      'status': status,
      'attempts': attempts,
      'completed_at': completedAt?.toIso8601String(),
      'challenge': challenge?.toJson(),
    };
  }

  ChallengeAttempt copyWith({
    int? id,
    int? userId,
    int? challengeId,
    String? status,
    int? attempts,
    DateTime? completedAt,
    Challenge? challenge,
  }) {
    return ChallengeAttempt(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      challengeId: challengeId ?? this.challengeId,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      completedAt: completedAt ?? this.completedAt,
      challenge: challenge ?? this.challenge,
    );
  }

  // Helper methods
  bool get isPending => status.toLowerCase() == 'pending';
  bool get isCompleted => status.toLowerCase() == 'completed';
  bool get isFailed => status.toLowerCase() == 'failed';
  bool get isInProgress => status.toLowerCase() == 'in_progress';

  bool get canAttempt => attempts < 5; // Max 5 attempts

  int get remainingAttempts => 5 - attempts;

  String get statusDisplayName {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'completed':
        return 'Completed';
      case 'failed':
        return 'Failed';
      case 'in_progress':
        return 'In Progress';
      default:
        return 'Unknown';
    }
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF4CAF50);
      case 'failed':
        return const Color(0xFFF44336);
      case 'in_progress':
        return const Color(0xFFFF9800);
      case 'pending':
        return const Color(0xFF9E9E9E);
      default:
        return const Color(0xFF757575);
    }
  }

  String get completionTime {
    if (completedAt == null) return 'Not completed';
    return '${completedAt!.day}/${completedAt!.month}/${completedAt!.year}';
  }

  @override
  String toString() {
    return 'ChallengeAttempt(id: $id, userId: $userId, challengeId: $challengeId, status: $status, attempts: $attempts)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChallengeAttempt && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class ChallengeSubmission {
  final int challengeId;
  final String payload;
  final bool isCorrect;
  final String? feedback;

  ChallengeSubmission({
    required this.challengeId,
    required this.payload,
    required this.isCorrect,
    this.feedback,
  });

  Map<String, dynamic> toJson() {
    return {
      'challenge_id': challengeId,
      'payload': payload,
      'is_correct': isCorrect,
      'feedback': feedback,
    };
  }

  @override
  String toString() {
    return 'ChallengeSubmission(challengeId: $challengeId, payload: $payload, isCorrect: $isCorrect)';
  }
}
