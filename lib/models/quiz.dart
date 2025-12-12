import 'dart:convert';
import 'package:flutter/material.dart';

class Quiz {
  final int id;
  final String title;
  final String description;
  final String category;
  final String difficulty;
  final List<Question> questions;
  final int points;
  final DateTime createdAt;

  Quiz({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.questions,
    required this.points,
    required this.createdAt,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      difficulty: json['difficulty'] ?? 'easy',
      questions: json['questions'] != null
          ? List<Question>.from(
              jsonDecode(json['questions']).map((q) => Question.fromJson(q)),
            )
          : [],
      points: json['points'] ?? 0,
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
      'category': category,
      'difficulty': difficulty,
      'questions': jsonEncode(questions.map((q) => q.toJson()).toList()),
      'points': points,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Quiz copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    String? difficulty,
    List<Question>? questions,
    int? points,
    DateTime? createdAt,
  }) {
    return Quiz(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      questions: questions ?? this.questions,
      points: points ?? this.points,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Helper methods
  String get categoryDisplayName {
    return category.replaceAll('_', ' ').toUpperCase();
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

  String get categoryIcon {
    switch (category.toLowerCase()) {
      case 'sql_injection':
        return '🗃️';
      case 'xss':
        return '🌐';
      case 'authentication':
        return '🔐';
      case 'password_security':
        return '🔑';
      case 'session_management':
        return '📊';
      case 'input_validation':
        return '✅';
      default:
        return '📚';
    }
  }

  int get questionCount => questions.length;

  int get maxScore => questions.length * 10;

  bool get isCompleted => questions.isNotEmpty;

  @override
  String toString() {
    return 'Quiz(id: $id, title: $title, category: $category, difficulty: $difficulty, questions: $questionCount)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Quiz && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class Question {
  final String question;
  final List<String> options;
  final int correct;
  final String? explanation;

  Question({
    required this.question,
    required this.options,
    required this.correct,
    this.explanation,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      question: json['question'] ?? '',
      options: json['options'] != null
          ? List<String>.from(json['options'])
          : [],
      correct: json['correct'] ?? 0,
      explanation: json['explanation'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'correct': correct,
      'explanation': explanation,
    };
  }

  Question copyWith({
    String? question,
    List<String>? options,
    int? correct,
    String? explanation,
  }) {
    return Question(
      question: question ?? this.question,
      options: options ?? this.options,
      correct: correct ?? this.correct,
      explanation: explanation ?? this.explanation,
    );
  }

  bool isCorrect(int selectedOption) {
    return selectedOption == correct;
  }

  @override
  String toString() {
    return 'Question(question: $question, options: $options, correct: $correct)';
  }
}

class QuizResult {
  final int id;
  final int userId;
  final int quizId;
  final int score;
  final DateTime completedAt;
  final Quiz? quiz;

  QuizResult({
    required this.id,
    required this.userId,
    required this.quizId,
    required this.score,
    required this.completedAt,
    this.quiz,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      quizId: json['quiz_id'] ?? 0,
      score: json['score'] ?? 0,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : DateTime.now(),
      quiz: json['quiz'] != null ? Quiz.fromJson(json['quiz']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'quiz_id': quizId,
      'score': score,
      'completed_at': completedAt.toIso8601String(),
      'quiz': quiz?.toJson(),
    };
  }

  QuizResult copyWith({
    int? id,
    int? userId,
    int? quizId,
    int? score,
    DateTime? completedAt,
    Quiz? quiz,
  }) {
    return QuizResult(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      quizId: quizId ?? this.quizId,
      score: score ?? this.score,
      completedAt: completedAt ?? this.completedAt,
      quiz: quiz ?? this.quiz,
    );
  }

  // Helper methods
  double get percentage {
    if (quiz != null && quiz!.maxScore > 0) {
      return (score / quiz!.maxScore) * 100;
    }
    return 0;
  }

  String get percentageText {
    return '${percentage.toStringAsFixed(0)}%';
  }

  String get scoreText {
    return '$score/${quiz?.maxScore ?? 0}';
  }

  bool get isPassed {
    return percentage >= 70;
  }

  String get completionTime {
    return '${completedAt.day}/${completedAt.month}/${completedAt.year}';
  }

  @override
  String toString() {
    return 'QuizResult(id: $id, userId: $userId, quizId: $quizId, score: $score, percentage: $percentageText)';
  }
}

class QuizAttempt {
  final int currentQuestionIndex;
  final List<int> selectedAnswers;
  final DateTime startTime;
  final int? timeLimit;

  QuizAttempt({
    this.currentQuestionIndex = 0,
    this.selectedAnswers = const [],
    required this.startTime,
    this.timeLimit,
  });

  QuizAttempt copyWith({
    int? currentQuestionIndex,
    List<int>? selectedAnswers,
    DateTime? startTime,
    int? timeLimit,
  }) {
    return QuizAttempt(
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      selectedAnswers: selectedAnswers ?? this.selectedAnswers,
      startTime: startTime ?? this.startTime,
      timeLimit: timeLimit ?? this.timeLimit,
    );
  }

  int get elapsedTime {
    return DateTime.now().difference(startTime).inSeconds;
  }

  int get remainingTime {
    if (timeLimit == null) return -1;
    return timeLimit! - elapsedTime;
  }

  bool get isTimeUp {
    return timeLimit != null && remainingTime <= 0;
  }

  bool get isCompleted {
    return selectedAnswers.isNotEmpty;
  }

  int get score {
    return selectedAnswers.where((answer) => answer != -1).length * 10;
  }
}
