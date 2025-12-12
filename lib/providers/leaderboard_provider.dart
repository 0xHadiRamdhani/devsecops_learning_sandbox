import 'package:flutter/material.dart';
import '../models/leaderboard.dart';
import '../services/api_service.dart';
import '../services/local_storage.dart';

class LeaderboardProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final LocalStorageService _localStorage = LocalStorageService();

  List<LeaderboardEntry> _entries = [];
  bool _isLoading = false;
  String? _error;
  DateTime? _lastFetchTime;

  List<LeaderboardEntry> get entries => _entries;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null;
  bool get hasData => _entries.isNotEmpty;

  Future<void> loadLeaderboard({bool forceRefresh = false}) async {
    try {
      // Check if we should use cached data
      if (!forceRefresh && _lastFetchTime != null) {
        final cacheDuration = DateTime.now().difference(_lastFetchTime!);
        if (cacheDuration.inMinutes < 5) {
          // Use cached data if less than 5 minutes old
          return;
        }
      }

      _isLoading = true;
      _error = null;
      notifyListeners();

      // Try to load from local storage first
      final cachedData = await _localStorage.getLeaderboard();
      if (cachedData != null && !forceRefresh) {
        _entries = cachedData;
        _lastFetchTime = DateTime.now();
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Load from API
      final leaderboardData = await _apiService.getLeaderboard();
      _entries = leaderboardData.entries;
      _lastFetchTime = DateTime.now();

      // Cache the data
      await _localStorage.saveLeaderboard(_entries);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load leaderboard: ${e.toString()}';
      _isLoading = false;

      // Try to use cached data on error
      final cachedData = await _localStorage.getLeaderboard();
      if (cachedData != null) {
        _entries = cachedData;
      }

      notifyListeners();
    }
  }

  Future<void> refreshLeaderboard() async {
    await loadLeaderboard(forceRefresh: true);
  }

  Future<void> updateUserScore(int userId, int newScore) async {
    try {
      // Update score via API
      await _apiService.updateUserScore(userId, newScore);

      // Refresh leaderboard
      await loadLeaderboard(forceRefresh: true);
    } catch (e) {
      _error = 'Failed to update score: ${e.toString()}';
      notifyListeners();
    }
  }

  List<LeaderboardEntry> getTopEntries(int count) {
    if (_entries.isEmpty) return [];

    // Sort by points (descending) and return top entries
    final sortedEntries = List<LeaderboardEntry>.from(_entries)
      ..sort((a, b) => b.points.compareTo(a.points));

    return sortedEntries.take(count).toList();
  }

  LeaderboardEntry? getUserEntry(int userId) {
    try {
      return _entries.firstWhere((entry) => entry.id == userId);
    } catch (e) {
      return null;
    }
  }

  int getUserRank(int userId) {
    if (_entries.isEmpty) return 0;

    final sortedEntries = List<LeaderboardEntry>.from(_entries)
      ..sort((a, b) => b.points.compareTo(a.points));

    final index = sortedEntries.indexWhere((entry) => entry.id == userId);
    return index >= 0 ? index + 1 : 0;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearCache() {
    _entries = [];
    _lastFetchTime = null;
    _localStorage.clearLeaderboard();
    notifyListeners();
  }
}
