import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/quiz.dart';
import '../services/api_service.dart';
import '../services/local_storage.dart';

class QuizProvider extends ChangeNotifier {
  List<Quiz> _quizzes = [];
  List<QuizResult> _quizResults = [];
  Quiz? _currentQuiz;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Quiz> get quizzes => _quizzes;
  List<QuizResult> get quizResults => _quizResults;
  Quiz? get currentQuiz => _currentQuiz;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null;

  // Initialize quiz data
  Future<void> initializeQuizData() async {
    _setLoading(true);
    try {
      await loadQuizzes();
      await loadQuizResults();
    } catch (e) {
      _error = 'Failed to initialize quiz data: $e';
    } finally {
      _setLoading(false);
    }
  }

  // Load quizzes from API
  Future<void> loadQuizzes() async {
    _setLoading(true);
    _error = null;

    try {
      // Try to load from cache first
      final cachedQuizzes = localStorage.getCache('quizzes');
      if (cachedQuizzes != null) {
        _quizzes = List<Quiz>.from(cachedQuizzes.map((q) => Quiz.fromJson(q)));
        notifyListeners();
      }

      // Load from API
      final apiQuizzes = await ApiService().getQuizzes();
      _quizzes = apiQuizzes;

      // Cache the results
      await localStorage.saveCache(
        'quizzes',
        _quizzes.map((q) => q.toJson()).toList(),
        expiry: const Duration(minutes: 30),
      );

      notifyListeners();
    } catch (e) {
      _error = 'Failed to load quizzes: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Load quiz results
  Future<void> loadQuizResults() async {
    try {
      // Load from local storage
      final cachedResults = localStorage.getUserPreference('quiz_results');
      if (cachedResults != null) {
        _quizResults = List<QuizResult>.from(
          cachedResults.map((r) => QuizResult.fromJson(r)),
        );
        notifyListeners();
      }
    } catch (e) {
      print('Error loading quiz results: $e');
    }
  }

  // Load specific quiz by ID
  Future<void> loadQuiz(int id) async {
    _setLoading(true);
    _error = null;

    try {
      // Try to get from cache first
      final cachedQuiz = getQuizById(id);
      if (cachedQuiz != null) {
        _currentQuiz = cachedQuiz;
        notifyListeners();
      }

      // Try to load from API
      final apiQuiz = await ApiService().getQuiz(id);
      _currentQuiz = apiQuiz;

      notifyListeners();
    } catch (e) {
      _error = 'Failed to load quiz: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Get quiz by ID
  Quiz? getQuizById(int id) {
    try {
      return _quizzes.firstWhere((quiz) => quiz.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get quizzes by category
  List<Quiz> getQuizzesByCategory(String category) {
    return _quizzes.where((quiz) => quiz.category == category).toList();
  }

  // Get quizzes by difficulty
  List<Quiz> getQuizzesByDifficulty(String difficulty) {
    return _quizzes.where((quiz) => quiz.difficulty == difficulty).toList();
  }

  // Get completed quizzes
  List<Quiz> getCompletedQuizzes() {
    final completedQuizIds = _quizResults.map((r) => r.quizId).toSet();
    return _quizzes
        .where((quiz) => completedQuizIds.contains(quiz.id))
        .toList();
  }

  // Get pending quizzes
  List<Quiz> getPendingQuizzes() {
    final completedQuizIds = _quizResults.map((r) => r.quizId).toSet();
    return _quizzes
        .where((quiz) => !completedQuizIds.contains(quiz.id))
        .toList();
  }

  // Check if quiz is completed
  bool isQuizCompleted(int quizId) {
    return _quizResults.any((result) => result.quizId == quizId);
  }

  // Get quiz result
  QuizResult? getQuizResult(int quizId) {
    try {
      return _quizResults.lastWhere((result) => result.quizId == quizId);
    } catch (e) {
      return null;
    }
  }

  // Submit quiz result
  Future<bool> submitQuizResult(int userId, int quizId, int score) async {
    _setLoading(true);
    try {
      final result = await ApiService().submitQuizResult(userId, quizId, score);

      if (result['success'] == true) {
        // Create new quiz result
        final newResult = QuizResult(
          id: result['id'],
          userId: userId,
          quizId: quizId,
          score: score,
          completedAt: DateTime.now(),
        );

        // Add to results
        _quizResults.add(newResult);

        // Save to local storage
        await localStorage.saveUserPreference(
          'quiz_results',
          _quizResults.map((r) => r.toJson()).toList(),
        );

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _error = 'Failed to submit quiz result: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Get total score
  int getTotalScore() {
    return _quizResults.fold(0, (total, result) => total + result.score);
  }

  // Get average score
  double getAverageScore() {
    if (_quizResults.isEmpty) return 0.0;
    final totalScore = getTotalScore();
    final maxPossibleScore = _quizResults.fold(0, (total, result) {
      final quiz = getQuizById(result.quizId);
      return total + (quiz?.maxScore ?? 0);
    });
    return maxPossibleScore > 0 ? (totalScore / maxPossibleScore) * 100 : 0.0;
  }

  // Get quiz statistics
  Map<String, dynamic> getQuizStatistics() {
    final totalQuizzes = _quizzes.length;
    final completedQuizzes = _quizResults.length;
    final averageScore = getAverageScore();
    final totalScore = getTotalScore();

    return {
      'total_quizzes': totalQuizzes,
      'completed_quizzes': completedQuizzes,
      'pending_quizzes': totalQuizzes - completedQuizzes,
      'completion_rate': totalQuizzes > 0
          ? (completedQuizzes / totalQuizzes) * 100
          : 0.0,
      'average_score': averageScore,
      'total_score': totalScore,
    };
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh data
  Future<void> refresh() async {
    await loadQuizzes();
    await loadQuizResults();
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Static method to access provider
  static QuizProvider of(BuildContext context) {
    return Provider.of<QuizProvider>(context, listen: false);
  }
}
