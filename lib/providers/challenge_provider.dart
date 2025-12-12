import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/challenge.dart';
import '../services/api_service.dart';
import '../services/local_storage.dart';

class ChallengeProvider extends ChangeNotifier {
  List<Challenge> _challenges = [];
  List<ChallengeAttempt> _challengeAttempts = [];
  Challenge? _currentChallenge;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Challenge> get challenges => _challenges;
  List<ChallengeAttempt> get challengeAttempts => _challengeAttempts;
  Challenge? get currentChallenge => _currentChallenge;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null;

  // Initialize challenge data
  Future<void> initializeChallengeData() async {
    _setLoading(true);
    try {
      await loadChallenges();
      await loadChallengeAttempts();
    } catch (e) {
      _error = 'Failed to initialize challenge data: $e';
    } finally {
      _setLoading(false);
    }
  }

  // Load challenges from API
  Future<void> loadChallenges() async {
    _setLoading(true);
    _error = null;

    try {
      // Try to load from cache first
      final cachedChallenges = localStorage.getCache('challenges');
      if (cachedChallenges != null) {
        _challenges = List<Challenge>.from(
          cachedChallenges.map((c) => Challenge.fromJson(c)),
        );
        notifyListeners();
      }

      // Load from API
      final apiChallenges = await ApiService().getChallenges();
      _challenges = apiChallenges;

      // Cache the results
      await localStorage.saveCache(
        'challenges',
        _challenges.map((c) => c.toJson()).toList(),
        expiry: const Duration(minutes: 30),
      );

      notifyListeners();
    } catch (e) {
      _error = 'Failed to load challenges: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Load challenge attempts
  Future<void> loadChallengeAttempts() async {
    try {
      // Load from local storage
      final cachedAttempts = localStorage.getUserPreference(
        'challenge_attempts',
      );
      if (cachedAttempts != null) {
        _challengeAttempts = List<ChallengeAttempt>.from(
          cachedAttempts.map((a) => ChallengeAttempt.fromJson(a)),
        );
        notifyListeners();
      }
    } catch (e) {
      print('Error loading challenge attempts: $e');
    }
  }

  // Load specific challenge by ID
  Future<void> loadChallenge(int id) async {
    _setLoading(true);
    _error = null;

    try {
      // Try to get from cache first
      final cachedChallenge = getChallengeById(id);
      if (cachedChallenge != null) {
        _currentChallenge = cachedChallenge;
        notifyListeners();
      }

      // Try to load from API
      final apiChallenge = await ApiService().getChallenge(id);
      _currentChallenge = apiChallenge;

      notifyListeners();
    } catch (e) {
      _error = 'Failed to load challenge: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Get challenge by ID
  Challenge? getChallengeById(int id) {
    try {
      return _challenges.firstWhere((challenge) => challenge.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get challenges by vulnerability type
  List<Challenge> getChallengesByType(String type) {
    return _challenges
        .where((challenge) => challenge.vulnerabilityType == type)
        .toList();
  }

  // Get challenges by difficulty
  List<Challenge> getChallengesByDifficulty(String difficulty) {
    return _challenges
        .where((challenge) => challenge.difficulty == difficulty)
        .toList();
  }

  // Get completed challenges
  List<Challenge> getCompletedChallenges() {
    final completedChallengeIds = _challengeAttempts
        .where((attempt) => attempt.isCompleted)
        .map((attempt) => attempt.challengeId)
        .toSet();
    return _challenges
        .where((challenge) => completedChallengeIds.contains(challenge.id))
        .toList();
  }

  // Get pending challenges
  List<Challenge> getPendingChallenges() {
    final completedChallengeIds = _challengeAttempts
        .where((attempt) => attempt.isCompleted)
        .map((attempt) => attempt.challengeId)
        .toSet();
    return _challenges
        .where((challenge) => !completedChallengeIds.contains(challenge.id))
        .toList();
  }

  // Check if challenge is completed
  bool isChallengeCompleted(int challengeId) {
    return _challengeAttempts.any(
      (attempt) => attempt.challengeId == challengeId && attempt.isCompleted,
    );
  }

  // Get challenge attempt
  ChallengeAttempt? getChallengeAttempt(int challengeId) {
    try {
      return _challengeAttempts.lastWhere(
        (attempt) => attempt.challengeId == challengeId,
      );
    } catch (e) {
      return null;
    }
  }

  // Get challenge attempts count
  int getChallengeAttempts(int challengeId) {
    final attempt = getChallengeAttempt(challengeId);
    return attempt?.attempts ?? 0;
  }

  // Submit challenge attempt
  Future<bool> submitChallengeAttempt(
    int userId,
    int challengeId,
    String payload,
    bool isCorrect,
  ) async {
    try {
      final challenge = getChallengeById(challengeId);
      if (challenge == null) return false;

      // Find existing attempt or create new one
      ChallengeAttempt? attempt = getChallengeAttempt(challengeId);

      if (attempt == null) {
        attempt = ChallengeAttempt(
          id: DateTime.now().millisecondsSinceEpoch,
          userId: userId,
          challengeId: challengeId,
          status: isCorrect ? 'completed' : 'failed',
          attempts: 1,
          completedAt: isCorrect ? DateTime.now() : null,
        );
        _challengeAttempts.add(attempt);
      } else {
        // Update existing attempt
        final updatedAttempt = attempt.copyWith(
          attempts: attempt.attempts + 1,
          status: isCorrect ? 'completed' : 'failed',
          completedAt: isCorrect ? DateTime.now() : null,
        );

        final index = _challengeAttempts.indexOf(attempt);
        if (index != -1) {
          _challengeAttempts[index] = updatedAttempt;
        }
      }

      // Save to local storage
      await localStorage.saveUserPreference(
        'challenge_attempts',
        _challengeAttempts.map((a) => a.toJson()).toList(),
      );

      notifyListeners();
      return isCorrect;
    } catch (e) {
      _error = 'Failed to submit challenge attempt: $e';
      notifyListeners();
      return false;
    }
  }

  // Get total points from challenges
  int getTotalChallengePoints() {
    return getCompletedChallenges().fold(
      0,
      (total, challenge) => total + challenge.points,
    );
  }

  // Get challenge statistics
  Map<String, dynamic> getChallengeStatistics() {
    final totalChallenges = _challenges.length;
    final completedChallenges = getCompletedChallenges().length;
    final totalPoints = getTotalChallengePoints();

    return {
      'total_challenges': totalChallenges,
      'completed_challenges': completedChallenges,
      'pending_challenges': totalChallenges - completedChallenges,
      'completion_rate': totalChallenges > 0
          ? (completedChallenges / totalChallenges) * 100
          : 0.0,
      'total_points': totalPoints,
    };
  }

  // Get vulnerability type statistics
  Map<String, int> getVulnerabilityTypeStats() {
    final stats = <String, int>{};

    for (final challenge in _challenges) {
      final type = challenge.vulnerabilityType;
      stats[type] = (stats[type] ?? 0) + 1;
    }

    return stats;
  }

  // Get difficulty statistics
  Map<String, int> getDifficultyStats() {
    final stats = <String, int>{};

    for (final challenge in _challenges) {
      final difficulty = challenge.difficulty;
      stats[difficulty] = (stats[difficulty] ?? 0) + 1;
    }

    return stats;
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh data
  Future<void> refresh() async {
    await loadChallenges();
    await loadChallengeAttempts();
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Static method to access provider
  static ChallengeProvider of(BuildContext context) {
    return Provider.of<ChallengeProvider>(context, listen: false);
  }
}
